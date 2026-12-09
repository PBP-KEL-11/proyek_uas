import 'package:proyek_uas/dashboard/models/greentrack.dart';
import 'package:provider/provider.dart';
import 'package:proyek_uas/dashboard/screens/greentrack_details.dart';
import 'package:proyek_uas/dashboard/screens/greentrack_form.dart';
import 'package:proyek_uas/dashboard/services/api_client.dart';
import 'package:flutter/material.dart';

class GreentrackList extends StatefulWidget {
  const GreentrackList({super.key});
  @override
  State<GreentrackList> createState() => _GreentrackListState();   
}

class _GreentrackListState extends State<GreentrackList>{
  late Future<List<Greentrack>> _greentrackFuture;

   @override
  void initState() {
    super.initState();
    _greentrackFuture = context.read<ApiClient>().getGreentrackList();
  }

  Future<void> _reload() async {
    final future = context.read<ApiClient>().getGreentrackList();
    setState(() {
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
        title: const Center(child: Text("Daftar Pemain Greentrack", style: TextStyle(fontSize: 20, fontWeight: FontWeight(600), color: mint),)),
        backgroundColor: darkGreen,
        foregroundColor: Colors.black,
        ),
      body: FutureBuilder<List<Greentrack>>(
        future: _greentrackFuture,
        builder: (context, snapshot) {
          if(snapshot.connectionState == ConnectionState.waiting){
            return const Center(child: CircularProgressIndicator());
          }
          if(snapshot.hasError){
            final error = snapshot.error;
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Terjadi Error Saat Meload Greentrack Mu! :( ($error)", style: TextStyle(fontSize: 24, fontWeight: FontWeight(400)),),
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

          final greentrackList = snapshot.data ?? const <Greentrack>[];
          if(greentrackList.isEmpty){
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text("Belum terdapat pemain Greentrack", style: TextStyle(fontSize: 24, fontWeight: FontWeight(400)),),
                  Text("Jadilah Yang pertama Bergabung Greentrack!", style: TextStyle(fontSize: 20, fontWeight: FontWeight(400)),),
                  FloatingActionButton(
                    onPressed: () {Navigator.push(context, MaterialPageRoute(builder: (context)=>GreenTrackFormPage()));},
                    backgroundColor: sage,
                    foregroundColor: darkGreen,
                    child: 
                      Text("Gabung Greentrack", style: TextStyle(color: mint, fontWeight: FontWeight(400)),),
                  )
                ],
              ),
            );
          }
          return RefreshIndicator(onRefresh:() async {
            return Future<void>.delayed(const Duration(seconds: 3));
          },
           child: ListView.builder(
            itemCount: greentrackList.length,
            itemBuilder:(context, index) {
              if (index == greentrackList.length-1) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: FloatingActionButton(
                    onPressed: () {Navigator.push(context, MaterialPageRoute(builder: (context)=>GreenTrackFormPage()));},
                    backgroundColor: sage,
                    foregroundColor: darkGreen,
                    child: 
                      Text("Gabung atau Tambah Greentrack", style: TextStyle(color: mint, fontWeight: FontWeight(400)),),
                  )
                );
              }
              String currentNickname = greentrackList[index].greentrackNickname;
              String? currentLevelName = greentrackList[index].currentLevel;
              int? currentlevelNumber = greentrackList[index].levelNumber;
              return ListTile(
                leading: const Icon(Icons.person),
                title: Text(
                  "$currentNickname - $currentLevelName",
                  style: TextStyle(color:Colors.black, fontSize: 14, fontWeight:FontWeight(300))),
                trailing: Text(
                  "Lvl. $currentlevelNumber",
                  style: TextStyle(color:darkGreen, fontSize: 12, fontWeight:FontWeight(200))),
                onTap: (){Navigator.push(context, MaterialPageRoute(builder: (context)=>GreentrackDetails(greentrackList[index])));},
              );
            },
           )
           );
        },
      ),
    );
  }
}