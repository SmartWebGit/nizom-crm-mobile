import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/candidate_status.dart';
import 'package:nizom_crm_mobile/core/enums/knowledge_level.dart';
import 'package:nizom_crm_mobile/core/enums/preferred_time.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate.dart';
import 'package:nizom_crm_mobile/features/candidates/domain/candidate_search.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final candidatesRepositoryProvider = Provider<CandidatesRepository>(
  (ref) => CandidatesRepository(ref.watch(dioProvider)),
);

/// Applications to study (`nizom-docs/api/leads-candidates.md`, "Анкеты кандидатов"). Admin and
/// Manager see their branch, a SuperAdmin every branch or the picked one.
class CandidatesRepository {
  CandidatesRepository(this._dio);

  final Dio _dio;

  /// `GET /api/candidates` -> a page of applications, newest first. [search] is a name or, when it
  /// is digits, a phone (see [CandidateSearch]).
  Future<PaginatedResponse<Candidate>> page({
    required int pageNumber,
    required int pageSize,
    CandidateStatus? status,
    String search = '',
    int? centerId,
    int? courseId,
    PreferredTime? preferredTime,
    KnowledgeLevel? knowledgeLevel,
  }) {
    final query = CandidateSearch.parse(search);
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/candidates',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          'status': ?status?.value,
          'fullName': ?query.fullName,
          'phoneNumber': ?query.phoneNumber,
          'centerId': ?centerId,
          'courseId': ?courseId,
          'preferredTime': ?preferredTime?.value,
          'knowledgeLevel': ?knowledgeLevel?.value,
        },
      );
      return response.page(Candidate.fromJson);
    });
  }

  /// `PATCH /api/candidates/{id}/status`: any status may follow any other.
  Future<void> setStatus(int id, CandidateStatus status) {
    return guardApi(() async {
      await _dio.patch<Object?>(
        '/candidates/$id/status',
        data: {'status': status.value},
      );
    });
  }

  /// `POST /api/candidates/public`: the web's "Add a candidate" sends the site's form too, with
  /// the branch it goes to. The new application is "New".
  Future<void> create({
    required int centerId,
    required String fullName,
    required String phoneNumber,
    required int age,
    String parentPhoneNumber = '',
    int? courseId,
    PreferredTime? preferredTime,
    String notes = '',
  }) {
    return guardApi(() async {
      await _dio.post<Object?>(
        '/candidates/public',
        data: {
          'centerId': centerId,
          'fullName': fullName,
          'phoneNumber': phoneNumber,
          'age': age,
          if (parentPhoneNumber.isNotEmpty)
            'parentPhoneNumber': parentPhoneNumber,
          'courseId': ?courseId,
          'preferredTime': ?preferredTime?.value,
          if (notes.isNotEmpty) 'notes': notes,
        },
      );
    });
  }
}
