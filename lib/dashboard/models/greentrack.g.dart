// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'greentrack.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Greentrack _$GreentrackFromJson(Map<String, dynamic> json) => Greentrack(
  id: json['id'] as String?,
  greentrackNickname: json['greentrack_nickname'] as String,
  greentrackDescription: json['greentrack_description'] as String,
  currentXP: (json['current_x_p'] as num).toInt(),
  xpMax: (json['xp_max'] as num).toInt(),
  levelNumber: (json['level_number'] as num).toInt(),
  currentLevel: json['current_level'] as String,
  activeBadge: json['active_badge'] as String,
);

Map<String, dynamic> _$GreentrackToJson(Greentrack instance) =>
    <String, dynamic>{
      'greentrack_nickname': instance.greentrackNickname,
      'greentrack_description': instance.greentrackDescription,
      'current_x_p': instance.currentXP,
      'xp_max': instance.xpMax,
      'level_number': instance.levelNumber,
      'current_level': instance.currentLevel,
      'active_badge': instance.activeBadge,
    };
