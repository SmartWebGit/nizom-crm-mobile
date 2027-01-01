import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';

final mentorTodayRepositoryProvider = Provider<MentorTodayRepository>(
  (ref) => MentorTodayRepository(ref.watch(dioProvider)),
);

/// The lessons behind the mentor's "Today": the day's lessons and the past ones left unmarked.
/// The teacher is taken from the token, so neither request names him.
class MentorTodayRepository {
  MentorTodayRepository(this._dio);

  final Dio _dio;

  /// How many unmarked lessons "Today" lists; the counter shows them all.
  static const int unmarkedPageSize = 10;

  /// `GET /api/Dashboard/today-lessons`: today by Dushanbe, the whole day on one page.
  Future<List<DayLesson>> todayLessons() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Dashboard/today-lessons',
        queryParameters: {'date': dushanbeToday()},
      );
      return response.dataObject(
        (day) => [
          for (final item in day['items'] as List? ?? const [])
            if (item is JsonObject) DayLesson.fromJson(item),
        ],
        orElse: () => const [],
      );
    });
  }

  /// `GET /api/Journal/unmarked-lessons`: from the 1st of last month to yesterday, newest first.
  Future<UnmarkedLessons> unmarkedLessons() {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Journal/unmarked-lessons',
        queryParameters: {'pageNumber': 1, 'pageSize': unmarkedPageSize},
      );
      final page = response.page(UnmarkedLesson.fromJson);
      // The counter never says fewer than the rows under it, even if the total comes short.
      return UnmarkedLessons(
        lessons: page.data,
        total: max(page.totalRecords, page.data.length),
      );
    });
  }
}
