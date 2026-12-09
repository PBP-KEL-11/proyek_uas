import '../models/garden_plant.dart';

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String shortDate(DateTime? value) {
  if (value == null) return '—';
  return '${value.day} ${_months[value.month - 1]} ${value.year}';
}

String dayBadge(DateTime? value) => value == null ? '—' : '${value.day}';
String monthBadge(DateTime? value) =>
    value == null ? '' : _months[value.month - 1];

String wateringInterval(int? days) =>
    days == null || days <= 0 ? 'Belum diatur' : 'Tiap $days hari';

String wateringHint(GardenPlant plant) {
  if (plant.needsWater) return 'Jadwal siram sudah lewat.';
  final next = plant.nextWatering;
  if (next == null) return 'Jadwal siram belum tersedia.';
  return 'Siram berikutnya ${shortDate(next)}';
}

String lastWateredHint(DateTime? value) => value == null
    ? 'Belum pernah disiram'
    : 'Terakhir disiram ${shortDate(value)}';

String journalDateLabel(DateTime? value) {
  if (value == null) return '—';
  return '${value.day} ${_months[value.month - 1]} ${value.year}';
}
