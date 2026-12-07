import 'package:json_annotation/json_annotation.dart';

part 'greentrack.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Greentrack {
  const Greentrack({
    required this.greentrackNickname,
    required this.greentrackDescription,
    this.user,
    this.currentXP,
    this.xpMax,
    this.levelNumber,
    this.currentLevel,
    this.activeBadge,
  }
  );
  factory Greentrack.fromJson(Map<String, dynamic> json)=> _$GreentrackFromJson(json);

  @JsonKey(includeToJson: false)
  final String greentrackNickname;
  final String greentrackDescription;
  final String? user;
  final int? currentXP;
  final int? xpMax;
  final int? levelNumber;
  final String? currentLevel;
  final String? activeBadge;

  Map<String, dynamic> toJson() => _$GreentrackToJson(this); 
}