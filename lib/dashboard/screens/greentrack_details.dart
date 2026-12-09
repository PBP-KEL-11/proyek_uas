import 'package:provider/provider.dart';
import 'package:proyek_uas/dashboard/screens/greentrack_form.dart';
import 'package:flutter/material.dart';
import 'package:proyek_uas/dashboard/services/api_client.dart';
import 'package:proyek_uas/dashboard/models/greentrack.dart';

class GreentrackDetails extends StatefulWidget{
  const GreentrackDetails({super.key});

  @override
  State<GreentrackDetails> createState() => _GreentrackDetailState();
}

class _GreentrackDetailState extends State<GreentrackDetails> {
  late Future<Greentrack>? _greentrackFuture;

  @override
  void initState() {
    super.initState();
    _greentrackFuture = context.read<ApiClient>().greentrackDetails();
  }

  Future<void> _reload() async{
    final future = context.read<ApiClient>().greentrackDetails();
    setState((){
      _greentrackFuture = future;
    });
    await future;
  }
  static const Color darkGreen = Color(0xFF244C36);
  static const Color sage = Color(0xFF527A52);
  static const Color mint = Color(0xFFE9FFED);
  @override
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: mint,
      appBar: AppBar(
        title: const Center(child: Text("Daftarkan Dirimu ke Greentrack!", style: TextStyle(fontSize: 20, fontWeight: FontWeight(600)),)),
        backgroundColor: darkGreen,
        foregroundColor: Colors.black,
      ),
      body: FutureBuilder<Greentrack>(
        future: _greentrackFuture,
         builder:(context, snapshot){
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            return Center(
              child: Column(
                children: [
                  Text("Terjadi Error Saat Meload Greentrack Mu! :( ($error)"),
                  FloatingActionButton(
                    onPressed: _reload,
                    backgroundColor: sage,
                     foregroundColor: darkGreen,
                    child: 
                      Icon(Icons.replay_rounded),
                  ),
                ],
              ),
            );
          }
          final Greentrack? greentrackData = snapshot.data;
          if(greentrackData == null){
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const GreenTrackFormPage()));
          }
          else{
          String nickname = greentrackData.greentrackNickname;
          String description = greentrackData.greentrackDescription;
          int? levelNum = greentrackData.levelNumber;
          int? maxXP = greentrackData.xpMax;
          int? curXP = greentrackData.currentXP;
          String? levelName = greentrackData.currentLevel;
          String? badge = greentrackData.activeBadge; 
          return Center(
            child:Column(
            children: [
              Text(nickname, style: TextStyle(fontSize: 20, fontWeight: FontWeight(600), color: darkGreen),),
              Text("Level $levelNum", style: TextStyle(fontSize: 16, fontWeight: FontWeight(300)),),
              Text(levelName, style: TextStyle(fontSize: 18, fontWeight: FontWeight(300), color: darkGreen),),
              Text("Progress: $curXP XP/$maxXP XP", style: TextStyle(fontSize: 16, fontWeight: FontWeight(200)),),
              Icon(Icons.badge, size: 20,),
              Text(badge, style: TextStyle(fontSize: 18, fontWeight: FontWeight(300), color: darkGreen),),
              Text(description, style: TextStyle(fontSize: 15),),
            ],
          )
          );
          }
          return SizedBox.shrink();
         } 
         )
    );
  }
}

