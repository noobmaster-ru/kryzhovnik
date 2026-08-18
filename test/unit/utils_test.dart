import 'package:flutter_test/flutter_test.dart';
import 'package:kryzhovnik_app/core/api/endpoints.dart';
import 'package:kryzhovnik_app/core/utils/media_url.dart';
import 'package:kryzhovnik_app/core/utils/plural.dart';
import 'package:kryzhovnik_app/core/utils/price_format.dart';

void main() {
  group('formatPrice', () {
    test('rounds like Math.round and adds ₽', () {
      expect(formatPrice(0), '0\u00A0₽');
      expect(formatPrice(349.5), '350\u00A0₽');
      expect(formatPrice(1250), '1\u00A0250\u00A0₽');
      expect(formatPrice(1234567.2), '1\u00A0234\u00A0567\u00A0₽');
      expect(formatPrice(999, withCurrency: false), '999');
    });
  });

  group('plural', () {
    test('russian forms', () {
      expect(countWithNoun(1, 'товар', 'товара', 'товаров'), '1 товар');
      expect(countWithNoun(3, 'товар', 'товара', 'товаров'), '3 товара');
      expect(countWithNoun(5, 'товар', 'товара', 'товаров'), '5 товаров');
      expect(countWithNoun(11, 'товар', 'товара', 'товаров'), '11 товаров');
      expect(countWithNoun(21, 'товар', 'товара', 'товаров'), '21 товар');
      expect(countWithNoun(112, 'товар', 'товара', 'товаров'), '112 товаров');
    });
  });

  group('mediaUrl', () {
    test('prefixes relative media paths', () {
      expect(mediaUrl('/media/p/1.webp'), '${Endpoints.baseUrl}/media/p/1.webp');
      expect(mediaUrl('https://x/y.png'), 'https://x/y.png');
      expect(mediaUrl(null), isNull);
      expect(mediaUrl(''), isNull);
    });
  });
}
