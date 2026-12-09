import 'package:flutter/material.dart';
import 'package:proyek_uas/theme/tanamin_palette.dart';

class RegisterCard extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController usernameController;
  final TextEditingController emailController;
  final TextEditingController fullNameController;
  final TextEditingController password1Controller;
  final TextEditingController password2Controller;
  final VoidCallback onRegister;
  final VoidCallback onBackToLogin;
  final bool isLoading;

  const RegisterCard({
    super.key,
    required this.formKey,
    required this.usernameController,
    required this.emailController,
    required this.fullNameController,
    required this.password1Controller,
    required this.password2Controller,
    required this.onRegister,
    required this.onBackToLogin,
    this.isLoading = false,
  });

  @override
  State<RegisterCard> createState() => _RegisterCardState();
}

class _RegisterCardState extends State<RegisterCard> {
  bool _obscure1 = true;
  bool _obscure2 = true;

  static const Color darkGreen = Color(0xFF2F6B3A);
  static const Color textColor = Color(0xFF365C54);
  static const Color brownColor = Color(0xFFAD8065);

  // Atur ukuran header di sini kalau mau diubah
  static const double _photoHeight = 250;
  static const double _logoSize = 110;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(mq.padding.top),
        _buildForm(),
        SizedBox(height: 24 + mq.padding.bottom),
      ],
    );
  }

  // =====================================
  // HEADER: FOTO + JUDUL + LOGO
  // =====================================
  Widget _buildHeader(double topInset) {
    return SizedBox(
      // sedikit lebih tinggi dari foto supaya logo menjorok keluar
      height: _photoHeight + _logoSize * 0.45,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Foto dengan lengkungan
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: _photoHeight,
            child: ClipPath(
              clipper: HeaderClipper(),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/background_img_auth.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF345C4B), Color(0xFF789D81)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      );
                    },
                  ),
                  Container(color: Colors.black.withValues(alpha: 0.42)),
                ],
              ),
            ),
          ),

          // Judul dan subjudul
          Positioned(
            top: topInset + 24,
            left: 24,
            right: 24,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daftar Akun',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Terima kasih telah memilih Tanamin.',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Logo
          Positioned(
            top: _photoHeight - _logoSize * 0.55,
            left: 0,
            right: 0,
            child: Center(
              child: Image.asset(
                'assets/images/logo_tanamin.png',
                width: _logoSize,
                height: _logoSize,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // FORM REGISTER
  // =====================================
  Widget _buildForm() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Form(
        key: widget.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _label('Username'),
            TextFormField(
              controller: widget.usernameController,
              textInputAction: TextInputAction.next,
              style: const TextStyle(color: textColor),
              decoration: _inputDecoration(
                hint: 'Masukkan Username',
                icon: Icons.person_outline,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Username tidak boleh kosong!';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            _label('Email Address'),
            TextFormField(
              controller: widget.emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              style: const TextStyle(color: textColor),
              decoration: _inputDecoration(
                hint: 'Masukkan Alamat Email',
                icon: Icons.email_outlined,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email tidak boleh kosong!';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            _label('Full Name'),
            TextFormField(
              controller: widget.fullNameController,
              textInputAction: TextInputAction.next,
              style: const TextStyle(color: textColor),
              decoration: _inputDecoration(
                hint: 'Masukkan Nama Lengkap',
                icon: Icons.badge_outlined,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama tidak boleh kosong!';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            _label('Password'),
            TextFormField(
              controller: widget.password1Controller,
              obscureText: _obscure1,
              textInputAction: TextInputAction.next,
              style: const TextStyle(color: textColor),
              decoration: _inputDecoration(
                hint: 'Masukkan Password',
                icon: Icons.lock_outline,
              ).copyWith(
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure1
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: textColor,
                  ),
                  onPressed: () => setState(() => _obscure1 = !_obscure1),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Password tidak boleh kosong!';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            _label('Konfirmasi Password'),
            TextFormField(
              controller: widget.password2Controller,
              obscureText: _obscure2,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => widget.onRegister(),
              style: const TextStyle(color: textColor),
              decoration: _inputDecoration(
                hint: 'Ulangi Password',
                icon: Icons.lock_outline,
              ).copyWith(
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure2
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: textColor,
                  ),
                  onPressed: () => setState(() => _obscure2 = !_obscure2),
                ),
              ),
              validator: (value) {
                if (value != widget.password1Controller.text) {
                  return 'Password tidak cocok!';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Tombol register
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: widget.isLoading ? null : widget.onRegister,
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                child: widget.isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Register',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 8),

            // Link ke login
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Sudah memiliki akun?',
                  style: TextStyle(fontSize: 14, color: textColor),
                ),
                TextButton(
                  onPressed: widget.onBackToLogin,
                  style: TextButton.styleFrom(
                    foregroundColor: textColor,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                  ),
                  child: const Text(
                    'Login',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, color: textColor),
      ),
    );
  }

  // =====================================
  // DECORATION INPUT FIELD
  // =====================================
  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: brownColor, fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.black87),
      filled: true,
      fillColor: TanaminColors.lightbrown.withValues(alpha: 0.85),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(7),
        borderSide: const BorderSide(color: brownColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(7),
        borderSide: const BorderSide(color: brownColor, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(7),
        borderSide: const BorderSide(color: darkGreen, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(7),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(7),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }
}

// =====================================
// CUSTOM CLIPPER UNTUK LENGKUNGAN FOTO
// =====================================
class HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.lineTo(0, size.height * 0.72);

    path.quadraticBezierTo(
      size.width * 0.5,
      size.height * 1.15,
      size.width,
      size.height * 0.72,
    );

    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
