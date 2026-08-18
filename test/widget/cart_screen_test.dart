import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kryzhovnik_app/app/theme/theme.dart';
import 'package:kryzhovnik_app/features/cart/presentation/cart_screen.dart';

import '../helpers/fake_api.dart';

void main() {
  testWidgets('shows items, total and updates qty via API', (tester) async {
    final adapter = FakeAdapter({
      ...defaultRoutes(),
      'POST /fapi/cart/update/': (req) {
        final j = fixture('cart.json') as Map<String, dynamic>;
        (j['items'] as List)[0]['qty'] = req.data['qty'];
        return j;
      },
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(fakeApi({}, adapter: adapter)),
        child: MaterialApp(theme: buildAppTheme(), home: const CartScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Универсальный кокосовый субстрат'), findsOneWidget);
    expect(find.text('Подставка под цветы на колесах белая'), findsOneWidget);
    expect(find.text('1\u00A0900\u00A0₽'), findsWidgets);
    expect(find.text('Оформить заказ'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Увеличить').first);
    await tester.pumpAndSettle();
    expect(
        adapter.calls.any((c) =>
            c.path == '/fapi/cart/update/' && c.data['variation_id'] == 4953 && c.data['qty'] == 3),
        isTrue);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('empty cart shows empty state', (tester) async {
    final routes = defaultRoutes()
      ..['/fapi/cart/'] = (_) => {'items': [], 'count': 0, 'subtotal': 0};
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(fakeApi(routes)),
        child: MaterialApp(theme: buildAppTheme(), home: const CartScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Корзина пуста'), findsOneWidget);
    expect(find.text('В каталог →'), findsOneWidget);
  });
}
