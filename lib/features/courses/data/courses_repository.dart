import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/courses/domain/course_option.dart';

final coursesRepositoryProvider = Provider<CoursesRepository>(
  (ref) => CoursesRepository(ref.watch(dioProvider)),
);

class CoursesRepository {
  CoursesRepository(this._dio);

  final Dio _dio;

  /// `GET /api/Course/simple` -> `{ data: [{ id, courseName }] }`
  Future<List<CourseOption>> simple() {
    return guardApi(() async {
      final response = await _dio.get<Map<String, dynamic>>('/Course/simple');
      final items = response.data?['data'] as List<dynamic>? ?? const [];
      return items
          .map((item) => CourseOption.fromJson(item as Map<String, dynamic>))
          .toList();
    });
  }
}
