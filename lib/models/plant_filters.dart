const Object _unset = Object();

/// Kumpulan filter katalog. Nilai mengikuti query param API Perenual.
class PlantFilters {
  final String? watering;
  final String? sunlight;
  final String? indoor; // '1' = dalam ruangan, '0' = luar ruangan
  final bool? edible;
  final bool? poisonous;

  const PlantFilters({
    this.watering,
    this.sunlight,
    this.indoor,
    this.edible,
    this.poisonous,
  });

  static const PlantFilters empty = PlantFilters();

  bool get isEmpty =>
      watering == null &&
      sunlight == null &&
      indoor == null &&
      edible == null &&
      poisonous == null;

  /// Jumlah filter selain penyiraman (yang tampil sebagai pill di halaman).
  int get extraCount =>
      [sunlight, indoor, edible, poisonous].where((value) => value != null).length;

  Map<String, String> toQuery() => {
        if (watering != null) 'watering': watering!,
        if (sunlight != null) 'sunlight': sunlight!,
        if (indoor != null) 'indoor': indoor!,
        if (edible != null) 'edible': edible! ? '1' : '0',
        if (poisonous != null) 'poisonous': poisonous! ? '1' : '0',
      };

  PlantFilters copyWith({
    Object? watering = _unset,
    Object? sunlight = _unset,
    Object? indoor = _unset,
    Object? edible = _unset,
    Object? poisonous = _unset,
  }) {
    return PlantFilters(
      watering: identical(watering, _unset) ? this.watering : watering as String?,
      sunlight: identical(sunlight, _unset) ? this.sunlight : sunlight as String?,
      indoor: identical(indoor, _unset) ? this.indoor : indoor as String?,
      edible: identical(edible, _unset) ? this.edible : edible as bool?,
      poisonous:
          identical(poisonous, _unset) ? this.poisonous : poisonous as bool?,
    );
  }
}
