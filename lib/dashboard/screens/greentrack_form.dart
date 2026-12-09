import 'package:flutter/material.dart';
import 'package:proyek_uas/dashboard/models/greentrack.dart';
import 'package:proyek_uas/dashboard/services/api_client.dart';
import 'package:proyek_uas/authentication/services/api_client.dart' as auth;

class GreenTrackFormPage extends StatefulWidget{
    const GreenTrackFormPage({super.key});

    @override
    State<GreenTrackFormPage> createState() => _GreenTrackFormPageState();
}

class _GreenTrackFormPageState extends State<GreenTrackFormPage> {
    final _formKey = GlobalKey<FormState>();
    
    final _nicknameController = TextEditingController();
    final _descriptionController = TextEditingController();


    String _greentrackNickname = "";
    String _greentrackDescription = "";
    static const Color darkGreen = Color(0xFF244C36);
    static const Color sage = Color(0xFF527A52);
    static const Color mint = Color(0xFFE9FFED);

    @override
    void dispose(){
      _nicknameController.dispose();
      _descriptionController.dispose();
      super.dispose();
    }

    void _submitGreentrack() async {
      if (_formKey.currentState!.validate()){
        _greentrackNickname: _nicknameController.text.trim(); 
        _greentrackDescription:_descriptionController.text.trim();
        await ApiClient(auth.ApiClient()).createGreentrack(nickname: _greentrackNickname, description: _greentrackDescription);
      }
    }

    @override
    Widget build(BuildContext context){
        return Scaffold(
          backgroundColor: mint,
            appBar: AppBar(
                title: const Center(child: Text("Daftarkan Dirimu ke Greentrack!", style: TextStyle(fontSize: 20, fontWeight: FontWeight(600), color: mint),)),
                backgroundColor: darkGreen,
                foregroundColor: Colors.black,
            ),
            body: Form(
                key: _formKey,
                child: SingleChildScrollView(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                            //Input Nickname Greentrack
                            Padding(padding: const EdgeInsets.all(8.0),
                            child: TextFormField(
                                controller: _nicknameController,
                                decoration: InputDecoration(
                                    hintText: "Masukkan Nickname untuk Greentrack mu",
                                    labelText: "Nickname Greentrack",
                                    hintStyle: TextStyle(color: darkGreen),
                                    labelStyle: TextStyle(color: darkGreen),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(3.0)),
                                ),
                                onChanged: (String? value){
                                    setState(() {
                                      _greentrackNickname = value!;
                                    });
                                },
                                validator: (String? value){
                                    if(value == null || value.trim().isEmpty){
                                        return "Mohon isi nickname untuk Greentrack!";
                                    }
                                    return null;
                                },
                            ),
                            ),
                            //Input deskripsi Greentrack
                            Padding(padding: const EdgeInsets.all(8.0),
                            child: TextFormField(
                                controller: _descriptionController,
                                decoration: InputDecoration(
                                    hintText: "Ceritakan ketertarikan mu untuk mendaftarkan diri ke Greentrack",
                                    labelText: "Deskripsi Greentrack",
                                    hintStyle: TextStyle(color: darkGreen),
                                    labelStyle: TextStyle(color: darkGreen),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(3.0)),
                                ),
                                onChanged: (String? value){
                                    setState(() {
                                      _greentrackDescription = value!;
                                    });
                                },
                                validator: (String? value){
                                    if(value == null || value.trim().isEmpty){
                                        return "Mohon isi deskripsi untuk Greentrack!";
                                    }
                                    return null;
                                },
                            ),
                            ),
                            FloatingActionButton(
                            onPressed: _submitGreentrack,
                            backgroundColor: sage,
                            foregroundColor: darkGreen,
                            child: 
                              Icon(Icons.add),
                          ),
                        ],
                    ),
                ),
            ),
        );
    }
}