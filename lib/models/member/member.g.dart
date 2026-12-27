// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Member _$MemberFromJson(Map<String, dynamic> json) => _Member(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  color: (json['color'] as num).toInt(),
  email: json['email'] as String? ?? '',
  jobTitle: json['jobTitle'] as String? ?? '',
  active: json['active'] as bool? ?? true,
);

Map<String, dynamic> _$MemberToJson(_Member instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'color': instance.color,
  'email': instance.email,
  'jobTitle': instance.jobTitle,
  'active': instance.active,
};
