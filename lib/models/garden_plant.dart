import 'plant.dart';

/// Satu tanaman milik pengguna di Kebun Saya.
class GardenPlant {
  final int id;
  final Plant plant;
  final String nickname;
  final String notes;
  final DateTime? lastWatered;
  final DateTime? nextWatering;
  final DateTime? addedAt;
  final bool needsWater;
  final int journalCount;
  final DateTime? lastJournalAt;

  const GardenPlant({
    required this.id,
    required this.plant,
    required this.nickname,
    required this.notes,
    required this.lastWatered,
    required this.nextWatering,
    required this.addedAt,
    required this.needsWater,
    required this.journalCount,
    required this.lastJournalAt,
  });

  factory GardenPlant.fromJson(Map<String, dynamic> json) {
    final detail = json['plant_detail'];
    final plant = detail is Map
        ? Plant.fromJson(Map<String, dynamic>.from(detail))
        : Plant(
            id: (json['plant'] as num?)?.toInt() ?? 0,
            commonName: 'Tanaman',
            scientificName: '',
            family: '',
            genus: '',
          );

    return GardenPlant(
      id: (json['id'] as num?)?.toInt() ?? 0,
      plant: plant,
      nickname: (json['nickname'] ?? '').toString(),
      notes: (json['notes'] ?? '').toString(),
      lastWatered: _parseDate(json['last_watered']),
      nextWatering: _parseDate(json['next_watering']),
      addedAt: _parseDate(json['added_at']),
      needsWater: json['needs_water'] == true,
      journalCount: (json['journal_count'] as num?)?.toInt() ?? 0,
      lastJournalAt: _parseDate(json['last_journal_at']),
    );
  }

  String get displayName {
    final value = nickname.trim();
    return value.isEmpty ? plant.commonName : value;
  }

  static DateTime? _parseDate(dynamic value) {
    final raw = value?.toString();
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }
}
