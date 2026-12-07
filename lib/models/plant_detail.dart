/// Detail lengkap satu tanaman dari endpoint Perenual.
class PlantDetail {
  final int id;
  final String commonName;
  final String scientificName;
  final String family;
  final String genus;
  final String? imageUrl;
  final String? thumbnailUrl;
  final String? watering;
  final String? wateringFrequency;
  final List<String> sunlight;
  final bool? indoor;
  final bool? poisonous;
  final bool? edible;
  final String? cycle;
  final String? careLevel;
  final String? description;

  const PlantDetail({
    required this.id,
    required this.commonName,
    required this.scientificName,
    required this.family,
    required this.genus,
    this.imageUrl,
    this.thumbnailUrl,
    this.watering,
    this.wateringFrequency,
    this.sunlight = const [],
    this.indoor,
    this.poisonous,
    this.edible,
    this.cycle,
    this.careLevel,
    this.description,
  });

  factory PlantDetail.fromJson(Map<String, dynamic> json) {
    final scientific = json['scientific_name'];
    final scientificName = scientific is List
        ? scientific.whereType<String>().join(', ')
        : (scientific ?? '').toString();

    final image = json['default_image'];
    String? imageUrl;
    String? thumbnailUrl;
    if (image is Map) {
      imageUrl = (image['regular_url'] ??
              image['medium_url'] ??
              image['small_url'] ??
              image['original_url'])
          ?.toString();
      thumbnailUrl =
          (image['thumbnail'] ?? image['small_url'] ?? imageUrl)?.toString();
    }

    return PlantDetail(
      id: (json['id'] as num?)?.toInt() ?? 0,
      commonName: (json['common_name'] ?? 'Tanpa nama').toString(),
      scientificName: scientificName,
      family: (json['family'] ?? '').toString(),
      genus: (json['genus'] ?? '').toString(),
      imageUrl: imageUrl,
      thumbnailUrl: thumbnailUrl,
      watering: json['watering']?.toString(),
      wateringFrequency: _parseFrequency(json['watering_general_benchmark']),
      sunlight: _parseSunlight(json['sunlight']),
      indoor: _asBool(json['indoor']),
      poisonous: _asBool(json['poisonous']),
      edible: _asBool(json['edible']),
      cycle: json['cycle']?.toString(),
      careLevel: json['care_level']?.toString(),
      description: json['description']?.toString(),
    );
  }

  String get displayScientificName =>
      scientificName.isEmpty ? 'Spesies tanaman' : scientificName;

  static List<String> _parseSunlight(dynamic value) {
    if (value is List) {
      return value.whereType<String>().where((item) => item.isNotEmpty).toList();
    }
    if (value is String && value.isNotEmpty) return [value];
    return const [];
  }

  static bool? _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.toLowerCase().trim();
      if (normalized == 'true' || normalized == '1') return true;
      if (normalized == 'false' || normalized == '0') return false;
    }
    return null;
  }

  static String? _parseFrequency(dynamic value) {
    if (value is! Map) return null;
    final raw = (value['value'] ?? '').toString().replaceAll('"', '').trim();
    if (raw.isEmpty) return null;

    final unit = (value['unit'] ?? '').toString().toLowerCase().trim();
    final unitLabel = switch (unit) {
      'day' || 'days' => 'hari',
      'week' || 'weeks' => 'minggu',
      'month' || 'months' => 'bulan',
      _ => unit,
    };

    return '$raw $unitLabel'.trim();
  }
}
