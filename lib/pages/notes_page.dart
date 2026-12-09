import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../authentication/services/api_client.dart';
import '../authentication/services/auth_state.dart';
import '../notes/note.dart';
import '../notes/note_form.dart';
import '../notes/notes_api.dart';
import '../notes/notes_theme.dart';

class NotesPage extends StatelessWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState?>();
    final client = context.read<ApiClient?>();

    return Theme(
      data: notesTheme(context),
      child: auth?.isLoggedIn != true || client == null
          ? Scaffold(
              appBar: AppBar(title: const Text('Jurnal Tanamanku')),
              body: const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Silakan login untuk membuka jurnal tanamanmu.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            )
          : _Journal(
              key: ValueKey(auth!.user?['id'] ?? auth.user?['username']),
              api: NotesApi(client.cookieRequest),
            ),
    );
  }
}

class _Journal extends StatefulWidget {
  final NotesApi api;

  const _Journal({super.key, required this.api});

  @override
  State<_Journal> createState() => _JournalState();
}

class _JournalState extends State<_Journal> {
  late Future<List<Note>> _future;

  String _query = '';
  String _category = '';

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _future = widget.api.list();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Memuat ulang data dari Django.
  Future<void> _reload() async {
    final future = widget.api.list();

    setState(() => _future = future);

    try {
      await future;
    } catch (_) {
      // Error ditampilkan melalui FutureBuilder.
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Navigasi menuju form tambah atau edit catatan.
  Future<void> _form([Note? note]) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NoteFormPage(api: widget.api, note: note),
      ),
    );

    if (changed == true && mounted) {
      // Kembali ke kategori Semua setelah menyimpan.
      setState(() {
        _category = '';
        _query = '';
      });

      _searchController.clear();

      _message(
        note == null
            ? 'Catatan berhasil ditambahkan.'
            : 'Catatan berhasil diperbarui.',
      );

      // Ambil seluruh data terbaru dari Django.
      await _reload();
    }
  }

  // Membuka detail catatan.
  Future<void> _detail(Note note) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NoteDetailPage(api: widget.api, id: note.id),
      ),
    );

    if (mounted) {
      await _reload();
    }
  }

  // Menghapus catatan.
  Future<void> _delete(Note note) async {
    if (await confirmDelete(context, note.title) != true || !mounted) {
      return;
    }

    try {
      await widget.api.delete(note.id);

      if (mounted) {
        _message('Catatan dihapus.');
        await _reload();
      }
    } catch (e) {
      if (mounted) {
        _message(e is NotesException ? e.message : 'Gagal menghapus catatan.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tanamin',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
      ),

      // TOMBOL TAMBAH CATATAN
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        onPressed: () => _form(),
        tooltip: 'Tambah catatan',
        child: const Icon(Icons.add),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // JUDUL HALAMAN
              const Text(
                'Jurnal Tanamanku',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Catat progres dan kejadian penting tiap tanamanmu.',
                style: TextStyle(fontSize: 13, color: sage),
              ),
              const SizedBox(height: 18),

              // SEARCH BAR
              TextField(
                controller: _searchController,
                style: const TextStyle(fontSize: 14),
                onChanged: (v) {
                  setState(() {
                    _query = v.trim().toLowerCase();
                  });
                },
                decoration: const InputDecoration(
                  hintText: 'Cari judul, tanaman, atau lokasi',
                  prefixIcon: Icon(Icons.search),
                ),
              ),

              const SizedBox(height: 12),

              // FILTER KATEGORI
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final entry in <String, String>{
                    '': 'Semua',
                    ...categories,
                  }.entries)
                    NoteCategoryChip(
                      label: entry.value,
                      selected: _category == entry.key,
                      onTap: () {
                        setState(() {
                          _category = entry.key;
                        });
                      },
                    ),
                ],
              ),

              const SizedBox(height: 12),

              // DAFTAR CATATAN DARI API DJANGO
              Expanded(
                child: FutureBuilder<List<Note>>(
                  future: _future,
                  builder: (context, snapshot) {
                    // Loading.
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    // Error.
                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.cloud_off_outlined,
                              size: 48,
                              color: sage,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              snapshot.error is NotesException
                                  ? '${snapshot.error}'
                                  : 'Gagal memuat jurnal. Periksa koneksi.',
                              textAlign: TextAlign.center,
                            ),
                            TextButton.icon(
                              onPressed: _reload,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      );
                    }

                    final all = snapshot.data ?? const <Note>[];

                    // Memfilter kategori dan kata kunci.
                    final rows = all.where((n) {
                      final matchCategory =
                          _category.isEmpty || n.category == _category;

                      final matchSearch = [
                        n.title,
                        n.plantName,
                        n.location,
                      ].any((v) => v.toLowerCase().contains(_query));

                      return matchCategory && matchSearch;
                    }).toList();

                    return RefreshIndicator(
                      onRefresh: _reload,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 96),
                        itemCount: rows.isEmpty ? 1 : rows.length,
                        itemBuilder: (context, index) {
                          // Empty state.
                          if (rows.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 72),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.eco_outlined,
                                    color: sage,
                                    size: 60,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    all.isEmpty
                                        ? 'Belum ada catatan'
                                        : 'Catatan tidak ditemukan',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    all.isEmpty
                                        ? 'Mulai dokumentasikan pertumbuhan tanamanmu.'
                                        : 'Coba kata kunci atau kategori lain.',
                                    textAlign: TextAlign.center,
                                  ),
                                  if (all.isEmpty)
                                    TextButton(
                                      onPressed: () => _form(),
                                      child: const Text('Tambah Catatan'),
                                    ),
                                ],
                              ),
                            );
                          }

                          final n = rows[index];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _NoteCard(
                              note: n,
                              url: widget.api.imageUrl(n.image),
                              onOpen: () => _detail(n),
                              onEdit: () => _form(n),
                              onDelete: () => _delete(n),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// CARD CATATAN TANAMAN
class _NoteCard extends StatelessWidget {
  final Note note;
  final String? url;

  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _NoteCard({
    required this.note,
    required this.url,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: noteSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFD7E5D3)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Foto tanaman.
              SizedBox(width: 100, child: NotePhoto(url: url, height: 126)),
              const SizedBox(width: 12),

              // Informasi catatan.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Lokasi dan status.
                    Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: [
                        _pill(
                          note.location.isEmpty ? 'Tanaman' : note.location,
                          const Color(0xFFE4F1DF),
                          darkGreen,
                        ),
                        _pill(
                          statuses[note.status] ?? note.status,
                          note.status == 'planned' ||
                                  note.status == 'harvesting'
                              ? cream
                              : primaryGreen,
                          note.status == 'planned' ||
                                  note.status == 'harvesting'
                              ? darkGreen
                              : Colors.white,
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // Judul catatan.
                    Text(
                      note.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Nama dan kategori tanaman.
                    Text(
                      '${note.plantName} · '
                      '${categories[note.category] ?? note.category}',
                      style: const TextStyle(fontSize: 12, color: sage),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 5),

                    // Isi catatan.
                    Text(
                      note.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),

                    const SizedBox(height: 6),

                    // Tanggal dan metode tanam.
                    Text(
                      'Tanam: ${formatNoteDate(note.plantedDate)}\n'
                      '${methods[note.plantingMethod] ?? note.plantingMethod}',
                      style: const TextStyle(fontSize: 11, color: sage),
                    ),
                  ],
                ),
              ),

              // MENU EDIT DAN HAPUS
              PopupMenuButton<String>(
                tooltip: 'Opsi catatan',
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Edit'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete_outline, color: Colors.red),
                      title: Text('Hapus'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(String label, Color background, Color foreground) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 145),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: foreground,
        ),
      ),
    );
  }
}

// DIALOG KONFIRMASI HAPUS
Future<bool?> confirmDelete(BuildContext context, String title) {
  return showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Hapus catatan?'),
      content: Text('Catatan "$title" akan dihapus permanen.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: const Text('Hapus', style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
}

// HALAMAN DETAIL CATATAN
class NoteDetailPage extends StatefulWidget {
  final NotesApi api;
  final int id;

  const NoteDetailPage({super.key, required this.api, required this.id});

  @override
  State<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends State<NoteDetailPage> {
  late Future<Note> _future;

  bool _changed = false;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _future = widget.api.detail(widget.id);
  }

  void _reload() {
    setState(() {
      _future = widget.api.detail(widget.id);
    });
  }

  Future<void> _edit(Note n) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => NoteFormPage(api: widget.api, note: n),
      ),
    );

    if (changed == true && mounted) {
      _changed = true;
      _reload();
    }
  }

  Future<void> _delete(Note n) async {
    if (_deleting ||
        await confirmDelete(context, n.title) != true ||
        !mounted) {
      return;
    }

    setState(() => _deleting = true);

    try {
      await widget.api.delete(n.id);

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _deleting = false);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is NotesException ? e.message : 'Gagal menghapus catatan.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: notesTheme(context),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context, _changed);
            },
          ),
          title: const Text('Detail Catatan'),
        ),
        body: FutureBuilder<Note>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError || !snapshot.hasData) {
              return Center(
                child: TextButton(
                  onPressed: _reload,
                  child: const Text('Gagal memuat. Coba lagi.'),
                ),
              );
            }

            final n = snapshot.data!;

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                NotePhoto(url: widget.api.imageUrl(n.image), height: 240),

                const SizedBox(height: 16),

                Text(
                  n.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                Text(n.plantName, style: const TextStyle(color: sage)),

                const SizedBox(height: 16),

                NoteSection(
                  title: 'Informasi Tanaman',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kategori: ${categories[n.category] ?? n.category}'),
                      Text('Status: ${statuses[n.status] ?? n.status}'),
                      Text(
                        'Metode: ${methods[n.plantingMethod] ?? n.plantingMethod}',
                      ),
                      Text('Tanggal tanam: ${formatNoteDate(n.plantedDate)}'),
                      Text('Lokasi: ${n.location}'),
                    ],
                  ),
                ),

                NoteSection(title: 'Isi Catatan', child: Text(n.content)),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _deleting ? null : () => _delete(n),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        label: const Text('Hapus'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _deleting ? null : () => _edit(n),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit'),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
