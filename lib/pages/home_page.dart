import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:proyek_uas/authentication/services/auth_state.dart';
import 'package:proyek_uas/profile/screens/profile_screen.dart';
import 'package:proyek_uas/profile/models/user.dart';
import 'package:proyek_uas/theme/tanamin_palette.dart';
import 'package:proyek_uas/profile/widgets/user_avatar.dart';
import 'package:proyek_uas/authentication/services/api_client.dart';

import 'package:proyek_uas/notes/note.dart';
import 'package:proyek_uas/notes/notes_api.dart';
import 'package:proyek_uas/pages/notes_page.dart';
import 'package:proyek_uas/notes/notes_theme.dart';

class _ScheduleItem {
  _ScheduleItem(this.name, this.tasks, {this.checked = false});
  final String name;
  final int tasks;
  bool checked;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color _card = Color(0xFFF1E8D4);

  final List<_ScheduleItem> _schedule = [
    _ScheduleItem('Bunga Mawar', 4, checked: true),
    _ScheduleItem('Kaktus', 4, checked: true),
    _ScheduleItem('Lidah Buaya', 4),
  ];

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ProfilePage()),
    );
  }

  late final NotesApi _notesApi;
  List<Note> _plants = [];
  bool _loadingPlants = true;
  String? _plantsError;

  @override
  void initState() {
    super.initState();
    _notesApi = NotesApi(context.read<ApiClient>().cookieRequest);
    _loadPlants();
  }

  Future<void> _loadPlants() async {
    setState(() {
      _loadingPlants = true;
      _plantsError = null;
    });
    try {
      final notes = await _notesApi.list();
      if (!mounted) return;
      setState(() {
        _plants = notes;
        _loadingPlants = false;
      });
    } on NotesException catch (e) {
      if (!mounted) return;
      setState(() {
        _plantsError = e.message;
        _loadingPlants = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _plantsError = 'Tidak dapat memuat data tanaman.';
        _loadingPlants = false;
      });
    }
  }

  Future<void> _openJournal() async {
  await Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => const NotesPage()),
  );
  if (mounted) _loadPlants();
}

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthState>().user;
    final topInset = MediaQuery.of(context).padding.top;

    final total = _schedule.length;
    final done = _schedule.where((e) => e.checked).length;
    final ratio = total == 0 ? 0.0 : done / total;
    final percent = (ratio * 100).round();

    final headerHeight = topInset + 180;

    return Scaffold(
      backgroundColor: TanaminColors.mint,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER + KARTU PROGRESS
              SizedBox(
                height: headerHeight + 64,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: headerHeight,
                      child: _buildHeader(user, topInset),
                    ),
                    Positioned(
                      top: headerHeight - 36,
                      left: 22,
                      right: 22,
                      child: _buildProgressCard(done, total, ratio, percent),
                    ),
                  ],
                ),
              ),

              // JADWAL HARI INI
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Jadwal Hari Ini', 'Lihat Semua'),
                    const SizedBox(height: 14),
                    for (final item in _schedule) _scheduleCard(item),
                    const SizedBox(height: 18),

                    // TANAMAN SAYA
                    _sectionTitle('Tanaman Saya', 'Lihat Semua', onTap: _openJournal),
                    const SizedBox(height: 14),
                    if (_loadingPlants)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_plantsError != null)
                      Text(
                        _plantsError!,
                        style: GoogleFonts.poppins(fontSize: 12, color: TanaminColors.danger),
                      )
                    else if (_plants.isEmpty)
                      Text(
                        'Belum ada catatan tanaman. Yuk tambah yang pertama!',
                        style: GoogleFonts.poppins(fontSize: 12, color: TanaminColors.subInk),
                      )
                    else
                      SizedBox(
                        height: 150,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _plants.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 10),
                          itemBuilder: (context, i) => SizedBox(
                            width: 140,
                            child: _plantCard(_plants[i]),
                          ),
                        ),
                      ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================
  // HEADER
  // =====================================
  Widget _buildHeader(User? user, double topInset) {
    return Container(
      padding: EdgeInsets.fromLTRB(22, topInset + 20, 22, 0),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(56)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2E5A44),
            Color(0xFF6FAE88),
            Color(0xFF3F7A5A),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFEBD9B4),
                ),
                child: Image.asset(
                  'assets/images/logo_tanamin.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.eco, color: TanaminColors.forest),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Hi, ${user?.greetingName ?? 'User'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _openProfile,
                child: UserAvatar(user: user, size: 44),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 58),
            child: Text(
              'Selamat datang kembali di Tanamin.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // KARTU PROGRESS
  // =====================================
  Widget _buildProgressCard(int done, int total, double ratio, int percent) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progress Hari Ini',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: TanaminColors.subInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$done dari $total tanaman selesai',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF8A5A3C),
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 10,
                    backgroundColor: const Color(0xFFF1E8D4),
                    valueColor: const AlwaysStoppedAnimation(
                      TanaminColors.bark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Text(
            '$percent%',
            style: GoogleFonts.poppins(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              color: TanaminColors.moss,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // KOMPONEN KECIL
  // =====================================
  Widget _sectionTitle(String title, String action, {VoidCallback? onTap}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: TanaminColors.deepForest,
          ),
        ),
        GestureDetector(
          onTap: onTap,
          child: Text(
            action,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: TanaminColors.deepForest,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  Widget _scheduleCard(_ScheduleItem item) {
    final doneCount = item.checked ? item.tasks : 0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => item.checked = !item.checked),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: TanaminColors.bark, width: 1),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              height: 26,
              child: Checkbox(
                value: item.checked,
                onChanged: (v) => setState(() => item.checked = v ?? false),
                activeColor: TanaminColors.deepForest,
                side: const BorderSide(
                  color: TanaminColors.deepForest,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: TanaminColors.deepForest,
                    ),
                  ),
                  Text(
                    '$doneCount/${item.tasks} selesai',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: TanaminColors.subInk,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _plantCard(Note note) {
    final imageUrl = _notesApi.imageUrl(note.image);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1.35,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: imageUrl != null
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _plantPlaceholder(),
                  )
                : _plantPlaceholder(),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          note.plantName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: TanaminColors.deepForest,
          ),
        ),
        Text(
          'Tanam: ${formatNoteDate(note.plantedDate)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(fontSize: 10.5, color: TanaminColors.subInk),
        ),
      ],
    );
  }

  Widget _plantPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6FA283), Color(0xFF5F8F5E)],
        ),
      ),
    );
  }
}
