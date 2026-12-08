import 'package:flutter/material.dart';
import 'package:proyek_uas/models/plant_filters.dart';
import 'package:proyek_uas/theme/tanamin_palette.dart';
import 'package:proyek_uas/widgets/choice_pill.dart';

Future<PlantFilters?> showPlantFilterSheet({
  required BuildContext context,
  required PlantFilters initial,
}) {
  return showModalBottomSheet<PlantFilters>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x59000000),
    builder: (_) => PlantFilterSheet(initial: initial),
  );
}

class PlantFilterSheet extends StatefulWidget {
  final PlantFilters initial;

  const PlantFilterSheet({super.key, required this.initial});

  @override
  State<PlantFilterSheet> createState() => _PlantFilterSheetState();
}

class _PlantFilterSheetState extends State<PlantFilterSheet> {
  late String? _watering = widget.initial.watering;
  late String? _sunlight = widget.initial.sunlight;
  late String? _indoor = widget.initial.indoor;
  late bool? _edible = widget.initial.edible;
  late bool? _poisonous = widget.initial.poisonous;

  void _reset() {
    setState(() {
      _watering = null;
      _sunlight = null;
      _indoor = null;
      _edible = null;
      _poisonous = null;
    });
  }

  void _apply() {
    Navigator.of(context).pop(
      PlantFilters(
        watering: _watering,
        sunlight: _sunlight,
        indoor: _indoor,
        edible: _edible,
        poisonous: _poisonous,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return Container(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.9),
      decoration: const BoxDecoration(
        color: TanaminColors.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _header(context),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _section(
                    title: 'Penyiraman',
                    children: [
                      _pill('Semua', _watering == null,
                          () => setState(() => _watering = null)),
                      _pill('Sering', _watering == 'frequent',
                          () => setState(() => _watering = 'frequent')),
                      _pill('Sedang', _watering == 'average',
                          () => setState(() => _watering = 'average')),
                      _pill('Jarang', _watering == 'minimum',
                          () => setState(() => _watering = 'minimum')),
                      _pill('Tidak perlu', _watering == 'none',
                          () => setState(() => _watering = 'none')),
                    ],
                  ),
                  _section(
                    title: 'Cahaya',
                    children: [
                      _pill('Semua', _sunlight == null,
                          () => setState(() => _sunlight = null)),
                      _pill('Teduh penuh', _sunlight == 'full_shade',
                          () => setState(() => _sunlight = 'full_shade')),
                      _pill('Teduh sebagian', _sunlight == 'part_shade',
                          () => setState(() => _sunlight = 'part_shade')),
                      _pill('Matahari + teduh', _sunlight == 'sun-part_shade',
                          () => setState(() => _sunlight = 'sun-part_shade')),
                      _pill('Matahari penuh', _sunlight == 'full_sun',
                          () => setState(() => _sunlight = 'full_sun')),
                    ],
                  ),
                  _section(
                    title: 'Lokasi',
                    children: [
                      _pill('Semua', _indoor == null,
                          () => setState(() => _indoor = null)),
                      _pill('Dalam ruangan', _indoor == '1',
                          () => setState(() => _indoor = '1')),
                      _pill('Luar ruangan', _indoor == '0',
                          () => setState(() => _indoor = '0')),
                    ],
                  ),
                  _section(
                    title: 'Bisa dimakan',
                    children: [
                      _pill('Semua', _edible == null,
                          () => setState(() => _edible = null)),
                      _pill('Ya', _edible == true,
                          () => setState(() => _edible = true)),
                      _pill('Tidak', _edible == false,
                          () => setState(() => _edible = false)),
                    ],
                  ),
                  _section(
                    title: 'Beracun',
                    children: [
                      _pill('Semua', _poisonous == null,
                          () => setState(() => _poisonous = null)),
                      _pill('Ya', _poisonous == true,
                          () => setState(() => _poisonous = true)),
                      _pill('Tidak', _poisonous == false,
                          () => setState(() => _poisonous = false)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          _footer(media),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: TanaminColors.sage,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Filter Tanaman',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: TanaminColors.ink,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Tutup',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.close,
                  size: 20,
                  color: TanaminColors.subInk,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _section({required String title, required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: TanaminColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: children),
        ],
      ),
    );
  }

  Widget _pill(String label, bool selected, VoidCallback onTap) {
    return ChoicePill(label: label, selected: selected, onTap: onTap);
  }

  Widget _footer(MediaQueryData media) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, media.padding.bottom + 16),
      decoration: const BoxDecoration(
        color: TanaminColors.cream,
        border: Border(top: BorderSide(color: Color(0xFFE1EBDD))),
      ),
      child: Row(
        children: [
          TextButton(
            onPressed: _reset,
            style: TextButton.styleFrom(
              foregroundColor: TanaminColors.forest,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
            child: const Text(
              'Reset',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: _apply,
                style: FilledButton.styleFrom(
                  backgroundColor: TanaminColors.forest,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Terapkan',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
