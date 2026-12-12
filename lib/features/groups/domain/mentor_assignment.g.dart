// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mentor_assignment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MentorAssignment _$MentorAssignmentFromJson(Map<String, dynamic> json) =>
    _MentorAssignment(
      id: (json['id'] as num?)?.toInt() ?? 0,
      mentorId: (json['mentorId'] as num?)?.toInt() ?? 0,
      mentorName: json['mentorName'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
