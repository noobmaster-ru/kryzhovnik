import 'package:flutter_test/flutter_test.dart';
import 'package:kryzhovnik_app/features/cart/data/cart_models.dart';
import 'package:kryzhovnik_app/features/catalog/data/catalog_models.dart';
import 'package:kryzhovnik_app/features/checkout/data/checkout_models.dart';
import 'package:kryzhovnik_app/features/product/data/product_models.dart';

import '../helpers/fake_api.dart';

void main() {
  test('CatalogPage parses real /fapi/catalog/ payload', () {
    final page = CatalogPage.fromJson(fixture('catalog_page1.json') as Map<String, dynamic>);
    expect(page.count, greaterThan(0));
    expect(page.pageSize, 30);
    expect(page.results, isNotEmpty);
    final v = page.results.first;
    expect(v.id, 4953);
    expect(v.productId, 4082);
    expect(v.name, contains('субстрат'));
    expect(v.imageUrl, startsWith('https://'));
    expect(v.images.length, 4);
    expect(v.isWholesale, isFalse);
    expect(page.brands, contains('Avgust'));
  });

  test('Category list parses', () {
    final j = fixture('categories.json') as Map<String, dynamic>;
    final cats =
        (j['results'] as List).map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
    expect(cats.any((c) => c.name == 'Субстраты'), isTrue);
    expect(cats.any((c) => c.id == 48), isTrue);
  });

  test('Product parses variations and cross_sell', () {
    final p = Product.fromJson(fixture('product_4082.json') as Map<String, dynamic>);
    expect(p.id, 4082);
    expect(p.variations.length, 2);
    expect(p.variations.first.brand, 'Plantit');
    expect(p.variations.first.article, '17300');
    expect(p.crossSell, isEmpty);
  });

  test('Cart parses and recomputes totals', () {
    final c = Cart.fromJson(fixture('cart.json') as Map<String, dynamic>);
    expect(c.items.length, 2);
    expect(c.count, 3);
    expect(c.subtotal, 1900);
    final updated =
        c.withItems(c.items.map((e) => e.variationId == 4953 ? e.copyWith(qty: 3) : e).toList());
    expect(updated.count, 4);
    expect(updated.subtotal, 350 * 3 + 1200);
    expect(c.items.first.title, 'Универсальный кокосовый субстрат 7 л');
  });

  test('PvzPoint parses CDEK location', () {
    final j = fixture('cdek_pvz_44.json') as Map<String, dynamic>;
    final pts =
        (j['points'] as List).map((e) => PvzPoint.fromJson(e as Map<String, dynamic>)).toList();
    expect(pts.first.code, 'MSK481');
    expect(pts.first.latitude, closeTo(55.647, 0.01));
    expect(pts.first.address, contains('Поречная'));
  });

  test('CheckoutOptions parses', () {
    final o = CheckoutOptions.fromJson(fixture('checkout_options.json') as Map<String, dynamic>);
    expect(o.cdekDefaultCity, 44);
    expect(o.tariffPvz, 136);
    expect(o.tariffDoor, 137);
    expect(o.yandexMapsApiKey, isNotEmpty);
  });

  group('CatalogQuery', () {
    test('toParams matches site URL params', () {
      const q = CatalogQuery(
          q: 'семена', sale: true, categories: {48, 33}, sort: CatalogSort.priceAsc, priceMin: 100);
      final p = q.toParams(page: 2);
      expect(p['q'], 'семена');
      expect(p['sale'], '1');
      expect(p['cat'], containsAll([48, 33]));
      expect(p['sort'], 'price_asc');
      expect(p['price_min'], 100);
      expect(p['page'], 2);
      expect(p.containsKey('price_max'), isFalse);
    });

    test('fromUri round-trips deep link /catalog?sale=1&cat=48', () {
      final q = CatalogQuery.fromUri(const {
        'sale': ['1'],
        'cat': ['48'],
        'sort': ['price_desc']
      });
      expect(q.sale, isTrue);
      expect(q.categories, {48});
      expect(q.sort, CatalogSort.priceDesc);
      expect(q.hasFilters, isTrue);
      expect(q.clearFilters().hasFilters, isFalse);
      expect(q.clearFilters().sale, isTrue);
    });

    test('equality by key', () {
      expect(
          const CatalogQuery(categories: {1, 2}), equals(const CatalogQuery(categories: {2, 1})));
      expect(const CatalogQuery(q: 'a'), isNot(equals(const CatalogQuery(q: 'b'))));
    });
  });
}
