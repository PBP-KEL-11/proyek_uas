import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:proyek_uas/dashboard/services/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:proyek_uas/dashboard/models/greentrack.dart';

class GreentrackDetails extends StatelessWidget {
  const GreentrackDetails({super.key});

  @override
  Widget build(BuildContext context){
    final Map<String, dynamic> jsonMap = jsonDecode({"user":context.});
    Greentrack greentrackData = Greentrack.fromJson(jsonMap);
    String nickname = greentrackData.greentrackNickname;
    String description = greentrackData.greentrackDescription;
    int? levelNum = greentrackData.levelNumber;
    int? maxXP = greentrackData.xpMax;
    int? curXP = greentrackData.currentXP;
    String? levelName = greentrackData.currentLevel;
    String? badge = greentrackData.activeBadge;
    return Scaffold(
      appBar: AppBar(title:const Text('DETAIL GREENTRACK')),
      body:Center(
         child:Column(
          children: [
            Text(nickname, style: TextStyle(),),
            Text("Level $levelNum", style: TextStyle(),),
            Text(levelName, style: TextStyle(),),
            Text("Progress: $curXP XP/$maxXP XP", style: TextStyle(),),
            Icon(Icons.badge),
            Text(badge, style: TextStyle(),),
            Text(description, style: TextStyle(),),
          ],
        )
      ),
    );
  }

}