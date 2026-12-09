import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:proyek_uas/authentication/services/api_client.dart';
import 'package:proyek_uas/authentication/services/auth_state.dart';
import '../widgets/register_card.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _password1Controller = TextEditingController();
  final _password2Controller = TextEditingController();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _fullNameController.dispose();
    _password1Controller.dispose();
    _password2Controller.dispose();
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
  // PROSES REGISTER (AuthState)
  // =====================================
  Future<void> _register() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthState>();
    setState(() => _isSubmitting = true);

    try {
      await auth.register(
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        fullName: _fullNameController.text.trim(),
        password1: _password1Controller.text,
        password2: _password2Controller.text,
      );

      if (!mounted) return;
      _showMessage('Akun berhasil dibuat. Selamat datang!');

      // Halaman ini dibuka lewat Navigator.push dari LoginPage, jadi perlu
      // di-pop supaya MainPage (di balik AuthGuard) kelihatan.
      Navigator.of(context).pop();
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
  // NAVIGASI KEMBALI KE LOGIN
  // =====================================
  void _backToLogin() {
    Navigator.of(context).pop();
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: const Color(0xFF1E1E1E), // sama seperti login
    body: LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 420,
                minHeight: constraints.maxHeight,
              ),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFDDF2D8),
                      Color(0xFFB6D4B9),
                      Color(0xFFD5EED2),
                    ],
                    stops: [0.0, 0.5, 1.0],
                  ),
                ),
                child: RegisterCard(
                  formKey: _formKey,
                  usernameController: _usernameController,
                  emailController: _emailController,
                  fullNameController: _fullNameController,
                  password1Controller: _password1Controller,
                  password2Controller: _password2Controller,
                  onBackToLogin: _backToLogin,
                  onRegister: _register,
                  isLoading: _isSubmitting,
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
}
