import 'package:flutter/material.dart';
import 'package:proyek_uas/pages/green_track.dart';

import 'pages/kebun_page.dart';
import 'pages/plant_page.dart';
import 'pages/notes_page.dart';
import 'pages/schedule_page.dart';
import 'pages/profile_page.dart';
import 'widgets/app_bottom_nav.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Proyek UAS',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green), // Warna hijau tema Tanamin
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  // Daftar halaman (5 modul)
  static const List<Widget> _pages = [
    KebunPage(),
    NotesPage(),
    SchedulePage(),
    PlantPage(),
     // Asumsi dashboard/kebun disatukan
    GreenTrack()
  ];

  void _onDestinationSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _selectedIndex, 
        onTap: _onDestinationSelected,
        )
    );
  }
}