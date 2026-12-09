import 'package:flutter/material.dart';

import '../api/garden_api.dart';
import '../models/garden_plant.dart';
import '../notes/note.dart';
import '../notes/note_form.dart';
import '../notes/notes_api.dart';
import '../theme/tanamin_palette.dart';
import '../utils/garden_format.dart';
import '../widgets/garden_status_pill.dart';
import '../widgets/plant_image.dart';
import 'notes_page.dart';

class GardenPlantPage extends StatefulWidget {
  final GardenPlant plant;
  final GardenApi gardenApi;
  final NotesApi notesApi;
  final bool openComposer;

  const GardenPlantPage({
    super.key,
    required this.plant,
    required this.gardenApi,
    required this.notesApi,
    this.openComposer = false,
  });

  @override
  State<GardenPlantPage> createState() => _GardenPlantPageState();
}

class _GardenPlantPageState extends State<GardenPlantPage> {
  late GardenPlant _plant;

  List<Note> _notes = [];
  bool _loadingNotes = true;
  String? _notesError;
  bool _watering = false;

  @override
  void initState() {
    super.initState();
    _plant = widget.plant;
    _loadNotes();

    if (widget.openComposer) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _compose());
    }
  }

  DateTime _dateOf(Note note) =>
      note.createdAt ??
      DateTime.tryParse(note.plantedDate) ??
      DateTime.fromMillisecondsSinceEpoch(0);

  Future<void> _loadNotes() async {
    setState(() {
      _loadingNotes = true;
      _notesError = null;
    });

    try {
      final notes = await widget.notesApi.list(gardenPlantId: _plant.id);
      notes.sort((a, b) => _dateOf(b).compareTo(_dateOf(a)));
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _loadingNotes = false;
      });
    } on NotesException catch (e) {
      if (!mounted) return;
      setState(() {
        _notesError = e.message;
        _loadingNotes = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _notesError = 'Gagal memuat jurnal. Periksa koneksi.';
        _loadingNotes = false;
      });
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _water() async {
    if (_watering) return;
    setState(() => _watering = true);

    try {
      final updated = await widget.gardenApi.water(_plant.id);
      if (!mounted) return;
      setState(() => _plant = updated);
      _snack('${updated.displayName} sudah disiram.');
    } on GardenException catch (e) {
      if (mounted) _snack(e.message);
    } catch (_) {
      if (mounted) _snack('Gagal menyiram. Coba lagi.');
    } finally {
      if (mounted) setState(() => _watering = false);
    }
  }

  Future<void> _compose() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NoteFormPage(
          api: widget.notesApi,
          gardenPlantId: _plant.id,
          gardenPlantName: _plant.displayName,
        ),
      ),
    );
    if (changed == true && mounted) await _loadNotes();
  }

  Future<void> _edit(Note note) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NoteFormPage(
          api: widget.notesApi,
          note: note,
          gardenPlantId: _plant.id,
          gardenPlantName: _plant.displayName,
        ),
      ),
    );
    if (changed == true && mounted) await _loadNotes();
  }

  Future<void> _openNote(Note note) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NoteDetailPage(api: widget.notesApi, id: note.id),
      ),
    );
    if (mounted) await _loadNotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TanaminColors.cream,
      appBar: AppBar(
        backgroundColor: TanaminColors.cream,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: TanaminColors.ink),
          tooltip: 'Kembali',
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _plant.displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: TanaminColors.ink,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note, color: TanaminColors.ink),
            tooltip: 'Tambah catatan',
            onPressed: _compose,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: TanaminColors.forest,
        onRefresh: _loadNotes,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
          children: [
            _hero(),
            const SizedBox(height: 16),
            _nameBlock(),
            const SizedBox(height: 16),
            _careFacts(),
            if (_plant.needsWater) ...[
              const SizedBox(height: 12),
              _thirstyBanner(),
            ],
            const SizedBox(height: 14),
            _actions(),
            if (_plant.notes.trim().isNotEmpty) ...[
              const SizedBox(height: 20),
              _gardenNote(),
            ],
            const SizedBox(height: 24),
            _journalHeader(),
            const SizedBox(height: 12),
            ..._journalBody(),
          ],
        ),
      ),
    );
  }

  Widget _hero() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 200,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PlantImage(plant: _plant.plant),
            if (_plant.needsWater)
              const Positioned(
                top: 10,
                left: 10,
                child: GardenStatusPill(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _nameBlock() {
    final watering = _plant.plant.watering;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _plant.displayName,
          style: const TextStyle(
            fontSize: 22,
            height: 1.2,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: TanaminColors.ink,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          _plant.plant.displayScientificName,
          style: const TextStyle(
            fontSize: 13,
            fontStyle: FontStyle.italic,
            color: TanaminColors.subInk,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${_plant.journalCount} catatan pertumbuhan',
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: TanaminColors.moss,
          ),
        ),
        if (watering != null && watering.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            'Kebutuhan air: $watering',
            style: const TextStyle(
              fontSize: 12.5,
              color: TanaminColors.subInk,
            ),
          ),
        ],
      ],
    );
  }

  Widget _careFacts() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: TanaminColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE3EDDE)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _fact(
              'Interval',
              wateringInterval(_plant.plant.wateringDays),
            ),
          ),
          _divider(),
          Expanded(child: _fact('Terakhir', shortDate(_plant.lastWatered))),
          _divider(),
          Expanded(
            child: _fact('Berikutnya', shortDate(_plant.nextWatering)),
          ),
        ],
      ),
    );
  }

  Widget _fact(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: TanaminColors.subInk,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.25,
              fontWeight: FontWeight.w600,
              color: TanaminColors.ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 34,
      color: const Color(0xFFE3EDDE),
    );
  }

  Widget _thirstyBanner() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1D6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEBCB95)),
      ),
      child: Row(
        children: [
          const Icon(Icons.water_drop, size: 18, color: Color(0xFF7A4E08)),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Waktunya disiram',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF7A4E08),
              ),
            ),
          ),
          Flexible(
            child: Text(
              wateringHint(_plant),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 11, color: Color(0xFF7A4E08)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actions() {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: _watering ? null : _water,
            style: FilledButton.styleFrom(
              backgroundColor: TanaminColors.forest,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: _watering
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.water_drop_outlined, size: 18),
            label: const Text(
              'Siram sekarang',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _compose,
            style: OutlinedButton.styleFrom(
              foregroundColor: TanaminColors.forest,
              minimumSize: const Size(0, 46),
              side: const BorderSide(color: TanaminColors.forest),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.edit_note, size: 18),
            label: const Text(
              'Catatan',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _gardenNote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: TanaminColors.mist,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Catatan kebun',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: TanaminColors.forest,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _plant.notes.trim(),
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: TanaminColors.ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _journalHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Jurnal tanaman',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
              color: TanaminColors.ink,
            ),
          ),
        ),
        if (!_loadingNotes && _notesError == null)
          Text(
            '${_notes.length} entri',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: TanaminColors.subInk,
            ),
          ),
      ],
    );
  }

  List<Widget> _journalBody() {
    if (_loadingNotes) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 36),
          child: Center(
            child: CircularProgressIndicator(color: TanaminColors.forest),
          ),
        ),
      ];
    }

    if (_notesError != null) {
      return [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: TanaminColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE3EDDE)),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 36,
                color: TanaminColors.moss,
              ),
              const SizedBox(height: 8),
              Text(
                _notesError!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: TanaminColors.subInk,
                ),
              ),
              const SizedBox(height: 4),
              TextButton.icon(
                onPressed: _loadNotes,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      ];
    }

    if (_notes.isEmpty) {
      return [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          decoration: BoxDecoration(
            color: TanaminColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE3EDDE)),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.menu_book_outlined,
                size: 40,
                color: TanaminColors.moss,
              ),
              const SizedBox(height: 10),
              const Text(
                'Belum ada catatan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: TanaminColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Catat pertumbuhan tanaman ini — daun baru, bunga, atau hasil panen.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: TanaminColors.subInk,
                ),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: _compose,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tulis catatan pertama'),
              ),
            ],
          ),
        ),
      ];
    }

    return [
      for (final note in _notes) ...[
        _noteTile(note),
        const SizedBox(height: 10),
      ],
    ];
  }

  Widget _noteTile(Note note) {
    final date = note.createdAt ?? DateTime.tryParse(note.plantedDate);
    final photo = widget.notesApi.imageUrl(note.image);
    final content = note.content.trim();

    return Material(
      color: TanaminColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openNote(note),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE3EDDE)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 40,
                child: Column(
                  children: [
                    Text(
                      dayBadge(date),
                      style: const TextStyle(
                        fontSize: 19,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: TanaminColors.forest,
                      ),
                    ),
                    Text(
                      monthBadge(date),
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: TanaminColors.subInk,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 56,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                color: const Color(0xFFEDF3E9),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: TanaminColors.ink,
                      ),
                    ),
                    if (content.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: TanaminColors.subInk,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _statusTag(note.status),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            categories[note.category] ?? note.category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: TanaminColors.subInk,
                            ),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.all(2),
                          tooltip: 'Edit catatan',
                          onPressed: () => _edit(note),
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: TanaminColors.moss,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (photo != null) ...[
                const SizedBox(width: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 54,
                    height: 54,
                    child: Image.network(
                      photo,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(
                        color: Color(0xFFCEE8C9),
                        child: Icon(
                          Icons.local_florist_outlined,
                          size: 24,
                          color: TanaminColors.moss,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusTag(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: TanaminColors.mist,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        statuses[status] ?? status,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: TanaminColors.forest,
        ),
      ),
    );
  }
}
