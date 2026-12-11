import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/top_up_method.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/network/idempotency.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_wallet_account.dart';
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

  /// `POST /api/StudentAccounts/topup` -> the wallet with its new balance (`null` when the answer
  /// has none: the money is in all the same, so it is no error). Money moves, so the
  /// request carries [idempotencyKey]: one key per person's action, the same on a resend
  /// (`nizom-docs/api/wallet.md` §1, `idempotency.md`). The server then pays the due months from
  /// the new balance by itself.
  Future<StudentWalletAccount?> topUp({
    required String accountCode,
    required num amount,
    required TopUpMethod method,
    required String idempotencyKey,
    String notes = '',
  }) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/StudentAccounts/topup',
        data: {
          'accountCode': accountCode,
          'amount': amount,
          'method': method.apiValue,
          if (notes.isNotEmpty) 'notes': notes,
        },
        options: withIdempotencyKey(idempotencyKey),
      );
      return response.dataObject<StudentWalletAccount?>(
        StudentWalletAccount.fromJson,
        orElse: () => null,
      );
    });
  }
}
