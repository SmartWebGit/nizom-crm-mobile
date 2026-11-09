import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Models the forced suspension payload received from a 402 `SUBSCRIPTION_SUSPENDED` response
/// or the regular `/Subscription/status` check (TASK-06).
class SubscriptionState {
  const SubscriptionState({
    this.isReadOnly = false,
    this.expiresAt,
    this.graceUntil,
  });

  /// Mirrors whether the center's subscription is suspended, putting the app into read-only mode.
  final bool isReadOnly;

  /// Subscription expiration date (ISO string or null).
  final String? expiresAt;

  /// Grace period end date (ISO string or null).
  final String? graceUntil;

  SubscriptionState copyWith({
    bool? isReadOnly,
    String? expiresAt,
    String? graceUntil,
    bool clearExpiresAt = false,
    bool clearGraceUntil = false,
  }) {
    return SubscriptionState(
      isReadOnly: isReadOnly ?? this.isReadOnly,
      expiresAt: clearExpiresAt ? null : (expiresAt ?? this.expiresAt),
      graceUntil: clearGraceUntil ? null : (graceUntil ?? this.graceUntil),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubscriptionState &&
          runtimeType == other.runtimeType &&
          isReadOnly == other.isReadOnly &&
          expiresAt == other.expiresAt &&
          graceUntil == other.graceUntil;

  @override
  int get hashCode => Object.hash(isReadOnly, expiresAt, graceUntil);
}

/// Manages subscription state (matches `app/store/useSubscriptionStore.ts` in web).
/// Sets `isReadOnly = true` immediately upon receiving a 402 `SUBSCRIPTION_SUSPENDED`.
class SubscriptionController extends Notifier<SubscriptionState> {
  @override
  SubscriptionState build() => const SubscriptionState();

  void setForcedSuspension({String? expiresAt, String? graceUntil}) {
    state = state.copyWith(
      isReadOnly: true,
      expiresAt: expiresAt,
      graceUntil: graceUntil,
    );
  }

  void setIsReadOnly(bool isReadOnly) {
    state = state.copyWith(isReadOnly: isReadOnly);
  }

  void clearForcedSuspension() {
    state = state.copyWith(clearExpiresAt: true, clearGraceUntil: true);
  }

  void reset() {
    state = const SubscriptionState();
  }
}

final subscriptionProvider =
    NotifierProvider<SubscriptionController, SubscriptionState>(
      SubscriptionController.new,
    );

/// Convenience selector for UI components to check if the app is currently in read-only mode.
final isReadOnlyProvider = Provider<bool>((ref) {
  return ref.watch(subscriptionProvider).isReadOnly;
});

/// Dio interceptor that intercepts 402 `SUBSCRIPTION_SUSPENDED` responses and updates
/// the subscription state.
class SubscriptionInterceptor extends Interceptor {
  SubscriptionInterceptor({required this.onSuspended});

  final void Function(String? expiresAt, String? graceUntil) onSuspended;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final response = err.response;
    if (response?.statusCode == 402) {
      final data = response?.data;
      if (data is Map && data['code']?.toString() == 'SUBSCRIPTION_SUSPENDED') {
        final expiresAt = data['expiresAt']?.toString();
        final graceUntil = data['graceUntil']?.toString();
        onSuspended(expiresAt, graceUntil);
      }
    }
    handler.next(err);
  }
}
