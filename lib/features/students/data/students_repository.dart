import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/top_up_method.dart';
import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/network/file_download.dart';
import 'package:nizom_crm_mobile/core/network/idempotency.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/core/utils/search_text.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_wallet_account.dart';
import 'package:nizom_crm_mobile/features/reports/data/excel_download.dart';
import 'package:nizom_crm_mobile/features/reports/domain/excel_file.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_form.dart';
import 'package:nizom_crm_mobile/features/students/domain/student_list_item.dart';
import 'package:nizom_crm_mobile/features/students/domain/students_filter.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

final studentsRepositoryProvider = Provider<StudentsRepository>(
  (ref) => StudentsRepository(ref.watch(dioProvider)),
);

class StudentsRepository {
  StudentsRepository(this._dio);

  final Dio _dio;

  /// The filter of the list, the same for the page and for the Excel file: the file has the
  /// rows of the table, whatever page is on screen.
  static Map<String, Object> _query({
    required String search,
    required int? centerId,
    required StudentsFilter filter,
  }) => {
    if (search.isNotEmpty) 'search': personSearchText(search),
    'centerId': ?centerId,
    'active': ?filter.status?.value,
    'paymentStatus': ?filter.payment?.value,
    'groupId': ?filter.groupId,
    'courseId': ?filter.courseId,
    'gender': ?filter.gender?.value,
    'minAge': ?filter.age?.minAge,
    'maxAge': ?filter.age?.maxAge,
    if (filter.birthYear case final year?) ...{
      'birthdayFrom': formatApiDate(DateTime(year)),
      'birthdayTo': formatApiDate(DateTime(year, 12, 31)),
    },
  };

  /// `GET /api/Student/filter` -> a page of students. The server keeps to the role: a mentor
  /// gets only the students of their groups, Admin and Manager their branch, a SuperAdmin every
  /// branch or the picked [centerId].
  Future<PaginatedResponse<StudentListItem>> getPage({
    required int pageNumber,
    required int pageSize,
    String search = '',
    int? centerId,
    StudentsFilter filter = const StudentsFilter(),
  }) {
    return guardApi(() async {
      final response = await _dio.get<JsonObject>(
        '/Student/filter',
        queryParameters: {
          'pageNumber': pageNumber,
          'pageSize': pageSize,
          ..._query(search: search, centerId: centerId, filter: filter),
        },
      );
      return response.page(StudentListItem.fromJson);
    });
  }

  /// `POST /api/Export/students`: every student the list shows with the same search and chips
  /// (Admin, Manager, SuperAdmin; the columns are the server's default).
  Future<ExcelFile> exportStudents({
    String search = '',
    int? centerId,
    StudentsFilter filter = const StudentsFilter(),
  }) => downloadExcel(
    _dio,
    '/Export/students',
    body: {
      'filter': _query(search: search, centerId: centerId, filter: filter),
      'columns': const <String>[],
    },
    fallbackName: 'students.xlsx',
  );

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

  /// `POST /api/StudentAccounts/withdraw` -> the wallet with its new balance: money given back to
  /// the client from the wallet, never more than the balance. [reason] (5 characters or more) is
  /// seen by the manager and on the client's online receipt (`nizom-docs/api/wallet.md` §2).
  Future<StudentWalletAccount?> withdraw({
    required String accountCode,
    required num amount,
    required TopUpMethod method,
    required String reason,
    required String idempotencyKey,
  }) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/StudentAccounts/withdraw',
        data: {
          'accountCode': accountCode,
          'amount': amount,
          'reason': reason,
          'method': method.apiValue,
        },
        options: withIdempotencyKey(idempotencyKey),
      );
      return response.dataObject<StudentWalletAccount?>(
        StudentWalletAccount.fromJson,
        orElse: () => null,
      );
    });
  }

  /// `POST /api/StudentAccounts/antigravity`: cancels the wallet operation [operationId] (a
  /// mistaken top-up, say) with a line of the opposite sign; once only (`wallet.md` §3). Returns
  /// the reversal row's `amount` (what actually went back to the wallet; may differ from the
  /// original charge when a discount changed, including `0`).
  Future<num?> reverse({
    required int operationId,
    required String reason,
    required String idempotencyKey,
  }) {
    return guardApi(() async {
      final response = await _dio.post<JsonObject>(
        '/StudentAccounts/antigravity',
        data: {'originalTransactionId': operationId, 'managerReason': reason},
        options: withIdempotencyKey(idempotencyKey),
      );
      return response.dataObject<num?>(
        (json) => looseNum(json['amount']),
        orElse: () => null,
      );
    });
  }

  /// `POST /api/Student` (form-data): a new student with a login and a wallet; the login and
  /// password go to the student by SMS. Admin and Manager always add to their own branch; a
  /// SuperAdmin names the branch in [centerId]. The answer has no id.
  Future<void> create(StudentForm form, {int? centerId}) {
    return guardApi(() async {
      await _dio.post<JsonObject>(
        '/Student',
        data: FormData()
          ..fields.addAll([
            ...form.toFields(edit: false),
            if (centerId != null) MapEntry('CenterId', '$centerId'),
          ]),
      );
    });
  }

  /// `PUT /api/Student/{id}` (form-data): replaces the student's details. Fields not sent are
  /// cleared (the birthday too), so [form] carries everything the card shows.
  Future<void> update(int id, StudentForm form) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/Student/$id',
        data: FormData()..fields.addAll(form.toFields(edit: true)),
      );
    });
  }

  /// `PUT /api/Student/profile/{id}`: a new photo of the student (`photo`, an image file).
  Future<void> updatePhoto(int id, List<int> bytes, String fileName) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/Student/profile/$id',
        data: FormData.fromMap({
          'photo': MultipartFile.fromBytes(bytes, filename: fileName),
        }),
      );
    });
  }

  /// `PUT /api/Student/document/{id}`: the student's document (`document`: pdf, Word, Excel or a
  /// picture, up to 50 MB); the old file is replaced.
  Future<void> updateDocument(int id, List<int> bytes, String fileName) {
    return guardApi(() async {
      await _dio.put<JsonObject>(
        '/Student/document/$id',
        data: FormData.fromMap({
          'document': MultipartFile.fromBytes(bytes, filename: fileName),
        }),
      );
    });
  }

  /// `GET /api/Student/document/{id}`: the document's bytes; without a file the server says 404.
  Future<Uint8List> document(int id) =>
      downloadBytes(_dio, '/Student/document/$id');

  /// `DELETE /api/Student/{id}`: hides the student and their login (a soft delete).
  Future<void> delete(int id) {
    return guardApi(() async {
      await _dio.delete<JsonObject>('/Student/$id');
    });
  }
}
