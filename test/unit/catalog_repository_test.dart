import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kryzhovnik_app/core/api/api_exception.dart';
import 'package:kryzhovnik_app/core/cache/json_cache.dart';
import 'package:kryzhovnik_app/features/catalog/data/catalog_models.dart';
import 'package:kryzhovnik_app/features/catalog/data/catalog_repository.dart';

import '../helpers/fake_api.dart';

void main() {
  test('serves cached first page when offline', () async {
    var online = true;
    final api = fakeApi({
      '/fapi/catalog/': (req) => online
          ? fixture('catalog_page1.json')
          : DioException.connectionError(requestOptions: req, reason: 'offline'),
    });
    final repo = CatalogRepository(api, MemoryJsonCache());
    final p1 = await repo.fetchPage(const CatalogQuery());
    expect(p1.results, isNotEmpty);

    online = false;
    final cached = await repo.fetchPage(const CatalogQuery());
    expect(cached.results.length, p1.results.length);

    // Для другого запроса кэша нет → ошибка offline.
    await expectLater(
      repo.fetchPage(const CatalogQuery(q: 'other')),
      throwsA(isA<ApiException>().having((e) => e.isOffline, 'offline', isTrue)),
    );
  });

  test('sends site-compatible query params', () async {
    final adapter = FakeAdapter({'/fapi/catalog/': (_) => fixture('catalog_page1.json')});
    final repo = CatalogRepository(fakeApi({}, adapter: adapter), MemoryJsonCache());
    await repo.fetchPage(const CatalogQuery(sale: true, categories: {48}), page: 2);
    final q = adapter.calls.single.queryParameters;
    expect(q['sale'], '1');
    expect(q['cat'], [48]);
    expect(q['page'], 2);
  });
}
