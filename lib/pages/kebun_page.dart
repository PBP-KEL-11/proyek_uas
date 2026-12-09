import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/garden_api.dart';
import '../authentication/services/api_client.dart' as auth;
import '../authentication/services/auth_state.dart';
import '../models/garden_plant.dart';
import '../notes/notes_api.dart';
import '../theme/tanamin_palette.dart';
import '../widgets/choice_pill.dart';
import '../widgets/garden_plant_card.dart';
import '../widgets/plant_image.dart';
import 'garden_plant_page.dart';
import 'package:proyek_uas/profile/screens/profile_screen.dart';
import 'package:proyek_uas/profile/widgets/user_avatar.dart';

enum _GardenFilter { all, thirsty }

class KebunPage extends StatefulWidget {
  final VoidCallback? onExplorePlants;

  /// Sinyal dari luar (mis. setelah menambah tanaman) agar daftar dimuat ulang.
  final ValueListenable<int>? refreshSignal;

  const KebunPage({super.key, this.onExplorePlants, this.refreshSignal});

  @override
  State<KebunPage> createState() => _KebunPageState();
}

class _KebunPageState extends State<KebunPage> {
  GardenApi? _gardenApi;
  NotesApi? _notesApi;

  List<GardenPlant> _plants = [];
  bool _loading = true;
  String? _error;
  String user = '';
  String _query = '';
  _GardenFilter _filter = _GardenFilter.all;
  bool _sortByName = false;

  @override
  void initState() {
    super.initState();
    final client = context.read<auth.ApiClient?>();
    if (client != null) {
      _gardenApi = GardenApi(client.cookieRequest);
      _notesApi = NotesApi(client.cookieRequest);
    }
    widget.refreshSignal?.addListener(_onRefreshSignal);
    _load();
  }

  @override
  void dispose() {
    widget.refreshSignal?.removeListener(_onRefreshSignal);
    super.dispose();
  }

  void _onRefreshSignal() {
    if (mounted) _load();
  }

  Future<void> _load() async {
    final api = _gardenApi;
    if (api == null) {
      setState(() => _loading = false);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final plants = await api.list();
      if (!mounted) return;
      setState(() {
        _plants = plants;
        _loading = false;
      });
    } on GardenException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Tidak bisa memuat kebun. Periksa koneksi lalu coba lagi.';
        _loading = false;
      });
    }
  }

  List<GardenPlant> get _thirsty =>
      _plants.where((plant) => plant.needsWater).toList();

  List<GardenPlant> get _visible {
    final query = _query.trim().toLowerCase();
    final rows = _plants.where((plant) {
      final matchFilter = switch (_filter) {
        _GardenFilter.all => true,
        _GardenFilter.thirsty => plant.needsWater,
      };
      final matchQuery = query.isEmpty ||
          plant.displayName.toLowerCase().contains(query) ||
          plant.plant.commonName.toLowerCase().contains(query) ||
          plant.plant.scientificName.toLowerCase().contains(query);
      return matchFilter && matchQuery;
    }).toList();

    if (_sortByName) {
      rows.sort(
        (a, b) => a.displayName.toLowerCase().compareTo(
              b.displayName.toLowerCase(),
            ),
      );
    } else {
      rows.sort(
        (a, b) => (b.addedAt ?? DateTime(0)).compareTo(
              a.addedAt ?? DateTime(0),
            ),
      );
    }
    return rows;
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ProfilePage()),
    );
  }

  Future<void> _water(GardenPlant plant) async {
    final api = _gardenApi;
    if (api == null) return;

    try {
      final updated = await api.water(plant.id);
      if (!mounted) return;
      setState(() {
        final index = _plants.indexWhere((item) => item.id == plant.id);
        if (index >= 0) _plants[index] = updated;
      });
      _snack('${updated.displayName} sudah disiram.');
    } on GardenException catch (e) {
      if (mounted) _snack(e.message);
    } catch (_) {
      if (mounted) _snack('Gagal menyiram. Coba lagi.');
    }
  }

  Future<void> _delete(GardenPlant plant) async {
    final api = _gardenApi;
    if (api == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Hapus dari kebun?'),
        content: Text(
          '${plant.displayName} akan dihapus dari kebunmu. Catatannya tetap tersimpan di Jurnal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: TanaminColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await api.remove(plant.id);
      if (!mounted) return;
      setState(() => _plants.removeWhere((item) => item.id == plant.id));
      _snack('${plant.displayName} dihapus dari kebun.');
    } on GardenException catch (e) {
      if (mounted) _snack(e.message);
    } catch (_) {
      if (mounted) _snack('Gagal menghapus. Coba lagi.');
    }
  }

  Future<void> _open(GardenPlant plant) async {
    final gardenApi = _gardenApi;
    final notesApi = _notesApi;
    if (gardenApi == null || notesApi == null) return;

    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => GardenPlantPage(
          plant: plant,
          gardenApi: gardenApi,
          notesApi: notesApi,
        ),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _addNote(GardenPlant plant) async {
    final notesApi = _notesApi;
    final gardenApi = _gardenApi;
    if (notesApi == null || gardenApi == null) return;

    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => GardenPlantPage(
          plant: plant,
          gardenApi: gardenApi,
          notesApi: notesApi,
          openComposer: true,
        ),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final thirsty = _thirsty;

    return Scaffold(
      backgroundColor: TanaminColors.cream,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: TanaminColors.forest,
          onRefresh: _load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _header(plantCount: _plants.length, thirsty: thirsty.length),
              ),
              SliverToBoxAdapter(child: _sectionHeader()),
              if (!_loading &&
                  _error == null &&
                  _filter == _GardenFilter.all &&
                  _query.isEmpty &&
                  thirsty.isNotEmpty)
                SliverToBoxAdapter(child: _thirstyStrip(thirsty)),
              ..._contentSlivers(),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header({required int plantCount, required int thirsty}) {
    final user = context.watch<AuthState>().user;
    final subtitle = plantCount == 0
        ? 'Mulai kebun pertamamu hari ini.'
        : '$plantCount tanaman · $thirsty perlu disiram';

    return SizedBox(
      height: 182,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipPath(
              clipper: _HeaderCurveClipper(),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [TanaminColors.deepForest, TanaminColors.forest],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -48,
                      top: -58,
                      child: _decorCircle(
                        176,
                        Colors.white.withValues(alpha: 0.06),
                      ),
                    ),
                    Positioned(
                      left: -40,
                      bottom: -60,
                      child: _decorCircle(
                        148,
                        TanaminColors.sage.withValues(alpha: 0.16),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 12, 30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _brandMark(),
                              const SizedBox(width: 10),
                              const Text(
                                'Tanamin',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                  color: Colors.white,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: 'Tambah tanaman',
                                onPressed: widget.onExplorePlants,
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  color: Colors.white,
                                ),
                              ),

                              Tooltip(
                                message: 'Lihat Profil',
                                child: Semantics(
                                  button: true,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: _openProfile,
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: UserAvatar(
                                        user: user,
                                        size: 40,
                                        borderColor:
                                            Colors.white.withValues(alpha: 0.75),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Hi, ${user?.username ?? 'User'}',
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.3,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Kebunku',
                            style: TextStyle(
                              fontSize: 28,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.4,
                              color: Colors.white.withValues(alpha: 0.82),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _decorCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _brandMark() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(11),
      ),
      child: const Icon(Icons.eco_outlined, size: 20, color: Colors.white),
    );
  }

  Widget _sectionHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tanamanmu',
                  style: TextStyle(
                    fontSize: 20,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: TanaminColors.ink,
                  ),
                ),
              ),
              _sortButton(),
            ],
          ),
          const SizedBox(height: 12),
          _searchField(),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              children: [
                ChoicePill(
                  label: 'Semua',
                  selected: _filter == _GardenFilter.all,
                  onTap: () => setState(() => _filter = _GardenFilter.all),
                ),
                const SizedBox(width: 8),
                ChoicePill(
                  label: 'Perlu disiram',
                  selected: _filter == _GardenFilter.thirsty,
                  onTap: () => setState(() => _filter = _GardenFilter.thirsty),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sortButton() {
    return PopupMenuButton<bool>(
      tooltip: 'Urutkan tanaman',
      onSelected: (value) => setState(() => _sortByName = value),
      itemBuilder: (_) => [
        CheckedPopupMenuItem(
          value: false,
          checked: !_sortByName,
          child: const Text('Terbaru'),
        ),
        CheckedPopupMenuItem(
          value: true,
          checked: _sortByName,
          child: const Text('Nama A–Z'),
        ),
      ],
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: TanaminColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFDCE7D7)),
        ),
        child: const Icon(
          Icons.swap_vert,
          size: 20,
          color: TanaminColors.ink,
        ),
      ),
    );
  }

  Widget _searchField() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: TanaminColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE3EDDE)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          const Icon(Icons.search, size: 20, color: TanaminColors.subInk),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              textAlignVertical: TextAlignVertical.center,
              style: const TextStyle(fontSize: 14, color: TanaminColors.ink),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: 'Cari tanaman di kebunmu',
                hintStyle: TextStyle(
                  fontSize: 13.5,
                  color: TanaminColors.subInk,
                ),
              ),
            ),
          ),
          if (_query.isNotEmpty)
            IconButton(
              tooltip: 'Hapus pencarian',
              onPressed: () => setState(() => _query = ''),
              icon: const Icon(
                Icons.close,
                size: 18,
                color: TanaminColors.subInk,
              ),
            )
          else
            const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _thirstyStrip(List<GardenPlant> plants) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.water_drop,
                size: 16,
                color: Color(0xFF7A4E08),
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Perlu disiram',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: TanaminColors.ink,
                  ),
                ),
              ),
              Text(
                '${plants.length} tanaman',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: TanaminColors.subInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 84,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              itemCount: plants.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final plant = plants[index];
                return _ThirstyCard(
                  plant: plant,
                  onOpen: () => _open(plant),
                  onWater: () => _water(plant),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _contentSlivers() {
    if (_loading) {
      return [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
          sliver: SliverGrid(
            gridDelegate: _gridDelegate,
            delegate: SliverChildBuilderDelegate(
              (context, index) => const _SkeletonCard(),
              childCount: 6,
            ),
          ),
        ),
      ];
    }

    if (_error != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _errorState(_error!),
        ),
      ];
    }

    if (_plants.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _emptyState(),
        ),
      ];
    }

    final rows = _visible;
    if (rows.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _noMatchState(),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
        sliver: SliverGrid(
          gridDelegate: _gridDelegate,
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final plant = rows[index];
              return GardenPlantCard(
                plant: plant,
                onTap: () => _open(plant),
                onWater: () => _water(plant),
                onAddNote: () => _addNote(plant),
                onDelete: () => _delete(plant),
              );
            },
            childCount: rows.length,
          ),
        ),
      ),
    ];
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                color: TanaminColors.mist,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.yard_outlined,
                size: 34,
                color: TanaminColors.forest,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Kebunmu masih kosong',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: TanaminColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tambahkan tanaman dari katalog, lalu catat pertumbuhannya di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: TanaminColors.subInk,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: widget.onExplorePlants,
              style: FilledButton.styleFrom(
                backgroundColor: TanaminColors.forest,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.eco_outlined, size: 18),
              label: const Text(
                'Jelajah tanaman',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _noMatchState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off,
              size: 44,
              color: TanaminColors.moss,
            ),
            const SizedBox(height: 12),
            const Text(
              'Tidak ada tanaman yang cocok',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: TanaminColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Coba kata kunci lain atau ubah filter.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: TanaminColors.subInk),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => setState(() {
                _query = '';
                _filter = _GardenFilter.all;
              }),
              child: const Text('Reset pencarian'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: TanaminColors.mist,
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
              'Gagal memuat kebun',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: TanaminColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: TanaminColors.subInk,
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
      ),
    );
  }

  static const _gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 220,
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    childAspectRatio: 0.7,
  );
}

class _ThirstyCard extends StatelessWidget {
  final GardenPlant plant;
  final VoidCallback onOpen;
  final VoidCallback onWater;

  const _ThirstyCard({
    required this.plant,
    required this.onOpen,
    required this.onWater,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TanaminColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 214,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEBCB95)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: PlantImage(plant: plant.plant),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: TanaminColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Jadwal siram lewat',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF7A4E08),
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextButton(
                      onPressed: onWater,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 24),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        foregroundColor: TanaminColors.forest,
                        backgroundColor: TanaminColors.mist,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Siram',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: TanaminColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F264D38),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(child: ColoredBox(color: Color(0xFFE4EDDF))),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 92,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4EDDF),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 64,
                  height: 9,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDF3E9),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - 26)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height + 20,
        size.width,
        size.height - 26,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
