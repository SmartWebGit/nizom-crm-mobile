import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/gender.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/search_text.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_form.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_option.dart';
import 'package:nizom_crm_mobile/features/mentors/domain/mentor_profile.dart';
import 'package:nizom_crm_mobile/features/reports/data/excel_download.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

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

  /// `GET /Mentor/paginated`: a page of the branch's teachers with their counters and whether a
  /// contract is in force. Roles: SuperAdmin, Admin, Manager; [centerId] for SuperAdmin.
  Future<PaginatedResponse<MentorProfile>> getPage({
    required int pageNumber,
    required int pageSize,
    String search = '',
    int? centerId,
    Gender? gender,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Mentor/paginated',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          ..._query(search: search, centerId: centerId, gender: gender),
        },
      );
      return response.page(MentorProfile.fromJson);
    });
  }

  /// The filter of the list, the same for the page and for the Excel file.
  static Map<String, Object> _query({
    required String search,
    required int? centerId,
    required Gender? gender,
  }) => {
    if (search.isNotEmpty) 'search': personSearchText(search),
    'centerId': ?centerId,
    'gender': ?gender?.value,
  };

  /// `POST /api/Export/mentors`: every teacher the list shows with the same search and chip
  /// (Admin, Manager, SuperAdmin).
  Future<ExcelFile> exportMentors({
    String search = '',
    int? centerId,
    Gender? gender,
  }) => downloadExcel(
    _dio,
    '/Export/mentors',
    body: {
      'filter': _query(search: search, centerId: centerId, gender: gender),
      'columns': const <String>[],
    },
    fallbackName: 'mentors.xlsx',
  );

  /// `GET /Mentor/{id}`: one teacher's card, with the login. A teacher of another branch is a 404.
  Future<MentorProfile> getById(int id) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>('/Mentor/$id');
      return response.dataObject(MentorProfile.fromJson, missing: _notFound);
    });
  }

  /// `POST /Mentor` (form-data): a new teacher with a login; the password goes to them by SMS.
  /// Admin and Manager always add to their own branch, a SuperAdmin names it in [centerId]. The
  /// answer has no id.
  Future<void> create(MentorForm form, {int? centerId}) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Mentor',
        data: FormData()
          ..fields.addAll(form.toFields(edit: false, centerId: centerId)),
      );
    });
  }

  /// `PUT /Mentor?id=`: replaces the teacher's details; `CenterId` is required and must be the
  /// teacher's own branch ([centerId]).
  Future<void> update(int id, MentorForm form, {required int centerId}) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/Mentor',
        queryParameters: {'id': id},
        data: FormData()
          ..fields.addAll(form.toFields(edit: true, centerId: centerId)),
      );
    });
  }

  /// `DELETE /Mentor?id=`: removes the teacher and their login; SuperAdmin and Manager only. The
  /// server refuses while they are the main teacher of a group (`MENTOR_MAIN_IN_GROUPS`) or the
  /// only one of a cohort (`MENTOR_LAST_TEACHER`) and names the groups.
  Future<void> delete(int id) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/Mentor', queryParameters: {'id': id});
    });
  }

  /// `PUT /Mentor/profile-image?id=`: a new photo (`profileImage`).
  Future<void> updatePhoto(int id, List<int> bytes, String fileName) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/Mentor/profile-image',
        queryParameters: {'id': id},
        data: FormData.fromMap({
          'profileImage': MultipartFile.fromBytes(bytes, filename: fileName),
        }),
      );
    });
  }

  /// `PUT /Mentor/document?mentorId=`: the teacher's document (`documentFile`: pdf, doc, docx,
  /// jpg, png, up to 50 MB); the old file goes.
  Future<void> updateDocument(int id, List<int> bytes, String fileName) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/Mentor/document',
        queryParameters: {'mentorId': id},
        data: FormData.fromMap({
          'documentFile': MultipartFile.fromBytes(bytes, filename: fileName),
        }),
      );
    });
  }

  /// `GET /Mentor/document/{id}`: the document's bytes. Without a file the server says 404.
  Future<Uint8List> getDocument(int id) {
    return guardApi(() async {
      final response = await _dio.get<List<int>>(
        '/Mentor/document/$id',
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      return Uint8List.fromList(bytes);
    });
  }

  /// A teacher the API did not send: as the 404 it answers for another branch's teacher.
  static const _notFound = ApiException(
    kind: ApiErrorKind.notFound,
    statusCode: 404,
  );

  /// A stop for a server that keeps saying there are more pages.
  static const _maxPages = 20;

  /// The most rows `paginated` gives in one page.
  static const maxPageSize = 200;
}
