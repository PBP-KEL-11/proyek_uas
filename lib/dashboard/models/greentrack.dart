import 'package:json_annotation/json_annotation.dart';

part 'greentrack.g.dart';

@JsonSerializable(fieldRename: fieldRename.snake)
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
  factory Greentrack.fromJson(Map<dynamic, dynamic> json)=> _$GreentrackFromJson(json);

  @JsonKey(includeToJson: false)
  final String greentrackNickname;
  final String greentrackDescription;
  final String? user;// Fix this later
  final int? currentXP;
  final int? xpMax;
  final int? levelNumber;
  final String? currentLevel;
  final String? activeBadge;

  Map<dynamic, dynamic> toJson() => _$GreentrackToJson(this); 
}