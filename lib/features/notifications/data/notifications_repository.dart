import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/app_notification.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/unread_notifications.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(dioProvider)),
);

/// The bell (`nizom-docs/api/notifications.md`, `/api/notifications`): every role, only their own
/// notifications, texts in the language of the request.
class NotificationsRepository {
  NotificationsRepository(this._dio);

  final Dio _dio;

  /// Newest first, by pages (the server allows up to 100 in one). Archived ones never come.
  Future<PaginatedResponse<AppNotification>> page({
    required int pageNumber,
    required int pageSize,
    bool unreadOnly = false,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/notifications',
        queryParameters: {
          'unreadOnly': unreadOnly,
          'pageNumber': pageNumber,
          'pageSize': pageSize,
        },
      );
      final page = response.page(AppNotification.fromJson);
      // A notice without any text would be an empty row: it is not shown.
      return PaginatedResponse(
        pageNumber: page.pageNumber,
        pageSize: page.pageSize,
        totalPages: page.totalPages,
        totalRecords: page.totalRecords,
        data: [
          for (final item in page.data)
            if (item.title.isNotEmpty || item.body.isNotEmpty) item,
        ],
      );
    });
  }

  /// One own notification (a tap on a push). Someone else's or a missing one is a `404`
  /// [ApiException].
  Future<AppNotification> byId(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/notifications/$id');
      return response.dataObject(AppNotification.fromJson);
    });
  }

  /// For the badge on the bell and the "Непрочитанные" tab.
  Future<UnreadNotifications> unreadCount() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/notifications/unread-count',
      );
      return response.dataObject(
        (json) => UnreadNotifications(
          total: (json['total'] as num?)?.toInt() ?? 0,
          unseen: (json['unseen'] as num?)?.toInt() ?? 0,
        ),
        orElse: () => UnreadNotifications.none,
      );
    });
  }

  /// A repeated call is not an error.
  Future<void> markRead(int id) =>
      guardApi(() => _dio.post<Object?>('/notifications/$id/read'));

  Future<void> readAll() =>
      guardApi(() => _dio.post<Object?>('/notifications/read-all'));

  /// Takes one out of the list for good: there is no way back in the API. Only their own; a repeated
  /// call is not an error.
  Future<void> archive(int id) =>
      guardApi(() => _dio.post<Object?>('/notifications/$id/archive'));

  /// The list was opened: the badge goes out, the rows stay unread until tapped.
  Future<void> markSeen() =>
      guardApi(() => _dio.post<Object?>('/notifications/seen'));
}
