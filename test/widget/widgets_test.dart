import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kryzhovnik_app/app/theme/theme.dart';
import 'package:kryzhovnik_app/core/widgets/k_button.dart';
import 'package:kryzhovnik_app/core/widgets/k_chip.dart';
import 'package:kryzhovnik_app/core/widgets/qty_stepper.dart';

Widget _wrap(Widget child) =>
    MaterialApp(theme: buildAppTheme(), home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('KButton is at least 48px tall and triggers onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_wrap(KButton(label: 'В корзину', onPressed: () => taps++)));
    final size = tester.getSize(find.byType(KButton));
    expect(size.height, greaterThanOrEqualTo(48));
    await tester.tap(find.text('В корзину'));
    expect(taps, 1);
  });

  testWidgets('KButton disabled/loading does not fire', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_wrap(KButton(label: 'X', loading: true, onPressed: () => taps++)));
    await tester.tap(find.byType(KButton));
    expect(taps, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('QtyStepper respects min and reports changes; buttons ≥ 40px', (tester) async {
    var value = 1;
    await tester.pumpWidget(
      _wrap(StatefulBuilder(
          builder: (_, set) => QtyStepper(value: value, onChanged: (v) => set(() => value = v)))),
    );
    // «−» при value == min отключена
    await tester.tap(find.bySemanticsLabel('Уменьшить'));
    await tester.pump();
    expect(value, 1);
    await tester.tap(find.bySemanticsLabel('Увеличить'));
    await tester.pump();
    expect(value, 2);
    expect(find.text('2'), findsOneWidget);
    final btn = tester.getSize(find.bySemanticsLabel('Увеличить'));
    expect(btn.width, greaterThanOrEqualTo(40));
    expect(btn.height, greaterThanOrEqualTo(40));
  });

  testWidgets('KChip shows count and remove button', (tester) async {
    var removed = false;
    await tester.pumpWidget(
        _wrap(KChip(label: 'Семена', count: 33, selected: true, onRemove: () => removed = true)));
    expect(find.text('Семена'), findsOneWidget);
    expect(find.text('33'), findsOneWidget);
    await tester.tap(find.byType(InkWell).last);
    expect(removed, isTrue);
  });
}
