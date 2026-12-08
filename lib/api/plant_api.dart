import 'package:proyek_uas/api/api_client.dart';
import 'package:proyek_uas/models/plant.dart';
import 'package:proyek_uas/models/plant_detail.dart';
import 'package:proyek_uas/models/plant_filters.dart';

/// Hasil satu halaman pencarian katalog.
class PlantSearchResult {
  final List<Plant> plants;
  final int count;
  final int page;

  const PlantSearchResult({
    required this.plants,
    required this.count,
    required this.page,
  });
}

/// Endpoint katalog tanaman (`/api/plants/`) yang diteruskan ke Perenual.
class PlantApi {
  PlantApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<PlantSearchResult> search({
    String? q,
    int page = 1,
    PlantFilters filters = PlantFilters.empty,
  }) async {
    final data = await _client.get(
      '/api/plants/',
      query: {
        'page': '$page',
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
        ...filters.toQuery(),
      },
    );

    final raw = data is List
        ? data
        : data is Map
            ? (data['results'] ?? const [])
            : const [];

    final plants = <Plant>[
      for (final item in raw)
        if (item is Map) Plant.fromJson(Map<String, dynamic>.from(item)),
    ];

    final count = data is Map
        ? (data['count'] as num?)?.toInt() ?? plants.length
        : plants.length;

    return PlantSearchResult(plants: plants, count: count, page: page);
  }

  Future<List<Plant>> getAll({String? q, int page = 1}) async =>
      (await search(q: q, page: page)).plants;

  /// Detail lengkap satu spesies (nama ilmiah, famili, penyiraman, cahaya, dll).
  Future<PlantDetail> getDetail(int speciesId) async {
    final data = await _client.get('/api/plants/species/$speciesId/');
    return PlantDetail.fromJson(Map<String, dynamic>.from(data as Map));
  }

  /// Tambah tanaman ke kebun lewat species_id Perenual.
  /// Mengembalikan `true` kalau benar-benar baru ditambahkan.
  Future<bool> addToGarden(int speciesId) async {
    final data = await _client.post(
      '/api/plants/garden/add/',
      body: {'species_id': speciesId},
    );
    return data is Map && data['created'] == true;
  }

  Future<Map<String, dynamic>> getById(int id) async {
    final data = await _client.get('/api/plants/$id/');
    return Map<String, dynamic>.from(data);
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final data = await _client.post('/api/plants/', body: body);
    return Map<String, dynamic>.from(data);
  }

  Future<Map<String, dynamic>> update(int id, Map<String, dynamic> body) async {
    final data = await _client.patch('/api/plants/$id/', body: body);
    return Map<String, dynamic>.from(data);
  }

  Future<void> delete(int id) => _client.delete('/api/plants/$id/');
}
