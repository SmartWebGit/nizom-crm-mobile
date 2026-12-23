// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payroll_substitution.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayrollSubstitution _$PayrollSubstitutionFromJson(Map<String, dynamic> json) =>
    _PayrollSubstitution(
      date: parseDay(json['date']),
      groupName: trimmedString(json['groupName']),
      coversOther: _isCover(json['direction']),
      otherMentorName: trimmedString(json['otherMentorName']),
      isHeld: json['isHeld'] as bool? ?? true,
      isUnplanned: json['isUnplanned'] as bool? ?? false,
    );
