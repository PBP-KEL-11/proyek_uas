import 'package:json_annotation/json_annotation.dart';

part 'greentrack.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Greentrack {
  @JsonKey(includeToJson: false)
  final String? id;
  final String greentrackNickname;
  final String greentrackDescription;
  final int currentXP;
  final int xpMax;
  final int levelNumber;
  final String currentLevel;
  final String activeBadge;
  
  const Greentrack({
    this.id,
    required this.greentrackNickname,
    required this.greentrackDescription,
    required this.currentXP,
    required this.xpMax,
    required this.levelNumber,
    required this.currentLevel,
    required this.activeBadge,
  }
  );
  factory Greentrack.fromJson(Map<String, dynamic> json) => Greentrack(
      id: (json['user'] ?? '').toString(),
      greentrackNickname: (json['greentrack_nickname'] ?? '').toString(),
      greentrackDescription: (json['greentrack_description'] ?? '').toString(),
      currentXP: (json['current_xp'] as num?)?.toInt() ?? 0,
      xpMax: (json['xp_max'] as num?)?.toInt() ?? 0,
      levelNumber: (json['level_number'] as num?)?.toInt() ?? 0,
      currentLevel: json['current_level']?.toString() ?? '',
      activeBadge: json['active_badge']?.toString() ?? '',
  );

  Map<String, dynamic> toJson() => {
      'id':id,
      'greentrack_nickname':greentrackNickname,
      'greentrack_description':greentrackDescription,
      'current_xp':currentXP,
      'xp_max':xpMax,
      'level_number':levelNumber,
      'current_level':currentLevel,
      'active_badge':activeBadge,
  };
  
}