/// Terjemahan nilai-nilai enum Perenual ke label Indonesia.
String wateringLabel(String? value) {
  switch (value?.toLowerCase().trim()) {
    case 'frequent':
      return 'Sering';
    case 'average':
      return 'Sedang';
    case 'minimum':
      return 'Jarang';
    case 'none':
      return 'Tidak perlu';
    default:
      return '—';
  }
}

String sunlightLabel(String? value) {
  final key = value
      ?.toLowerCase()
      .trim()
      .replaceAll('_', ' ')
      .replaceAll('-', ' ')
      .replaceAll(RegExp(r'\s+'), ' ');
  switch (key) {
    case 'full sun':
      return 'Matahari penuh';
    case 'part shade':
      return 'Teduh sebagian';
    case 'full shade':
      return 'Teduh penuh';
    case 'sun part shade':
      return 'Matahari + teduh';
    default:
      return value ?? '—';
  }
}

String indoorLabel(String? value) {
  if (value == null || value.isEmpty) return '—';
  return value == '1' ? 'Dalam ruangan' : 'Luar ruangan';
}

String cycleLabel(String? value) {
  switch (value?.toLowerCase().trim()) {
    case 'perennial':
      return 'Tahunan';
    case 'annual':
      return 'Semusim';
    case 'biennial':
      return 'Dua tahunan';
    default:
      return value == null || value.isEmpty ? '—' : value;
  }
}

String careLevelLabel(String? value) {
  switch (value?.toLowerCase().trim()) {
    case 'low':
      return 'Rendah';
    case 'medium':
      return 'Sedang';
    case 'high':
      return 'Tinggi';
    default:
      return value == null || value.isEmpty ? '—' : value;
  }
}

String yesNoLabel(bool? value) {
  if (value == null) return '—';
  return value ? 'Ya' : 'Tidak';
}

String indoorBoolLabel(bool? value) {
  if (value == null) return '—';
  return value ? 'Dalam ruangan' : 'Luar ruangan';
}
