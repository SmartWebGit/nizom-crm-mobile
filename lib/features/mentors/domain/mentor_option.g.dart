// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mentor_option.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MentorOption _$MentorOptionFromJson(Map<String, dynamic> json) =>
    _MentorOption(
      id: (json['id'] as num?)?.toInt() ?? 0,
      fullName: json['fullName'] as String? ?? '',
      hasActiveContract: json['hasActiveContract'] as bool? ?? true,
      activeStatus: (json['activeStatus'] as num?)?.toInt() ?? 0,
    );
