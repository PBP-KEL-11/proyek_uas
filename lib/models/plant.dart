/// Data satu tanaman dari katalog Perenual.
class Plant {
  final int id;
  final String commonName;
  final String scientificName;
  final String family;
  final String genus;
  final String? imageUrl;
  final String? thumbnailUrl;
  final String? watering;
  final int? wateringDays;

  const Plant({
    required this.id,
    required this.commonName,
    required this.scientificName,
    required this.family,
    required this.genus,
    this.imageUrl,
    this.thumbnailUrl,
    this.watering,
    this.wateringDays,
  });

  factory Plant.fromJson(Map<String, dynamic> json) {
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
    // Endpoint garden Django mengirim `thumbnail` langsung di level atas.
    final plainThumbnail = json['thumbnail']?.toString();
    if ((thumbnailUrl == null || thumbnailUrl.isEmpty) &&
        plainThumbnail != null &&
        plainThumbnail.isNotEmpty) {
      thumbnailUrl = plainThumbnail;
    }

    return Plant(
      id: (json['id'] as num?)?.toInt() ?? 0,
      commonName: (json['common_name'] ?? 'Tanpa nama').toString(),
      scientificName: scientificName,
      family: (json['family'] ?? '').toString(),
      genus: (json['genus'] ?? '').toString(),
      imageUrl: imageUrl,
      thumbnailUrl: thumbnailUrl,
      watering: json['watering']?.toString(),
      wateringDays: (json['watering_days'] as num?)?.toInt(),
    );
  }

  String get displayScientificName =>
      scientificName.isEmpty ? 'Spesies tanaman' : scientificName;
}
