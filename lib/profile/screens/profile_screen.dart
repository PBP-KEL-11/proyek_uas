import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:proyek_uas/authentication/services/api_client.dart';
import 'package:proyek_uas/authentication/services/auth_state.dart';
import 'package:proyek_uas/profile/models/user.dart';
import 'package:proyek_uas/theme/tanamin_palette.dart';
import 'package:proyek_uas/profile/widgets/user_avatar.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  bool _editing = false;
  bool _saving = false;

  // Data profil yang diambil sendiri dari /api/auth/me/ (bukan cuma dari AuthState).
  User? _profileUser;
  bool _loading = true;
  String? _error;

  // Foto yang baru dipilih user (belum ter-upload), untuk preview + dikirim saat Simpan.
  XFile? _pickedPhoto;
  Uint8List? _pickedPhotoBytes;
  bool _removePhoto = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  // =====================================
  // MUAT PROFIL (GET /api/auth/me/)
  // =====================================
  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await context.read<ApiClient>().me();
      final user = User.fromJson(data);
      if (!mounted) return;
      setState(() {
        _profileUser = user;
        _loading = false;
      });
      _fillControllers(user);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Tidak bisa memuat profil. Periksa koneksi lalu coba lagi.';
        _loading = false;
      });
    }
  }

  void _fillControllers(User? user) {
    _usernameController.text = user?.username ?? '';
    _emailController.text = user?.email ?? '';
    _firstNameController.text = user?.firstName ?? '';
    _lastNameController.text = user?.lastName ?? '';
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

  void _startEdit() => setState(() => _editing = true);

  void _cancelEdit() {
    _fillControllers(_profileUser);
    FocusScope.of(context).unfocus();
    setState(() {
      _editing = false;
      _pickedPhoto = null;
      _pickedPhotoBytes = null;
      _removePhoto = false;
    });
  }

  // =====================================
  // PILIH FOTO PROFIL
  // =====================================
  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();

    // Validasi format: JPG/PNG
    final ext = file.name.toLowerCase();
    final isValidFormat = ext.endsWith('.jpg') || ext.endsWith('.jpeg') || ext.endsWith('.png');
    if (!isValidFormat) {
      if (mounted) _showMessage('Foto harus berformat JPG atau PNG.', isError: true);
      return;
    }

    // Validasi ukuran: maks 2MB
    const maxSizeBytes = 2 * 1024 * 1024;
    if (bytes.length > maxSizeBytes) {
      if (mounted) _showMessage('Ukuran foto maksimal 2MB.', isError: true);
      return;
    }
    if (!mounted) return;
    setState(() {
      _pickedPhoto = file;
      _pickedPhotoBytes = bytes;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthState>();
    setState(() => _saving = true);

    try {
      await auth.updateProfile(
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        photo: _pickedPhoto,
        removePhoto: _removePhoto,
      );
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      setState(() {
        _profileUser = auth.user; // sinkronkan dengan data terbaru dari AuthState
        _editing = false;
        _pickedPhoto = null;
        _pickedPhotoBytes = null;
        _removePhoto = false;
      });
      _showMessage('Profil berhasil diperbarui.');
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      _showMessage(
        'Gagal memperbarui profil. Periksa koneksi.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _logout() async {
    if (_saving) return;
    final navigator = Navigator.of(context);
    final auth = context.read<AuthState>();
    setState(() => _saving = true);

    try {
      await auth.logout();
      if (!mounted) return;
      navigator.popUntil((route) => route.isFirst);
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      _showMessage(
        'Logout gagal. Periksa koneksi internet, lalu coba lagi.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // =====================================
  // HAPUS AKUN
  // =====================================
  Future<void> _confirmDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Hapus Akun?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Akun dan semua data kamu akan dihapus permanen. Tindakan ini tidak bisa dibatalkan.',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal', style: GoogleFonts.poppins()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Hapus',
              style: GoogleFonts.poppins(color: TanaminColors.danger),
            ),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      await context.read<AuthState>().deleteAccount();
      if (!mounted) return;
      navigator.popUntil((route) => route.isFirst);
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      _showMessage(
        'Gagal menghapus akun. Periksa koneksi.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: TanaminColors.mint,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: _errorState(_error!))
              : Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(_profileUser, topInset),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                          child: _buildForm(),
                        ),
                        SizedBox(height: 28 + MediaQuery.of(context).padding.bottom),
                      ],
                    ),
                  ),
                ),
    );
  }

  // =====================================
  // STATE GAGAL MEMUAT (offline / error server)
  // =====================================
  Widget _errorState(String message) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: TanaminColors.surface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.cloud_off_outlined,
              size: 32,
              color: TanaminColors.forest,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Gagal memuat profil',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: TanaminColors.deepForest,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: TanaminColors.ink,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _load,
            style: FilledButton.styleFrom(
              backgroundColor: TanaminColors.forest,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  // =====================================
  // HEADER (avatar bisa diklik saat editing)
  // =====================================
  Widget _buildHeader(User? user, double topInset) {
    final email = user?.email ?? '';

    return Container(
      padding: EdgeInsets.fromLTRB(16, topInset + 8, 16, 30),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(56)),
        gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [TanaminColors.deepForest, TanaminColors.moss, TanaminColors.forest],
        stops: [0.0, 0.5, 1.0],
      ),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
          GestureDetector(
            onTap: _editing ? _showPhotoOptions : null,
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                _pickedPhotoBytes != null
                    ? CircleAvatar(
                        radius: 52,
                        backgroundColor: const Color(0xFF3F7A5A),
                        backgroundImage: MemoryImage(_pickedPhotoBytes!),
                      )
                    : UserAvatar(
                        user: _removePhoto ? null : user,
                        size: 104,
                        borderColor: const Color(0xFF3F7A5A),
                      ),
                if (_editing)
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Color(0xFFA27F69),
                      shape: BoxShape.circle,
                      border: Border.fromBorderSide(
                        BorderSide(color: Colors.white, width: 1.5),
                      ),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            user?.displayName ?? 'User',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          Text(
            email,
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Future<void> _showPhotoOptions() async {
    if (!_editing) return;
    final hasPhoto = _pickedPhotoBytes != null || _profileUser?.photo != null;

    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih Foto Baru'),
              onTap: () => Navigator.pop(context, 'pick'),
            ),
            if (hasPhoto)
              ListTile(
                leading: Icon(Icons.delete_outline, color: TanaminColors.danger),
                title: Text('Hapus Foto', style: TextStyle(color: TanaminColors.danger)),
                onTap: () => Navigator.pop(context, 'remove'),
              ),
          ],
        ),
      ),
    );

    if (action == 'pick') {
      await _pickPhoto();
    } else if (action == 'remove') {
      setState(() {
        _pickedPhoto = null;
        _pickedPhotoBytes = null;
        _removePhoto = true;
      });
    }
  }

  // =====================================
  // FORM
  // =====================================
  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Judul + tombol Edit sejajar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Profile Account',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: TanaminColors.deepForest,
                ),
              ),
              if (!_editing)
                TextButton.icon(
                  onPressed: _startEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(
                    'Edit',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: TanaminColors.forest,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          _field(
            label: 'Username',
            controller: _usernameController,
            icon: Icons.person_outline,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Username tidak boleh kosong!'
                : null,
          ),
          _field(
            label: 'Email Address',
            controller: _emailController,
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Email tidak boleh kosong!'
                : null,
          ),
          _field(
            label: 'First Name',
            controller: _firstNameController,
            icon: Icons.badge_outlined,
          ),
          _field(
            label: 'Last Name',
            controller: _lastNameController,
            icon: Icons.badge_outlined,
          ),

          if (_editing) ...[
            const SizedBox(height: 6),
            _buildSaveCancelActions(),
          ],

          _buildManageAccountSection(),
        ],
      ),
    );
  }

  Widget _buildSaveCancelActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        OutlinedButton(
          onPressed: _saving ? null : _cancelEdit,
          style: OutlinedButton.styleFrom(
            foregroundColor: TanaminColors.ink,
            side: const BorderSide(color: TanaminColors.bark),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: Text('Batal', style: GoogleFonts.poppins()),
        ),
        const SizedBox(width: 10),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: TanaminColors.forest,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text('Simpan', style: GoogleFonts.poppins()),
        ),
      ],
    );
  }

  // =====================================
  // MANAGE ACCOUNT (logout + hapus akun)
  // =====================================
  Widget _buildManageAccountSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(color: TanaminColors.bark.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          Text(
            'Manage Account',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: TanaminColors.deepForest,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _saving ? null : _logout,
              icon: const Icon(Icons.logout, size: 18),
              label: Text(
                'Keluar',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: TanaminColors.ink,
                side: const BorderSide(color: TanaminColors.bark),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _saving ? null : _confirmDeleteAccount,
              icon: Icon(Icons.delete_outline, size: 18, color: TanaminColors.danger),
              label: Text(
                'Hapus Akun',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: TanaminColors.danger,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: TanaminColors.danger),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              label,
              style: GoogleFonts.poppins(fontSize: 13.5, color: TanaminColors.ink),
            ),
          ),
          TextFormField(
            controller: controller,
            readOnly: !_editing,
            keyboardType: keyboardType,
            validator: validator,
            style: GoogleFonts.poppins(fontSize: 14, color: TanaminColors.ink),
            decoration: _inputDecoration(icon),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(IconData icon) {
    const radius = 6.0;
    const border = BorderSide(color: TanaminColors.bark, width: 1);

    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.black87),
      filled: true,
      fillColor: TanaminColors.lightbrown.withValues(alpha: _editing ? 0.95 : 0.7),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: border),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: border),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: TanaminColors.forest, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }
}
