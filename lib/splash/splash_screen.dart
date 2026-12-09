import 'package:flutter/material.dart';
import 'package:proyek_uas/theme/tanamin_palette.dart';
import 'auth_gate.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _goNext();
  }

  Future<void> _goNext() async {
    await Future.delayed(const Duration(seconds: 4));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AuthGate()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TanaminColors.mint,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo bulat
                    Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: TanaminColors.cream,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/logo_tanamin.png',
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.eco,
                            size: 80,
                            color: TanaminColors.forest,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Tanamin',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: TanaminColors.deepForest,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Rawat Tanamanmu,\nTanpa Terlupa Waktu',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: TanaminColors.ink),
                    ),
                    const SizedBox(height: 60),
                    SizedBox(
                      width: 200,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: const LinearProgressIndicator(
                          minHeight: 6,
                          backgroundColor: TanaminColors.sage,
                          valueColor: AlwaysStoppedAnimation(TanaminColors.forest),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Getting Started',
                      style: TextStyle(color: TanaminColors.subInk),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 24),
              child: Column(
                children: [
                  Text(
                    'Made by Group 11',
                    style: TextStyle(color: TanaminColors.subInk, fontSize: 12),
                  ),
                  Text(
                    'Platform Based Programming',
                    style: TextStyle(color: TanaminColors.subInk, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}