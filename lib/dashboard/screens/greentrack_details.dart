import 'package:flutter/material.dart';
import 'package:proyek_uas/dashboard/screens/greentrack_admin_list.dart';
import 'package:proyek_uas/dashboard/models/greentrack.dart';

class GreentrackDetails extends StatelessWidget {
  final Greentrack greentrackData;
  const GreentrackDetails(this.greentrackData,{super.key});
  @override
  Widget build(BuildContext context){
    String nickname = greentrackData.greentrackNickname;
    String description = greentrackData.greentrackDescription;
    String? username = greentrackData.user;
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
            Text("Username: $username", style: TextStyle(),),
            Text("Level $levelNum", style: TextStyle(),),
            Text("$levelName", style: TextStyle(),),
            Text("Progress: $curXP XP/$maxXP XP", style: TextStyle(),),
            Icon(Icons.badge),
            Text("$badge", style: TextStyle(),),
            Text(description, style: TextStyle(),),
          ],
        )
      ),
    );
  }

}