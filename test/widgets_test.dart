import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:okiok_support/core/theme/app_theme.dart';
import 'package:okiok_support/core/widgets/oki_card.dart';
import 'package:okiok_support/core/widgets/oki_chips.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: buildOkiTheme(Brightness.light),
      home: Scaffold(body: child),
    );

void main() {
  testWidgets('status chip renders the Russian ticket label', (tester) async {
    await tester.pumpWidget(_wrap(const OkiStatusChip('open')));
    expect(find.text('Открыто'), findsOneWidget);
  });

  testWidgets('priority chip renders urgent label', (tester) async {
    await tester.pumpWidget(_wrap(const OkiPriorityChip('urgent')));
    expect(find.text('Критический'), findsOneWidget);
  });

  testWidgets('card renders its child and reacts to taps', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      _wrap(OkiCard(onTap: () => tapped++, child: const Text('Карточка'))),
    );
    expect(find.text('Карточка'), findsOneWidget);
    await tester.tap(find.text('Карточка'));
    expect(tapped, 1);
  });

  testWidgets('badge hides zero and shows counts', (tester) async {
    await tester.pumpWidget(_wrap(const Row(children: [OkiBadge(0), OkiBadge(7)])));
    expect(find.text('0'), findsNothing);
    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('dark theme also renders', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildOkiTheme(Brightness.dark),
        home: const Scaffold(body: OkiStatusChip('closed')),
      ),
    );
    expect(find.text('Закрыто'), findsOneWidget);
  });
}
