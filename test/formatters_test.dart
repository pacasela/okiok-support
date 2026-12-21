import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:okiok_support/core/utils/formatters.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ru_RU');
  });

  test('formatMoney formats rubles and handles null', () {
    expect(formatMoney(null), '—');
    expect(formatMoney(1234.5), contains('₽'));
    expect(formatMoney(1234.5), contains('1'));
    expect(formatMoney(0), contains('₽'));
  });

  test('formatDate uses the Russian date pattern', () {
    expect(formatDate(DateTime(2026, 1, 2)), '02.01.2026');
    expect(formatDate(null), '—');
  });

  test('plural picks the Russian form', () {
    expect(plural(1, 'тикет', 'тикета', 'тикетов'), 'тикет');
    expect(plural(2, 'тикет', 'тикета', 'тикетов'), 'тикета');
    expect(plural(5, 'тикет', 'тикета', 'тикетов'), 'тикетов');
    expect(plural(11, 'тикет', 'тикета', 'тикетов'), 'тикетов');
    expect(plural(21, 'тикет', 'тикета', 'тикетов'), 'тикет');
  });

  test('humanFileSize', () {
    expect(humanFileSize(512), '512 Б');
    expect(humanFileSize(2048), '2.0 КБ');
    expect(humanFileSize(null), '');
  });

  test('initialsOf', () {
    expect(initialsOf('Иван Петров'), 'ИП');
    expect(initialsOf('Иван'), 'И');
    expect(initialsOf(''), '?');
  });

  test('parseDate accepts ISO strings', () {
    expect(parseDate('2026-01-02T10:30:00Z'), isNotNull);
    expect(parseDate('not-a-date'), isNull);
  });
}
