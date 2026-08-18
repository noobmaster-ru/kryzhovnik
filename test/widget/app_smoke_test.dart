import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kryzhovnik_app/app/app.dart';

import '../helpers/fake_api.dart';

/// Скелетоны/индикаторы анимируются бесконечно — pumpAndSettle не подходит.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('app boots to Home with 5 tabs, opens catalog and product', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final adapter = FakeAdapter(defaultRoutes());
    await tester.pumpWidget(
      ProviderScope(
          overrides: testOverrides(fakeApi({}, adapter: adapter)), child: const KryzhovnikApp()),
    );
    await settle(tester);

    expect(find.text('Крыжовник'), findsWidgets);
    for (final t in ['Главная', 'Каталог', 'Избранное', 'Корзина', 'Профиль']) {
      expect(find.text(t), findsWidgets, reason: 'tab $t');
    }
    expect(find.textContaining('Всё для сада'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('Хиты сезона'),
      find.byType(CustomScrollView).first,
      const Offset(0, -300),
    );
    await settle(tester);
    expect(find.text('Хиты сезона'), findsOneWidget);

    // Каталог
    await tester.tap(find.text('Каталог').last);
    await settle(tester);
    expect(find.textContaining('Найдено'), findsOneWidget);
    expect(find.text('Фильтры'), findsOneWidget);

    // Товар
    await tester.tap(find.textContaining('Универсальный кокосовый субстрат').first);
    await settle(tester);
    expect(find.text('В корзину'), findsWidgets);
    expect(find.textContaining('арт. 17300'), findsOneWidget);
    expect(adapter.calls.any((c) => c.path == '/fapi/product/4082/'), isTrue);

    // Снимаем дерево и «проматываем» keepAlive-таймеры провайдеров (3–5 мин).
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
  });
}
