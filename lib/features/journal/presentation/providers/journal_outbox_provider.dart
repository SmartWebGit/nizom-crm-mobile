import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_outbox_store.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/grade_reset.dart';
import 'package:nizom_crm_mobile/features/journal/domain/queued_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';

/// The journal saves that wait for a connection (DESIGN.md, "Офлайн"). A save that fails with
/// `noConnection` is [enqueue]d instead of lost; the queue is sent by [flush] when the phone gets a
/// network back, when the app starts and when the account signs in. The app shell keeps this
/// provider alive.
///
/// The state is the queue of the *signed-in* user only: entries of another account stay in the
/// phone untouched and are never sent under this one.
final journalOutboxProvider =
    NotifierProvider<JournalOutbox, List<QueuedLesson>>(JournalOutbox.new);

/// How many lessons wait; `0` when nothing does.
final journalOutboxCountProvider = Provider<int>(
  (ref) => ref.watch(journalOutboxProvider).length,
);

class JournalOutbox extends Notifier<List<QueuedLesson>> {
  bool _disposed = false;

  /// The queue is on its way to the server.
  Completer<void>? _sending;

  /// Lessons whose newer version is being saved past the queue ([hold]).
  final _held = <int>{};

  /// Those of [_held] that [flush] has gone without.
  final _passedOver = <int>{};

  /// Completes when the signed-in user's queue has been read from the phone. [enqueue] and [flush]
  /// wait for it, so nothing is written over a queue that is still being read.
  Future<void> _ready = Future.value();

  String? get _userId => ref.read(currentUserProvider)?.id;

  /// For tests: completes once the queue has been read from the phone.
  @visibleForTesting
  Future<void> get ready => _ready;

  @override
  List<QueuedLesson> build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    final userId = ref.watch(currentUserProvider)?.id;
    // The connection came back: send what waits.
    ref.listen<AsyncValue<bool>>(isOnlineProvider, (_, next) {
      if (next.value == true) flush();
    });
    _ready = userId == null ? Future.value() : _load(userId);
    return const [];
  }

  /// Reads [userId]'s part of the queue (the database is read asynchronously) and sends it.
  Future<void> _load(String userId) async {
    final all = await ref.read(journalOutboxStoreProvider).load();
    // Signed out or switched accounts meanwhile: that build reads its own queue.
    if (_disposed || _userId != userId) return;
    state = [
      for (final item in all)
        if (item.userId == userId) item,
    ];
    if (state.isNotEmpty) unawaited(Future.microtask(flush));
  }

  /// What waits for [lessonId]; `null` when nothing does.
  QueuedLesson? waitingFor(int lessonId) {
    for (final item in state) {
      if (item.lessonId == lessonId) return item;
    }
    return null;
  }

  /// Queues [body] (a `PATCH /Journal/lesson/{id}/batch` body) for [lessonId]. A lesson already
  /// waiting is merged with it, unless the body [replaces] it: it was typed on top of what waits and
  /// holds all of it that was not taken back. Returns `false` when nothing was kept (nobody is
  /// signed in): the caller must not tell the person that the changes are safe.
  Future<bool> enqueue({
    required int groupId,
    required int lessonId,
    required Map<String, dynamic> body,
    bool replaces = false,
  }) async {
    await _ready;
    final userId = _userId;
    if (userId == null) return false;
    final entry = QueuedLesson(
      userId: userId,
      groupId: groupId,
      lessonId: lessonId,
      body: body,
      queuedAt: DateTime.now(), // design-ok: метка записи в очереди, на экране не показывается
    );
    final index = state.indexWhere((item) => item.lessonId == lessonId);
    final next = [...state];
    final stored = index >= 0
        ? (replaces ? entry : state[index].mergedWith(entry))
        : entry;
    if (index >= 0) {
      next[index] = stored;
    } else {
      next.add(stored);
    }
    state = next;
    await ref.read(journalOutboxStoreProvider).upsert(stored);
    return true;
  }

  /// Takes [lessonId] out of the queue: a newer save has reached the server, or what waited was taken
  /// back.
  Future<void> remove(int lessonId) async {
    await _ready;
    if (waitingFor(lessonId) == null) return;
    final userId = _userId;
    state = [
      for (final item in state)
        if (item.lessonId != lessonId) item,
    ];
    if (userId != null) {
      await ref.read(journalOutboxStoreProvider).removeForUser(userId, [
        lessonId,
      ]);
    }
  }

  /// Completes when nothing of the queue is on its way to the server.
  Future<void> get _idle => _sending?.future ?? Future.value();

  /// A newer version of [lessonId] is about to be saved past the queue: what waits for it stays here
  /// until [release]. Completes when no older version of it is on its way any more.
  Future<void> hold(int lessonId) {
    _held.add(lessonId);
    return _idle;
  }

  /// That save has been answered. What still waits for the lesson goes now, if the queue has been
  /// sent without it. [refused]: the person has just read that the newer version is not saved, so
  /// "sent" about the older one is not said over it.
  void release(int lessonId, {required bool refused}) {
    _held.remove(lessonId);
    if (_passedOver.remove(lessonId)) {
      unawaited(_idle.then((_) => flush(quiet: refused)));
    }
  }

  /// Sends the queue, oldest first. Stops at the first lost connection and keeps the rest; so it
  /// does with what the server could not take for a while. A refusal of the server (the lesson is
  /// closed, the month is closed in payroll, not your lesson) drops that entry: sending it again
  /// would never work, and a draft on screen turns into unsaved changes. Tells the person once how
  /// it went; [quiet]: only what went wrong.
  Future<void> flush({bool quiet = false}) async {
    await _ready;
    if (_sending != null || state.isEmpty) return;
    final sending = _sending = Completer<void>();
    final repository = ref.read(journalRepositoryProvider);
    final sent = <QueuedLesson>[];
    final sentWithoutType = <QueuedLesson>[];
    final refused = <(QueuedLesson, Object)>[];
    var delayed = false;
    try {
      for (final item in [...state]) {
        if (_held.contains(item.lessonId)) {
          _passedOver.add(item.lessonId);
          continue;
        }
        // Saved again or taken back while the others were on their way.
        if (!state.contains(item)) continue;
        try {
          (await _send(repository, item) ? sent : sentWithoutType).add(item);
        } on ApiException catch (error) {
          if (error.kind == ApiErrorKind.noConnection ||
              error.kind == ApiErrorKind.timeout ||
              error.kind == ApiErrorKind.unauthorized) {
            break;
          }
          if (_isPassing(error)) {
            delayed = true;
          } else {
            refused.add((item, error));
          }
        }
      }
    } finally {
      _sending = null;
      sending.complete();
    }
    final kept = [...sentWithoutType, for (final (item, _) in refused) item];
    final done = {...sent, ...kept};
    if (done.isNotEmpty) {
      await _drop(done);
      // The server has the marks now: reload the days and drop the drafts that held them.
      for (final item in [...sent, ...sentWithoutType]) {
        ref.invalidate(journalDayProvider(_keyOf(item)));
      }
      ref.invalidate(journalLessonsProvider);
      for (final item in sent) {
        unawaited(_draftOf(item)?.queueSent());
      }
      for (final item in kept) {
        _draftOf(item)?.queueRefused();
      }
    }

    final l10n = lookupAppLocalizations(ref.read(localeProvider));
    final notes = [
      if (refused.isNotEmpty)
        '${l10n.journalQueueRefused(refused.length)}: '
            '${errorMessage(l10n, refused.first.$2)}',
      if (sentWithoutType.isNotEmpty) l10n.journalQueueTypeKept,
      if (delayed) l10n.journalQueueDelayed,
    ];
    if (notes.isNotEmpty) {
      AppToast.show(
        notes.join('\n'),
        kind: refused.isEmpty ? AppTone.warning : AppTone.error,
      );
    } else if (sent.isNotEmpty && !quiet) {
      AppToast.show(l10n.journalQueueSent, kind: AppTone.success);
    }
  }

  /// Takes [done] out: the very entries that went. A lesson saved again meanwhile waits as a new
  /// one.
  Future<void> _drop(Set<QueuedLesson> done) async {
    final userId = _userId;
    state = [
      for (final item in state)
        if (!done.contains(item)) item,
    ];
    if (userId == null) return;
    final stillQueued = {for (final item in state) item.lessonId};
    final toRemove = [
      for (final item in done)
        if (!stillQueued.contains(item.lessonId)) item.lessonId,
    ];
    await ref.read(journalOutboxStoreProvider).removeForUser(userId, toRemove);
  }

  /// The server is down or busy: the entry is fine and goes with the next [flush].
  static bool _isPassing(ApiException error) =>
      error.kind == ApiErrorKind.tooManyRequests ||
      (error.statusCode ?? 0) >= 500;

  static JournalLessonKey _keyOf(QueuedLesson item) =>
      (groupId: item.groupId, lessonId: item.lessonId);

  /// The draft that held [item], when its lesson is on screen and nothing newer of it waits.
  JournalDraftNotifier? _draftOf(QueuedLesson item) {
    final draft = journalDraftProvider(_keyOf(item));
    return ref.read(draft.exists) && waitingFor(item.lessonId) == null
        ? ref.read(draft.notifier)
        : null;
  }

  /// Sends one lesson. `false`: saved without its new type and the grades on the new scale, because
  /// the lesson has grades which the type would reset, and here nobody can be asked.
  Future<bool> _send(JournalRepository repository, QueuedLesson item) async {
    try {
      await repository.saveLessonBody(item.lessonId, item.body);
      return true;
    } on ApiException catch (error) {
      if (!error.asksGradeReset) rethrow;
      final rest = item.withoutLessonType().body;
      if (rest.isNotEmpty) await repository.saveLessonBody(item.lessonId, rest);
      return false;
    }
  }
}
