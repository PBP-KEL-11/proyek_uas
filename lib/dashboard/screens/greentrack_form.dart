import 'package:flutter/material.dart';

class GreenTrackFormPage extends StatefulWidget{
    const GreenTrackFormPage({super.key});

    @override
    State<GreenTrackFormPage> createState() => _GreenTrackFormPageState();
}

class _GreenTrackFormPageState extends State<GreenTrackFormPage> {
    final _formKey = GlobalKey<FormState>();

    String _greentrackNickname = "";
    String _greentrackDescription = "";

    @override
    Widget build(BuildContext context){
        return Scaffold(
            appBar: AppBar(
                title: const Center(child: Text("Daftarkan Dirimu ke Greentrack!")),
                backgroundColor: Colors.greenAccent,
                foregroundColor: Colors.green,
            ),
            body: Form(
                key: _formKey,
                child: SingleChildScrollView(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            //Input Nickname Greentrack
                            Padding(padding: const EdgeInsets.all(8.0),
                            child: TextFormField(
                                style: TextStyle(),
                                decoration: InputDecoration(
                                    hintText: "Masukkan Nickname untuk Greentrack mu",
                                    labelText: "Nickname Greentrack",
                                    hintStyle: TextStyle(),
                                    labelStyle: TextStyle(),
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
                                style: TextStyle(),
                                decoration: InputDecoration(
                                    hintText: "Ceritakan ketertarikan mu untuk mendaftarkan diri ke Greentrack",
                                    labelText: "Deskripsi Greentrack",
                                    hintStyle: TextStyle(),
                                    labelStyle: TextStyle(),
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
                        ],
                    ),
                ),
            ),
        );
    }
}