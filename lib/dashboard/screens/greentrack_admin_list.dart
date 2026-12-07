import 'package:flutter/material.dart';
import 'package:proyek_uas/dashboard/models/greentrack.dart';
import 'package:provider/provider.dart';
import 'package:proyek_uas/dashboard/screens/greentrack_details.dart';
import 'package:proyek_uas/dashboard/services/api_client.dart';

class GreentrackList extends StatefulWidget {
  const GreentrackList({super.key});

  @override
  State<GreentrackList> createState() => _GreentrackListState();
}

class _GreentrackListState extends State<GreentrackList> {
  late Future<List<Greentrack>> _greentrackFuture;

  @override
  void initState() {
    super.initState();
    _greentrackFuture = context.read<ApiClient>().getGreentrack();
  }

  Future<void> _reload() async {
    final future = context.read<ApiClient>().getGreentrack();
    setState(() {
      _greentrackFuture = future;
    });
    await future;
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title:const Text('DAFTAR PENGGUNA GREENTRACK', style: TextStyle(fontWeight: FontWeight(700)),), backgroundColor: Colors.green,),
      body: FutureBuilder<List<Greentrack>>(
        future: _greentrackFuture,
        builder: (context, snapshot) {
          if(snapshot.connectionState == ConnectionState.waiting){
            return const Center(child: CircularProgressIndicator());
          }
          if(snapshot.hasError){
            if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Ups! Gagal memuat daftar pemain!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight(600)),
                    ),
                    const SizedBox(height: 7),
                    ElevatedButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Muat Ulang'),
                    ),
                  ],
                ),
              ),
            );
          }
          }

          final greentrackList = snapshot.data ?? const <Greentrack>[];
          if(greentrackList.isEmpty){
            //TODO:Add empty message
          }
          return RefreshIndicator(onRefresh:() async {
            return Future<void>.delayed(const Duration(seconds: 3));
          },
           child: ListView.builder(
            itemBuilder:(context, index) {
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
                  style: TextStyle(color:Colors.green, fontSize: 12, fontWeight:FontWeight(200))),
                  onTap:() {Navigator.push(context, MaterialPageRoute(builder: (context) => GreentrackDetails(greentrackList[index])));}
              );
            },
           )
           );
        },
      ),
    );
  }
  

}