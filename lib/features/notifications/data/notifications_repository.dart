import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/notifications/domain/mentor_notification.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(dioProvider)),
);

/// The mentor's notifications (`/api/MyNotifications`, mentor only; other roles get 403).
class NotificationsRepository {
  NotificationsRepository(this._dio);

  final Dio _dio;

  /// Newest first. One page of [pageSize] is enough for the screen: the list only grows with
  /// transfers of the mentor's own students.
  Future<List<MentorNotification>> list({
    bool unreadOnly = false,
    int pageSize = 50,
  }) {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/MyNotifications',
        queryParameters: {
          'unreadOnly': unreadOnly,
          'pageNumber': 1,
          'pageSize': pageSize,
        },
      );
      final body = response.data;
      if (body == null) throw const ApiException(kind: ApiErrorKind.unknown);
      // A notice without any text would be an empty row: it is not shown.
      return PaginatedResponse<MentorNotification>.fromJson(
        body,
        MentorNotification.fromJson,
      ).data.where((n) => n.title.isNotEmpty || n.message.isNotEmpty).toList();
    });
  }

  /// For the badge on the bell.
  Future<int> unreadCount() {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/MyNotifications/unread-count',
      );
      final data = response.data?['data'];
      return data is Map ? (data['count'] as num?)?.toInt() ?? 0 : 0;
    });
  }

  /// A repeated call is not an error.
  Future<void> markRead(int id) =>
      guardApi(() => _dio.post<Object?>('/MyNotifications/$id/read'));

  Future<void> readAll() =>
      guardApi(() => _dio.post<Object?>('/MyNotifications/read-all'));
}
