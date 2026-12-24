// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_list_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudentListItem _$StudentListItemFromJson(Map<String, dynamic> json) =>
    _StudentListItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      fullName: json['fullName'] as String? ?? '',
      imageUrl: fileUrl(json['imagePath']),
      phone: nonEmptyString(json['phone']),
      walletBalance: looseNum(json['walletBalance']),
      groups:
          (json['groups'] as List<dynamic>?)
              ?.map((e) => StudentGroupLink.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );

_StudentGroupLink _$StudentGroupLinkFromJson(Map<String, dynamic> json) =>
    _StudentGroupLink(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      isCluster: _isCluster(json['type']),
    );
