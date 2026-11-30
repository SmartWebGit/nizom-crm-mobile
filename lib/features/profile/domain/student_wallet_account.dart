import 'package:freezed_annotation/freezed_annotation.dart';

part 'student_wallet_account.freezed.dart';
part 'student_wallet_account.g.dart';

/// The student wallet (`GET /api/StudentAccounts/student/{id}`): the code to pay into and what is
/// on it.
@Freezed(toJson: false)
abstract class StudentWalletAccount with _$StudentWalletAccount {
  const factory StudentWalletAccount({
    @JsonKey(defaultValue: '') required String accountCode,
    @JsonKey(defaultValue: 0) required num balance,
    @Default(true) bool isActive,
  }) = _StudentWalletAccount;

  factory StudentWalletAccount.fromJson(Map<String, dynamic> json) =>
      _$StudentWalletAccountFromJson(json);
}
