import 'package:flutter/material.dart';
import 'package:proyek_uas/models/garden_plant.dart';
import 'package:proyek_uas/theme/tanamin_palette.dart';
import 'package:proyek_uas/widgets/garden_status_pill.dart';
import 'package:proyek_uas/widgets/plant_image.dart';

class GardenPlantCard extends StatelessWidget {
  final GardenPlant plant;
  final VoidCallback onTap;
  final VoidCallback onWater;
  final VoidCallback onAddNote;
  final VoidCallback onDelete;

  const GardenPlantCard({
    super.key,
    required this.plant,
    required this.onTap,
    required this.onWater,
    required this.onAddNote,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${plant.displayName}, ${plant.journalCount} catatan',
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14264D38),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: TanaminColors.surface,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      PlantImage(plant: plant.plant),
                      if (plant.needsWater)
                        const Positioned(
                          top: 8,
                          left: 8,
                          child: GardenStatusPill(),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 6, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plant.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          color: TanaminColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        plant.plant.displayScientificName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          height: 1.3,
                          fontStyle: FontStyle.italic,
                          color: TanaminColors.subInk,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.menu_book_outlined,
                            size: 13,
                            color: TanaminColors.moss,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${plant.journalCount} catatan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: TanaminColors.subInk,
                              ),
                            ),
                          ),
                          _menu(),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _menu() {
    return PopupMenuButton<String>(
      tooltip: 'Opsi tanaman',
      onSelected: (value) {
        switch (value) {
          case 'water':
            onWater();
          case 'note':
            onAddNote();
          case 'delete':
            onDelete();
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: 'water',
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.water_drop_outlined),
            title: Text('Siram sekarang'),
          ),
        ),
        PopupMenuItem(
          value: 'note',
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.edit_note_outlined),
            title: Text('Tambah catatan'),
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.delete_outline, color: TanaminColors.danger),
            title: Text(
              'Hapus dari kebun',
              style: TextStyle(color: TanaminColors.danger),
            ),
          ),
        ),
      ],
      child: const SizedBox(
        width: 34,
        height: 34,
        child: Icon(Icons.more_vert, size: 18, color: TanaminColors.subInk),
      ),
    );
  }
}
