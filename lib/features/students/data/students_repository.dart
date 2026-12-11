import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final studentsRepositoryProvider = Provider<StudentsRepository>(
  (ref) => StudentsRepository(ref.watch(dioProvider)),
);

class StudentsRepository {
  StudentsRepository(this._dio);

  final Dio _dio;

  /// `GET /api/Student/filter` -> a page of students. The server keeps to the role: a mentor
  /// gets only the students of their groups, Admin and Manager their branch, a SuperAdmin every
  /// branch or the picked [centerId].
  Future<PaginatedResponse<StudentListItem>> getPage({
    required int pageNumber,
    required int pageSize,
    String search = '',
    int? centerId,
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Student/filter',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          if (search.isNotEmpty) 'search': search,
          'centerId': ?centerId,
        },
      );
      return response.page(StudentListItem.fromJson);
    });
  }
}
