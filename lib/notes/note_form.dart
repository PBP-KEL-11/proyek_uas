import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'note.dart';
import 'notes_api.dart';
import 'notes_theme.dart';

class NoteFormPage extends StatefulWidget {
  final NotesApi api;
  final Note? note;

  /// Saat diisi, catatan otomatis menempel ke tanaman kebun ini.
  final int? gardenPlantId;
  final String? gardenPlantName;

  const NoteFormPage({
    super.key,
    required this.api,
    this.note,
    this.gardenPlantId,
    this.gardenPlantName,
  });

  @override
  State<NoteFormPage> createState() => _NoteFormPageState();
}

class _NoteFormPageState extends State<NoteFormPage> {
  final _key = GlobalKey<FormState>();

  late final TextEditingController _plant;
  late final TextEditingController _title;
  late final TextEditingController _location;
  late final TextEditingController _content;

  late String _category;
  late String _status;
  late String _method;
  late DateTime _date;

  XFile? _photo;
  Uint8List? _bytes;

  bool _saving = false;
  String? _photoError;

  bool get _bound => widget.gardenPlantId != null;

  @override
  void initState() {
    super.initState();

    final n = widget.note;

    _plant = TextEditingController(
      text: n?.plantName ?? widget.gardenPlantName ?? '',
    );
    _title = TextEditingController(text: n?.title);
    _location = TextEditingController(text: n?.location);
    _content = TextEditingController(text: n?.content);

    _category = n?.category ?? (_bound ? 'lainnya' : 'sayur');
    _status = n?.status ?? (_bound ? 'growing' : 'planned');
    _method = n?.plantingMethod ?? 'direct_sow';

    _date = DateTime.tryParse(n?.plantedDate ?? '') ?? DateTime.now();
  }

  @override
  void dispose() {
    _plant.dispose();
    _title.dispose();
    _location.dispose();
    _content.dispose();
    super.dispose();
  }

  String get _iso =>
      '${_date.year.toString().padLeft(4, '0')}-'
      '${_date.month.toString().padLeft(2, '0')}-'
      '${_date.day.toString().padLeft(2, '0')}';

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Memilih foto dari perangkat.
  Future<void> _pickPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );

      if (picked == null || !mounted) return;

      final size = await picked.length();
      final name = picked.name.toLowerCase();

      if (!mounted) return;

      final validExtension =
          name.endsWith('.jpg') ||
          name.endsWith('.jpeg') ||
          name.endsWith('.png');

      if (!validExtension || size > 2 * 1024 * 1024) {
        setState(() {
          _photoError = 'Pilih foto JPG/PNG maksimal 2 MB.';
        });
        return;
      }

      final bytes = await picked.readAsBytes();

      if (!mounted) return;

      setState(() {
        _photo = picked;
        _bytes = bytes;
        _photoError = null;
      });
    } catch (_) {
      if (mounted) {
        _message('Gagal membuka galeri.');
      }
    }
  }

  // Memilih tanggal tanam.
  Future<void> _pickDate() async {
    final min = DateTime(1900);
    final max = DateTime(2100, 12, 31);

    final selected = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(min) || _date.isAfter(max)
          ? DateTime.now()
          : _date,
      firstDate: min,
      lastDate: max,
    );

    if (selected != null && mounted) {
      setState(() => _date = selected);
    }
  }

  // Bottom sheet untuk status dan metode tanam.
  Future<void> _pickOption(
    String title,
    Map<String, String> options,
    String current,
    ValueChanged<String> apply,
  ) async {
    final value = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: noteSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => Theme(
        data: notesTheme(sheetContext),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),

                  for (final entry in options.entries)
                    ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      selected: entry.key == current,
                      selectedColor: primaryGreen,
                      selectedTileColor: const Color(0xFFDCEED4),
                      leading: Icon(
                        _optionIcon(entry.key),
                        color: primaryGreen,
                      ),
                      title: Text(
                        entry.value,
                        style: const TextStyle(fontSize: 14),
                      ),
                      trailing: entry.key == current
                          ? const Icon(Icons.check, color: primaryGreen)
                          : null,
                      onTap: () {
                        Navigator.pop(sheetContext, entry.key);
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (value != null && mounted) {
      setState(() => apply(value));
    }
  }

  IconData _optionIcon(String value) => switch (value) {
    'planned' => Icons.calendar_today_outlined,
    'seeded' => Icons.grass,
    'growing' => Icons.eco_outlined,
    'harvesting' => Icons.shopping_basket_outlined,
    'done' => Icons.check_circle_outline,
    'indoor_start' => Icons.home_outlined,
    'direct_sow' => Icons.grass,
    'transplant' => Icons.yard_outlined,
    _ => Icons.eco_outlined,
  };

  // Menyimpan catatan ke Django melalui NotesApi.
  Future<void> _save() async {
    if (_saving) return;

    final valid = _key.currentState!.validate();

    // Catatan yang menempel ke tanaman boleh tanpa foto.
    final needsPhoto =
        !_bound && _photo == null && widget.note?.image?.isNotEmpty != true;

    if (needsPhoto) {
      setState(() {
        _photoError = 'Foto tanaman wajib diisi.';
      });
    }

    if (!valid || needsPhoto) {
      _message('Lengkapi semua isian catatan.');
      return;
    }

    setState(() => _saving = true);

    try {
      await widget.api.save(
        Note(
          id: widget.note?.id ?? 0,
          plantName: _plant.text.trim(),
          title: _title.text.trim(),
          category: _category,
          status: _status,
          plantingMethod: _method,
          plantedDate: _iso,
          location: _location.text.trim(),
          content: _content.text.trim(),
          gardenPlantId: widget.gardenPlantId ?? widget.note?.gardenPlantId,
        ),
        editing: widget.note != null,
        photo: _photo,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        _message(
          e is NotesException
              ? e.message
              : 'Gagal menyimpan. Periksa koneksi dan coba lagi.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  // Widget input teks.
  Widget _field(
    String label,
    String hint,
    TextEditingController controller, {
    int? maxLength,
    int lines = 1,
    bool required = true,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_saving,
      maxLength: maxLength,
      maxLines: lines,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        counterText: '',
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
      validator: (value) {
        if (!required) return null;
        if (value == null || value.trim().isEmpty) {
          return '$label wajib diisi.';
        }
        return null;
      },
    );
  }

  // Widget pilihan status dan metode tanam.
  Widget _option(String label, String value, VoidCallback tap) {
    return InkWell(
      onTap: _saving ? null : tap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Row(
          children: [
            Expanded(child: Text(value)),
            const Icon(Icons.keyboard_arrow_down),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: notesTheme(context),
      child: Builder(
        builder: (context) => Scaffold(
           backgroundColor: const Color(0xFFE9FFED),
            resizeToAvoidBottomInset: true,
          appBar: AppBar(
            title: Text(
              widget.note == null ? 'Tambah Catatan' : 'Edit Catatan',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
          ),
          body: SafeArea(
            child: Form(
              key: _key,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Catat progres dan kejadian penting tiap tanamanmu.',
                      style: TextStyle(fontSize: 13, color: sage),
                    ),
                    const SizedBox(height: 16),

                    // DETAIL CATATAN
                    NoteSection(
                      title: 'Detail Catatan',
                      child: Column(
                        children: [
                          if (!_bound) ...[
                            _field(
                              'Nama tanaman',
                              'Contoh: Cabai Rawit',
                              _plant,
                              maxLength: 100,
                            ),
                            const SizedBox(height: 12),
                          ],
                          _field(
                            'Judul catatan',
                            'Contoh: Daun pertama keluar',
                            _title,
                            maxLength: 150,
                          ),
                        ],
                      ),
                    ),

                    // KATEGORI
                    NoteSection(
                      title: 'Kategori',
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final entry in categories.entries)
                            NoteCategoryChip(
                              label: entry.value,
                              selected: _category == entry.key,
                              onTap: _saving
                                  ? null
                                  : () {
                                      setState(() {
                                        _category = entry.key;
                                      });
                                    },
                            ),
                        ],
                      ),
                    ),

                    // STATUS DAN PENANAMAN
                    NoteSection(
                      title: 'Status & Penanaman',
                      child: Column(
                        children: [
                          _option(
                            'Status',
                            statuses[_status] ?? _status,
                            () => _pickOption(
                              'Pilih Status',
                              statuses,
                              _status,
                              (v) => _status = v,
                            ),
                          ),
                          const SizedBox(height: 12),

                          _option(
                            'Metode tanam',
                            methods[_method] ?? _method,
                            () => _pickOption(
                              'Pilih Metode Tanam',
                              methods,
                              _method,
                              (v) => _method = v,
                            ),
                          ),
                          const SizedBox(height: 12),

                          InkWell(
                            onTap: _saving ? null : _pickDate,
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Tanggal tanam',
                              ),
                              child: Row(
                                children: [
                                  Expanded(child: Text(formatNoteDate(_iso))),
                                  const Icon(Icons.calendar_today_outlined),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // LOKASI DAN ISI CATATAN
                    NoteSection(
                      title: 'Lokasi & Catatan',
                      child: Column(
                        children: [
                          _field(
                            'Lokasi tanaman',
                            _bound
                                ? 'Opsional untuk catatan tanaman'
                                : 'Contoh: Balkon, Jendela Dapur',
                            _location,
                            maxLength: 100,
                            required: !_bound,
                          ),
                          const SizedBox(height: 12),
                          _field(
                            'Isi catatan',
                            'Tulis progres atau kejadian penting...',
                            _content,
                            lines: 5,
                          ),
                        ],
                      ),
                    ),

                    // FOTO TANAMAN
                    NoteSection(
                      title: _bound ? 'Foto (opsional)' : 'Foto Tanaman',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_bytes != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.memory(
                                _bytes!,
                                height: 150,
                                fit: BoxFit.cover,
                              ),
                            )
                          else if (widget.note?.image?.isNotEmpty == true)
                            NotePhoto(
                              url: widget.api.imageUrl(widget.note!.image),
                              height: 150,
                            ),

                          const SizedBox(height: 8),

                          OutlinedButton.icon(
                            onPressed: _saving ? null : _pickPhoto,
                            icon: const Icon(
                              Icons.add_photo_alternate_outlined,
                            ),
                            label: Text(
                              _photo != null ||
                                      widget.note?.image?.isNotEmpty == true
                                  ? 'Ganti foto'
                                  : 'Pilih foto dari perangkat',
                            ),
                          ),

                          Text(
                            _bound
                                ? 'Opsional — JPG atau PNG, maksimal 2 MB'
                                : 'JPG atau PNG, maksimal 2 MB',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12),
                          ),

                          if (_photoError != null)
                            Text(
                              _photoError!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                        ],
                      ),
                    ),

                    // TOMBOL BATAL DAN SIMPAN
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _saving
                                ? null
                                : () => Navigator.pop(context),
                            child: const Text('Batal'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: FilledButton(
                            onPressed: _saving ? null : _save,
                            child: _saving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Simpan Catatan'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
