import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/classrooms/domain/classroom_option.dart';

final classroomsRepositoryProvider = Provider<ClassroomsRepository>(
  (ref) => ClassroomsRepository(ref.watch(dioProvider)),
);

class ClassroomsRepository {
  ClassroomsRepository(this._dio);

  final Dio _dio;

  /// The most `GET /api/Classroom` gives in one page; a branch has far fewer rooms.
  static const maxPageSize = 200;

  /// `GET /api/Classroom` -> the classrooms of the person's branch (SuperAdmin: of every branch),
  /// inactive ones included, in "human" order (`nizom-docs/api/classrooms-schedule.md`).
  Future<List<ClassroomOption>> getAll() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Classroom',
        queryParameters: {'pageNumber': 1, 'pageSize': maxPageSize},
      );
      return response.page(ClassroomOption.fromJson).data;
    });
  }
}
