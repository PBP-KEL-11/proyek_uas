import 'package:flutter/material.dart';
import 'package:proyek_uas/api/api_client.dart';
import 'package:proyek_uas/api/garden_api.dart';
import 'package:proyek_uas/api/plant_api.dart';
import 'package:proyek_uas/models/plant.dart';
import 'package:proyek_uas/models/plant_detail.dart';
import 'package:proyek_uas/models/plant_labels.dart';
import 'package:proyek_uas/theme/tanamin_palette.dart';
import 'package:proyek_uas/widgets/plant_image.dart';

Future<void> showPlantDetailSheet({
  required BuildContext context,
  required Plant plant,
  required PlantApi api,
  required GardenApi gardenApi,
  VoidCallback? onAdded,
  VoidCallback? onOpenGarden,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x59000000),
    builder: (context) => PlantDetailSheet(
      plant: plant,
      api: api,
      gardenApi: gardenApi,
      onAdded: onAdded,
      onOpenGarden: onOpenGarden,
    ),
  );
}

class PlantDetailSheet extends StatefulWidget {
  final Plant plant;
  final PlantApi api;
  final GardenApi gardenApi;
  final VoidCallback? onAdded;
  final VoidCallback? onOpenGarden;

  const PlantDetailSheet({
    super.key,
    required this.plant,
    required this.api,
    required this.gardenApi,
    this.onAdded,
    this.onOpenGarden,
  });

  @override
  State<PlantDetailSheet> createState() => _PlantDetailSheetState();
}

class _PlantDetailSheetState extends State<PlantDetailSheet> {
  PlantDetail? _detail;
  String? _detailError;
  bool _isLoadingDetail = true;

  bool _isAdding = false;
  bool _isAdded = false;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  String get _name => _detail?.commonName ?? widget.plant.commonName;

  String get _scientific =>
      _detail?.displayScientificName ?? widget.plant.displayScientificName;

  Future<void> _loadDetail() async {
    setState(() {
      _isLoadingDetail = true;
      _detailError = null;
    });

    try {
      final detail = await widget.api.getDetail(widget.plant.id);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _isLoadingDetail = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _detailError = e.statusCode == 404
            ? 'Detail tanaman ini belum tersedia di katalog.'
            : e.message;
        _isLoadingDetail = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _detailError = 'Tidak bisa memuat detail. Periksa koneksi lalu coba lagi.';
        _isLoadingDetail = false;
      });
    }
  }

  Future<void> _addToGarden() async {
    if (_isAdding || _isAdded) return;
    setState(() => _isAdding = true);

    try {
      final created = await widget.gardenApi.addSpecies(widget.plant.id);
      if (!mounted) return;

      setState(() => _isAdded = true);
      widget.onAdded?.call();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              created
                  ? '$_name masuk ke kebunmu.'
                  : '$_name sudah ada di kebunmu.',
            ),
            backgroundColor: TanaminColors.forest,
          ),
        );
    } on GardenException catch (e) {
      if (!mounted) return;
      _showError(e.message);
    } catch (_) {
      if (!mounted) return;
      _showError('Tidak bisa terhubung ke server. Coba lagi.');
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  void _openGarden() {
    Navigator.of(context).pop();
    widget.onOpenGarden?.call();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: TanaminColors.danger,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return Container(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.92),
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: TanaminColors.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _imageHeader(context),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _name,
                          style: const TextStyle(
                            fontSize: 24,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: TanaminColors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _scientific,
                          style: const TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            color: TanaminColors.subInk,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Divider(color: TanaminColors.mist, height: 1),
                        const SizedBox(height: 18),
                        _buildDetailBody(),
                        const SizedBox(height: 18),
                        Text(
                          'Sumber data: Perenual Plant API.',
                          style: TextStyle(
                            fontSize: 12,
                            color: TanaminColors.subInk.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _addFooter(media),
        ],
      ),
    );
  }

  Widget _buildDetailBody() {
    if (_isLoadingDetail) {
      return const _DetailSkeleton();
    }

    if (_detailError != null) {
      return _DetailError(message: _detailError!, onRetry: _loadDetail);
    }

    final detail = _detail!;
    final sunlight = detail.sunlight.map(sunlightLabel).join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final tileWidth = (constraints.maxWidth - 12) / 2;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: tileWidth,
                  child: _DetailTile(
                    icon: Icons.account_tree_outlined,
                    label: 'Famili',
                    value: detail.family,
                  ),
                ),
                SizedBox(
                  width: tileWidth,
                  child: _DetailTile(
                    icon: Icons.local_florist_outlined,
                    label: 'Genus',
                    value: detail.genus,
                  ),
                ),
                SizedBox(
                  width: tileWidth,
                  child: _DetailTile(
                    icon: Icons.water_drop_outlined,
                    label: 'Penyiraman',
                    value: wateringLabel(detail.watering),
                  ),
                ),
                SizedBox(
                  width: tileWidth,
                  child: _DetailTile(
                    icon: Icons.schedule_outlined,
                    label: 'Frekuensi siram',
                    value: detail.wateringFrequency ?? '—',
                  ),
                ),
                SizedBox(
                  width: constraints.maxWidth,
                  child: _DetailTile(
                    icon: Icons.wb_sunny_outlined,
                    label: 'Cahaya',
                    value: sunlight.isEmpty ? '—' : sunlight,
                  ),
                ),
                SizedBox(
                  width: tileWidth,
                  child: _DetailTile(
                    icon: Icons.meeting_room_outlined,
                    label: 'Lokasi',
                    value: indoorBoolLabel(detail.indoor),
                  ),
                ),
                SizedBox(
                  width: tileWidth,
                  child: _DetailTile(
                    icon: Icons.warning_amber_rounded,
                    label: 'Beracun',
                    value: yesNoLabel(detail.poisonous),
                  ),
                ),
                SizedBox(
                  width: tileWidth,
                  child: _DetailTile(
                    icon: Icons.restaurant_outlined,
                    label: 'Bisa dimakan',
                    value: yesNoLabel(detail.edible),
                  ),
                ),
                SizedBox(
                  width: tileWidth,
                  child: _DetailTile(
                    icon: Icons.autorenew,
                    label: 'Siklus',
                    value: cycleLabel(detail.cycle),
                  ),
                ),
              ],
            );
          },
        ),
        if (detail.careLevel != null && detail.careLevel!.isNotEmpty) ...[
          const SizedBox(height: 12),
          _DetailTile(
            icon: Icons.spa_outlined,
            label: 'Tingkat perawatan',
            value: careLevelLabel(detail.careLevel),
          ),
        ],
        if (detail.description != null &&
            detail.description!.trim().isNotEmpty) ...[
          const SizedBox(height: 22),
          const Text(
            'Tentang tanaman',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: TanaminColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            detail.description!.trim(),
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.55,
              color: TanaminColors.ink,
            ),
          ),
        ],
      ],
    );
  }

  Widget _addFooter(MediaQueryData media) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, media.padding.bottom + 16),
      decoration: const BoxDecoration(
        color: TanaminColors.cream,
        border: Border(top: BorderSide(color: Color(0xFFE1EBDD))),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: FilledButton.icon(
          onPressed: _isAdding
              ? null
              : (_isAdded ? _openGarden : _addToGarden),
          style: FilledButton.styleFrom(
            backgroundColor: _isAdded
                ? TanaminColors.deepForest
                : TanaminColors.forest,
            disabledBackgroundColor: TanaminColors.sage,
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: _isAdding
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Icon(
                  _isAdded
                      ? Icons.yard_outlined
                      : Icons.add_circle_outline,
                ),
          label: Text(
            _isAdding
                ? 'Menambahkan...'
                : _isAdded
                    ? 'Lihat Kebun'
                    : 'Tambah ke Kebun',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _imageHeader(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 10,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PlantImage(plant: widget.plant),
          Positioned(
            top: 12,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Material(
              color: TanaminColors.surface,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.of(context).pop(),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(
                    Icons.close,
                    size: 20,
                    color: TanaminColors.ink,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: TanaminColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE3EDDE)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: TanaminColors.mist,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: TanaminColors.forest),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: TanaminColors.subInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? '—' : value,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: TanaminColors.ink,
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

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (var i = 0; i < 6; i++)
              Container(
                width: i == 0 ? constraints.maxWidth : tileWidth,
                height: 58,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDF3E9),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DetailError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _DetailError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: TanaminColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: TanaminColors.danger.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                size: 18,
                color: TanaminColors.danger,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: TanaminColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: TanaminColors.forest,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 36),
              ),
              child: const Text(
                'Coba lagi',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
