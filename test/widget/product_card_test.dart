import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kryzhovnik_app/app/theme/theme.dart';
import 'package:kryzhovnik_app/features/catalog/data/catalog_models.dart';
import 'package:kryzhovnik_app/features/catalog/presentation/widgets/product_card.dart';
import 'package:kryzhovnik_app/features/catalog/presentation/widgets/product_grid_delegate.dart';

import '../helpers/fake_api.dart';

void main() {
  const item = Variation(
    id: 4953,
    productId: 4082,
    name: 'Универсальный кокосовый субстрат 7 л',
    category: 'Субстраты',
    description: 'Описание товара для карточки',
    price: 349.6,
  );

  testWidgets('renders like the site card and adds to cart', (tester) async {
    final adapter = FakeAdapter({
      ...defaultRoutes(),
      'POST /fapi/cart/add/': (_) => fixture('cart.json'),
      'POST /fapi/favorites/toggle/': (_) => {'active': true},
    });
    final api = fakeApi({}, adapter: adapter);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(api),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
              body: SizedBox(
                  width: 200,
                  height: productCardHeight(200),
                  child: const ProductCard(item: item))),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('СУБСТРАТЫ'), findsOneWidget);
    expect(find.textContaining('Универсальный кокосовый субстрат'), findsOneWidget);
    expect(find.text('350\u00A0₽'), findsOneWidget);
    expect(find.text('за упаковку'), findsOneWidget);
    expect(find.text('Хит'), findsOneWidget);
    expect(find.text('Оригинал'), findsOneWidget);
    expect(find.textContaining('В наличии'), findsOneWidget);

    // Touch targets
    final add = find.bySemanticsLabel('В корзину');
    expect(tester.getSize(add).width, greaterThanOrEqualTo(44));
    final fav = find.bySemanticsLabel('В избранное');
    expect(tester.getSize(fav).width, greaterThanOrEqualTo(44));

    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(
        adapter.calls.any((c) =>
            c.path == '/fapi/cart/add/' && c.data['variation_id'] == 4953 && c.data['qty'] == 1),
        isTrue);
    expect(find.text('Добавлено в корзину'), findsOneWidget);

    await tester.tap(fav);
    await tester.pumpAndSettle();
    expect(
        adapter.calls
            .any((c) => c.path == '/fapi/favorites/toggle/' && c.data['variation_id'] == 4953),
        isTrue);
    expect(find.bySemanticsLabel('Убрать из избранного'), findsOneWidget);
  });
}
