
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'pages/kebun_page.dart';
import 'pages/plant_page.dart';
import 'pages/notes_page.dart';
import 'pages/schedule_page.dart';
import 'pages/green_track.dart';

import 'authentication/services/api_client.dart';
import 'authentication/services/auth_state.dart';
import 'authentication/screens/login_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Error Debugger
  // FlutterError.onError = (FlutterErrorDetails details) {
  //   FlutterError.presentError(details);

  //   print('\n========== FLUTTER ERROR ==========');
  //   print(details.exceptionAsString());
  //   print('========== STACK TRACE ==========');
  //   print(details.stack ?? 'Stack trace tidak tersedia');
  //   print('====================================\n');
  // };

  // PlatformDispatcher.instance.onError = (error, stack) {
  //   print('\n========== ASYNC ERROR ==========');
  //   print(error);
  //   print('========== STACK TRACE ==========');
  //   print(stack);
  //   print('=================================\n');

  //   return true;
  // };

  final api = ApiClient();

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider(
          create: (_) => AuthState(api),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tanamin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF347338),
        ),
        scaffoldBackgroundColor: const Color(0xFFE9FFED),
      ),
      home: context.watch<AuthState>().isLoggedIn
          ? const MainPage()
          : const LoginPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  static const Color darkGreen = Color(0xFF244C36);
  static const Color sage = Color(0xFF527A52);
  static const Color mint = Color(0xFFE9FFED);

  int _selectedIndex = 0;
  int _scheduleRefreshTrigger = 0;

  final ValueNotifier<int> _gardenRefresh = ValueNotifier<int>(0);

  List<Widget> get _pages => [
        KebunPage(
          refreshSignal: _gardenRefresh,
          onExplorePlants: () => _onDestinationSelected(3),
        ),
        const NotesPage(),
        SchedulePage(
          refreshTrigger: _scheduleRefreshTrigger,
          onOpenJournal: () => _onDestinationSelected(1),
        ),
        PlantPage(
          onGardenChanged: () => _gardenRefresh.value++,
          onOpenGarden: () => _onDestinationSelected(0),
        ),
        const GreenTrack(),
      ];

  @override
  void dispose() {
    _gardenRefresh.dispose();
    super.dispose();
  }

  void _onDestinationSelected(int index) {
    setState(() {
      _selectedIndex = index;

      // Reload Schedule setiap kali tab dibuka.
      if (index == 2) {
        _scheduleRefreshTrigger++;
      }
    });

    if (index == 0) {
      _gardenRefresh.value++;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mint,

      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),

      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: darkGreen,
          indicatorColor: sage,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          height: 78,

          iconTheme:
              WidgetStateProperty.resolveWith<IconThemeData>(
            (states) {
              return const IconThemeData(
                color: Colors.white,
                size: 27,
              );
            },
          ),

          labelTextStyle:
              WidgetStateProperty.resolveWith<TextStyle>(
            (states) {
              final selected =
                  states.contains(WidgetState.selected);

              return GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 10,
                fontWeight: selected
                    ? FontWeight.w600
                    : FontWeight.w400,
              );
            },
          ),
        ),

        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _onDestinationSelected,
          labelBehavior:
              NavigationDestinationLabelBehavior.alwaysShow,
          animationDuration:
              const Duration(milliseconds: 250),

          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Kebun',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment_rounded),
              label: 'Journal',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Schedule',
            ),
            NavigationDestination(
              icon: Icon(Icons.eco_outlined),
              selectedIcon: Icon(Icons.eco),
              label: 'Plants',
            ),
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Greentrack',
            ),
          ],
        ),
      ),
    );
  }
}
