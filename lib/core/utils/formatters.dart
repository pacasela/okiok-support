import 'package:intl/intl.dart';

final _money = NumberFormat.currency(locale: 'ru_RU', symbol: '₽', decimalDigits: 2);
final _moneyCompact = NumberFormat.currency(locale: 'ru_RU', symbol: '₽', decimalDigits: 0);
final _date = DateFormat('dd.MM.yyyy', 'ru_RU');
final _dateTime = DateFormat('dd.MM.yyyy HH:mm', 'ru_RU');
final _time = DateFormat('HH:mm', 'ru_RU');

String formatMoney(num? value, {bool compact = false}) {
  if (value == null) return '—';
  return (compact ? _moneyCompact : _money).format(value);
}

String formatNumber(num? value) {
  if (value == null) return '0';
  return NumberFormat.decimalPattern('ru_RU').format(value);
}

DateTime? parseDate(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value.toLocal();
  return DateTime.tryParse(value.toString())?.toLocal();
}

String formatDate(Object? value) => parseDate(value) == null ? '—' : _date.format(parseDate(value)!);

String formatDateTime(Object? value) =>
    parseDate(value) == null ? '—' : _dateTime.format(parseDate(value)!);

String formatTime(Object? value) =>
    parseDate(value) == null ? '' : _time.format(parseDate(value)!);

String plural(int n, String one, String few, String many) {
  final abs = n.abs() % 100;
  if (abs >= 11 && abs <= 19) return many;
  switch (abs % 10) {
    case 1:
      return one;
    case 2:
    case 3:
    case 4:
      return few;
    default:
      return many;
  }
}

String timeAgo(Object? value) {
  final date = parseDate(value);
  if (date == null) return '';
  final diff = DateTime.now().difference(date);
  if (diff.inMinutes < 1) return 'только что';
  if (diff.inMinutes < 60) return '${diff.inMinutes} ${plural(diff.inMinutes, 'минуту', 'минуты', 'минут')} назад';
  if (diff.inHours < 24) return '${diff.inHours} ${plural(diff.inHours, 'час', 'часа', 'часов')} назад';
  if (diff.inDays < 7) return '${diff.inDays} ${plural(diff.inDays, 'день', 'дня', 'дней')} назад';
  return formatDate(date);
}

String humanFileSize(num? bytes) {
  if (bytes == null || bytes <= 0) return '';
  const units = ['Б', 'КБ', 'МБ', 'ГБ'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  return '${value.toStringAsFixed(unit == 0 ? 0 : 1)} ${units[unit]}';
}

String initialsOf(String? name) {
  final parts = (name ?? '').trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
}

String maskEmail(String? email) {
  if (email == null || !email.contains('@')) return '—';
  final parts = email.split('@');
  final name = parts.first;
  final visible = name.length <= 2 ? name : name.substring(0, 2);
  return '$visible***@${parts.last}';
}
