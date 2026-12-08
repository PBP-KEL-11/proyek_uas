import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:proyek_uas/api/api_client.dart';
import 'package:proyek_uas/api/garden_api.dart';
import 'package:proyek_uas/api/plant_api.dart';
import 'package:proyek_uas/authentication/services/api_client.dart' as auth;
import 'package:proyek_uas/models/plant.dart';
import 'package:proyek_uas/models/plant_filters.dart';
import 'package:proyek_uas/models/plant_labels.dart';
import 'package:proyek_uas/pages/api_check_page.dart';
import 'package:proyek_uas/theme/tanamin_palette.dart';
import 'package:proyek_uas/widgets/choice_pill.dart';
import 'package:proyek_uas/widgets/plant_card.dart';
import 'package:proyek_uas/widgets/plant_detail_sheet.dart';
import 'package:proyek_uas/widgets/plant_filter_sheet.dart';

class PlantPage extends StatefulWidget {
  final PlantApi? api;

  /// Dipanggil setelah tanaman berhasil ditambahkan ke kebun.
  final VoidCallback? onGardenChanged;

  /// Dipanggil saat pengguna ingin langsung membuka tab Kebun.
  final VoidCallback? onOpenGarden;

  const PlantPage({
    super.key,
    this.api,
    this.onGardenChanged,
    this.onOpenGarden,
  });

  @override
  State<PlantPage> createState() => _PlantPageState();
}

class _PlantPageState extends State<PlantPage> {
  static const _gridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 220,
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    childAspectRatio: 0.74,
  );

  static const List<_FilterOption> _wateringOptions = [
    _FilterOption(null, 'Semua'),
    _FilterOption('frequent', 'Sering'),
    _FilterOption('average', 'Sedang'),
    _FilterOption('minimum', 'Jarang'),
    _FilterOption('none', 'Tidak perlu'),
  ];

  late final PlantApi _plantApi = widget.api ?? PlantApi();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Plant> _plants = [];
  Timer? _debounce;

  String? _query;
  PlantFilters _filters = PlantFilters.empty;
  String? _error;

  int _page = 1;
  int _totalCount = 0;
  bool _isInitialLoading = true;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final remaining =
        _scrollController.position.maxScrollExtent - _scrollController.position.pixels;
    if (remaining < 420) {
      _loadMore();
    }
  }

  Future<void> _loadFirstPage({bool clear = false}) async {
    setState(() {
      _isInitialLoading = true;
      _error = null;
      if (clear) {
        _plants.clear();
        _totalCount = 0;
      }
    });

    try {
      final result = await _plantApi.search(
        q: _query,
        filters: _filters,
        page: 1,
      );
      if (!mounted) return;
      setState(() {
        _plants
          ..clear()
          ..addAll(result.plants);
        _totalCount = result.count;
        _page = 1;
        _isInitialLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.statusCode == 502
            ? 'Katalog tanaman sedang tidak bisa diakses. ${e.message}'
            : e.message;
        _isInitialLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error =
            'Tidak bisa terhubung ke server. Periksa koneksi dan alamat API.';
        _isInitialLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || _isInitialLoading) return;
    if (_plants.length >= _totalCount) return;

    setState(() => _isLoadingMore = true);
    final nextPage = _page + 1;

    try {
      final result = await _plantApi.search(
        q: _query,
        filters: _filters,
        page: nextPage,
      );
      if (!mounted) return;

      final existingIds = _plants.map((plant) => plant.id).toSet();
      setState(() {
        _plants.addAll(
          result.plants.where((plant) => !existingIds.contains(plant.id)),
        );
        _page = nextPage;
        _totalCount = result.count;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      final next = value.trim();
      if (next == (_query ?? '')) return;
      _query = next.isEmpty ? null : next;
      _loadFirstPage(clear: true);
    });
  }

  void _onSearchSubmitted(String value) {
    _debounce?.cancel();
    FocusScope.of(context).unfocus();
    final next = value.trim();
    if (next == (_query ?? '')) return;
    _query = next.isEmpty ? null : next;
    _loadFirstPage(clear: true);
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    if (_query == null) return;
    _query = null;
    _loadFirstPage(clear: true);
  }

  void _selectWatering(String? value) {
    if (value == _filters.watering) return;
    _applyFilters(_filters.copyWith(watering: value));
  }

  void _applyFilters(PlantFilters filters) {
    setState(() => _filters = filters);
    _loadFirstPage(clear: true);
  }

  Future<void> _openFilters() async {
    final result = await showPlantFilterSheet(
      context: context,
      initial: _filters,
    );
    if (result == null || !mounted) return;
    setState(() => _filters = result);
    _loadFirstPage(clear: true);
  }

  void _resetFilters() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _query = null;
      _filters = PlantFilters.empty;
    });
    _loadFirstPage(clear: true);
  }

  void _openDetail(Plant plant) {
    final authClient = context.read<auth.ApiClient?>();
    if (authClient == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Silakan login untuk menambah ke kebun.'),
          ),
        );
      return;
    }

    showPlantDetailSheet(
      context: context,
      plant: plant,
      api: _plantApi,
      gardenApi: GardenApi(authClient.cookieRequest),
      onAdded: widget.onGardenChanged,
      onOpenGarden: widget.onOpenGarden,
    );
  }

  void _openApiCheck() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ApiCheckPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TanaminColors.cream,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: TanaminColors.forest,
          onRefresh: _loadFirstPage,
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: _buildSectionHeader()),
              ..._buildContentSlivers(),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 208,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            bottom: 30,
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
                      right: -46,
                      top: -54,
                      child: _decorCircle(
                        170,
                        Colors.white.withValues(alpha: 0.06),
                      ),
                    ),
                    Positioned(
                      left: -34,
                      bottom: -58,
                      child: _decorCircle(
                        140,
                        TanaminColors.sage.withValues(alpha: 0.14),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 8, 30),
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
                                tooltip: 'Cek API',
                                onPressed: _openApiCheck,
                                icon: const Icon(
                                  Icons.bug_report_outlined,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Jelajah Tanaman',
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
                            'Temukan spesies yang cocok untuk kebunmu.',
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
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            child: _buildSearchField(),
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
      child: const Icon(
        Icons.eco_outlined,
        size: 20,
        color: Colors.white,
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: TanaminColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F264D38),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          const Icon(
            Icons.search,
            size: 21,
            color: TanaminColors.subInk,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              onSubmitted: _onSearchSubmitted,
              textInputAction: TextInputAction.search,
              textAlignVertical: TextAlignVertical.center,
              style: const TextStyle(
                fontSize: 14.5,
                color: TanaminColors.ink,
              ),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Cari tanaman, mis. aloe...',
                hintStyle: TextStyle(
                  fontSize: 14,
                  color: TanaminColors.subInk,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _searchController,
            builder: (context, value, child) {
              if (value.text.isEmpty) return const SizedBox(width: 8);
              return IconButton(
                tooltip: 'Hapus pencarian',
                onPressed: _clearSearch,
                icon: const Icon(
                  Icons.close,
                  size: 18,
                  color: TanaminColors.subInk,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: Text(
                  'Katalog Tanaman',
                  style: TextStyle(
                    fontSize: 21,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: TanaminColors.ink,
                  ),
                ),
              ),
              if (_error == null && _totalCount > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    '$_totalCount tanaman',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: TanaminColors.subInk,
                    ),
                  ),
                ),
            ],
          ),
          if (_query != null) ...[
            const SizedBox(height: 4),
            Text(
              'Hasil untuk “$_query”',
              style: const TextStyle(
                fontSize: 12.5,
                color: TanaminColors.subInk,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    itemCount: _wateringOptions.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final option = _wateringOptions[index];
                      return ChoicePill(
                        label: option.label,
                        selected: option.value == _filters.watering,
                        onTap: () => _selectWatering(option.value),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _FilterButton(
                count: _filters.extraCount,
                onTap: _openFilters,
              ),
            ],
          ),
          if (_filters.extraCount > 0) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _activeFilterChips(),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _activeFilterChips() {
    final chips = <Widget>[];

    if (_filters.sunlight != null) {
      chips.add(
        _ActiveFilterChip(
          label: sunlightLabel(_filters.sunlight),
          onRemove: () =>
              _applyFilters(_filters.copyWith(sunlight: null)),
        ),
      );
    }
    if (_filters.indoor != null) {
      chips.add(
        _ActiveFilterChip(
          label: _filters.indoor == '1' ? 'Dalam ruangan' : 'Luar ruangan',
          onRemove: () => _applyFilters(_filters.copyWith(indoor: null)),
        ),
      );
    }
    if (_filters.edible != null) {
      chips.add(
        _ActiveFilterChip(
          label: _filters.edible! ? 'Bisa dimakan' : 'Tidak bisa dimakan',
          onRemove: () => _applyFilters(_filters.copyWith(edible: null)),
        ),
      );
    }
    if (_filters.poisonous != null) {
      chips.add(
        _ActiveFilterChip(
          label: _filters.poisonous! ? 'Beracun' : 'Tidak beracun',
          onRemove: () => _applyFilters(_filters.copyWith(poisonous: null)),
        ),
      );
    }

    return chips;
  }

  List<Widget> _buildContentSlivers() {
    if (_isInitialLoading && _plants.isEmpty) {
      return [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          sliver: SliverGrid(
            gridDelegate: _gridDelegate,
            delegate: SliverChildBuilderDelegate(
              (context, index) => const _SkeletonPlantCard(),
              childCount: 6,
            ),
          ),
        ),
      ];
    }

    if (_error != null && _plants.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _ErrorState(
            message: _error!,
            onRetry: () => _loadFirstPage(clear: true),
          ),
        ),
      ];
    }

    if (_plants.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _EmptyState(
            hasFilters: _query != null || !_filters.isEmpty,
            onReset: _resetFilters,
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        sliver: SliverGrid(
          gridDelegate: _gridDelegate,
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final plant = _plants[index];
              return PlantCard(
                plant: plant,
                onTap: () => _openDetail(plant),
              );
            },
            childCount: _plants.length,
          ),
        ),
      ),
      if (_isLoadingMore)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: TanaminColors.forest,
                ),
              ),
            ),
          ),
        ),
      if (!_isLoadingMore && _plants.length >= _totalCount)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Center(
              child: Text(
                'Semua tanaman sudah dimuat',
                style: TextStyle(
                  fontSize: 12,
                  color: TanaminColors.subInk.withValues(alpha: 0.85),
                ),
              ),
            ),
          ),
        ),
    ];
  }
}

class _FilterOption {
  final String? value;
  final String label;

  const _FilterOption(this.value, this.label);
}

class _FilterButton extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _FilterButton({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = count > 0;
    return Material(
      color: active ? TanaminColors.forest : TanaminColors.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active ? TanaminColors.forest : const Color(0xFFDCE7D7),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.tune,
                size: 16,
                color: active ? Colors.white : TanaminColors.ink,
              ),
              const SizedBox(width: 5),
              Text(
                active ? 'Filter ($count)' : 'Filter',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? Colors.white : TanaminColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveFilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _ActiveFilterChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 7, 6),
      decoration: BoxDecoration(
        color: TanaminColors.mist,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: TanaminColors.forest,
            ),
          ),
          const SizedBox(width: 3),
          InkWell(
            onTap: onRemove,
            customBorder: const CircleBorder(),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(
                Icons.close,
                size: 14,
                color: TanaminColors.forest,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonPlantCard extends StatelessWidget {
  const _SkeletonPlantCard();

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
          const Expanded(
            child: ColoredBox(color: Color(0xFFE4EDDF)),
          ),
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

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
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
              'Gagal memuat tanaman',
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
              onPressed: onRetry,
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
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text(
                'Coba lagi',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasFilters;
  final VoidCallback onReset;

  const _EmptyState({required this.hasFilters, required this.onReset});

  @override
  Widget build(BuildContext context) {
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
                Icons.local_florist_outlined,
                size: 32,
                color: TanaminColors.forest,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada tanaman yang cocok',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: TanaminColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasFilters
                  ? 'Coba kata kunci lain atau ubah filter tanamanmu.'
                  : 'Katalog sedang kosong. Tarik ke bawah untuk memuat ulang.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: TanaminColors.subInk,
              ),
            ),
            if (hasFilters) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: onReset,
                style: TextButton.styleFrom(
                  foregroundColor: TanaminColors.forest,
                ),
                child: const Text(
                  'Reset pencarian',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HeaderCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height - 26)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height + 20,
        size.width,
        size.height - 26,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
