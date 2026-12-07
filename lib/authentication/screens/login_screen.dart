import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:proyek_uas/authentication/services/api_client.dart';
import 'package:proyek_uas/authentication/services/auth_state.dart';
import '../widgets/login_card.dart';
import '../screens/register_screen.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  String _username = '';
  String _password = '';
  bool _isSubmitting = false;

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red.shade700 : null,
        ),
      );
  }

  // =====================================
  // PROSES LOGIN (LEWAT AuthState)
  // =====================================
  Future<void> _login() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    // Ambil AuthState SEBELUM await, supaya tidak memakai context sesudahnya.
    final auth = context.read<AuthState>();

    setState(() {
      _isSubmitting = true;
    });

    try {
      await auth.login(_username.trim(), _password);

      if (!mounted) return;

      _showMessage('Login berhasil. Selamat datang, ${auth.user?['username']}!');

    } on ApiException catch (e) {
      if (!mounted) return;

      _showMessage(e.message, isError: true);
    } catch (_) {
      if (!mounted) return;

      _showMessage(
        'Tidak dapat terhubung ke server. Periksa koneksi dan alamat API.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  // =====================================
  // NAVIGASI REGISTER
  // =====================================
  void _register() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 420,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // LOGIN CARD
                      SizedBox(
                        height: constraints.maxHeight < 882
                            ? 850
                            : constraints.maxHeight - 32,
                        child: LoginCard(
                          formKey: _formKey,
                          onUsernameChanged: (value) => _username = value,
                          onPasswordChanged: (value) => _password = value,
                          isLoading: _isSubmitting,
                          onLogin: _login,
                          onRegister: _register,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
