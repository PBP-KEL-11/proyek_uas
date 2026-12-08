const categories = <String, String>{
  'sayur': 'Sayur',
  'bumbu': 'Bumbu Dapur',
  'herbal': 'Herbal',
  'bunga': 'Bunga',
  'buah': 'Buah',
  'lainnya': 'Lainnya',
};
const statuses = <String, String>{
  'planned': 'Planned',
  'seeded': 'Seeded',
  'growing': 'Growing',
  'harvesting': 'Harvesting',
  'done': 'Done',
};
const methods = <String, String>{
  'indoor_start': 'Indoor Start',
  'direct_sow': 'Direct Sow',
  'transplant': 'Transplant',
};

class Note {
  final int id;
  final String plantName,
      title,
      category,
      status,
      plantingMethod,
      plantedDate,
      location,
      content;
  final String? image;
  final int? gardenPlantId;
  final DateTime? createdAt;
  const Note({
    required this.id,
    required this.plantName,
    required this.title,
    required this.category,
    required this.status,
    required this.plantingMethod,
    required this.plantedDate,
    required this.location,
    required this.content,
    this.image,
    this.gardenPlantId,
    this.createdAt,
  });

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: int.parse(json['id'].toString()),
    plantName: json['plant_name'] as String,
    title: json['title'] as String,
    category: json['category'] as String,
    status: json['status'] as String,
    plantingMethod: json['planting_method'] as String,
    plantedDate: json['planted_date'] as String,
    location: json['location'] as String? ?? '',
    content: json['content'] as String? ?? '',
    image: json['image'] as String?,
    gardenPlantId: (json['garden_plant'] as num?)?.toInt(),
    createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
  );
  Map<String, String> toJson() => {
    'plant_name': plantName,
    'title': title,
    'category': category,
    'status': status,
    'planting_method': plantingMethod,
    'planted_date': plantedDate,
    'location': location,
    'content': content,
    if (gardenPlantId != null) 'garden_plant': gardenPlantId.toString(),
  };
}
