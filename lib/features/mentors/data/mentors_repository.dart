import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_option.dart';

final mentorsRepositoryProvider = Provider<MentorsRepository>(
  (ref) => MentorsRepository(ref.watch(dioProvider)),
);

/// `/api/Mentor/...` (`nizom-docs/api/mentors.md`).
class MentorsRepository {
  MentorsRepository(this._dio);

  final Dio _dio;

  /// `GET /Mentor/simple` -> `{ data: [{ id, fullName }] }`: every teacher, by name, without
  /// paging. Roles: SuperAdmin, Admin, Manager. `[]` when there are no teachers.
  Future<List<MentorOption>> getSimple() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/Mentor/simple');
      return response.dataList(MentorOption.fromJson);
    });
  }

  /// `GET /Mentor/paginated` -> the teachers who still work here, by name. `simple` has no
  /// `activeStatus`, so the paged list is read page by page at the largest size (one page for any
  /// real branch) and the dismissed are dropped. Roles: SuperAdmin, Admin, Manager; [centerId] for
  /// SuperAdmin.
  Future<List<MentorOption>> getActive({int? centerId}) {
    return guardApi(() async {
      final mentors = <MentorOption>[];
      var pageNumber = 1;
      var totalPages = 1;
      do {
        final response = await _dio.get<JsonObject>(
          '/Mentor/paginated',
          queryParameters: {
            'pageNumber': pageNumber,
            'pageSize': maxPageSize,
            'centerId': ?centerId,
          },
        );
        final page = response.page(MentorOption.fromJson);
        mentors.addAll(page.data.where((mentor) => mentor.isActive));
        totalPages = page.totalPages;
        pageNumber++;
      } while (pageNumber <= totalPages && pageNumber <= _maxPages);
      return mentors..sort(
        (a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
      );
    });
  }

  /// A stop for a server that keeps saying there are more pages.
  static const _maxPages = 20;

  /// The most rows `paginated` gives in one page.
  static const maxPageSize = 200;
}
