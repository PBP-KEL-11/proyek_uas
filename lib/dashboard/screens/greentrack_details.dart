import 'package:flutter/material.dart';
import 'package:proyek_uas/dashboard/models/greentrack.dart';

class GreentrackDetails extends StatelessWidget {
  final Greentrack greentrackData;
  const GreentrackDetails(this.greentrackData,{super.key});
  static const Color darkGreen = Color(0xFF244C36);
  static const Color sage = Color(0xFF527A52);
  static const Color mint = Color(0xFFE9FFED);
  @override
  Widget build(BuildContext context){
    String nickname = greentrackData.greentrackNickname;
    String description = greentrackData.greentrackDescription;
    int? levelNum = greentrackData.levelNumber;
    int? maxXP = greentrackData.xpMax;
    int? curXP = greentrackData.currentXP;
    String? levelName = greentrackData.currentLevel;
    String? badge = greentrackData.activeBadge;
    return Scaffold(
      backgroundColor: mint,
      appBar: AppBar(
        title:const Text('Detail Greentrack', style: TextStyle(fontSize: 20, fontWeight: FontWeight(600), color: mint),),
        backgroundColor: darkGreen,
        foregroundColor: Colors.black,
        ),
      body:Center(
         child:Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(nickname, style: TextStyle(fontSize: 30, fontWeight: FontWeight(600), color: darkGreen),),
            Text("Level $levelNum", style: TextStyle(fontSize: 20, fontWeight: FontWeight(300)),),
            Text(levelName, style: TextStyle(fontSize: 25, fontWeight: FontWeight(300), color: darkGreen),),
            Text("Progress: $curXP XP/$maxXP XP", style: TextStyle(fontSize: 24, fontWeight: FontWeight(200)),),
            Icon(Icons.badge, size:20,),
            Text(badge, style: TextStyle(fontSize: 27, fontWeight: FontWeight(300), color: darkGreen),),
            Text(description, style: TextStyle(fontSize: 22),),
          ],
        )
      ),
    );
  }

}