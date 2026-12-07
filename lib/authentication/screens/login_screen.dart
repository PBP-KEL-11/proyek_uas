
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:proyek_uas/authentication/services/api_client.dart';
import 'package:proyek_uas/authentication/services/auth_state.dart';
import 'package:proyek_uas/main.dart';
import '../widgets/login_card.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : null,
        ),
      );
  }

  // =====================================
  // PROSES LOGIN (AuthState)
  // =====================================
  Future<void> _login() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthState>();
    setState(() => _isSubmitting = true);

    try {
      await auth.login(
        _usernameController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;
      _showMessage('Login berhasil. Selamat datang, ${auth.user?['username']}!');

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MyApp()),
      );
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
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // =====================================
  // NAVIGASI REGISTER
  // =====================================
  void _register() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Halaman Register belum dibuat.'),
        ),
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
                      // JUDUL HALAMAN
                      const Padding(
                        padding: EdgeInsets.only(
                          left: 0,
                          bottom: 14,
                        ),
                        child: Text(
                          'Login Page',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 22,
                          ),
                        ),
                      ),

                      // LOGIN CARD
                      SizedBox(
                        height: constraints.maxHeight < 882
                            ? 850
                            : constraints.maxHeight - 32,
                        child: LoginCard(
                          formKey: _formKey,
                          usernameController: _usernameController,
                          passwordController: _passwordController,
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
