import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:proyek_uas/authentication/screens/login_screen.dart';
import 'package:proyek_uas/authentication/services/auth_state.dart';

/// menampilkan [child] hanya jika pengguna sudah login.
/// Kalau belum, yang tampil adalah halaman login.
///
/// Widget ini memantau AuthState, jadi saat login berhasil layar otomatis
/// berganti ke [child], dan saat logout otomatis kembali ke halaman login.
class AuthGuard extends StatelessWidget {
  const AuthGuard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.select<AuthState, bool>(
      (auth) => auth.isLoggedIn,
    );

    return isLoggedIn ? child : const LoginPage();
  }
}
