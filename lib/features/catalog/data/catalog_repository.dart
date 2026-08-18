import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/cache/json_cache.dart';
import 'catalog_models.dart';

/// Каталог и категории. Сеть → кэш (для offline показываем последнюю удачную страницу 1).
class CatalogRepository {
  CatalogRepository(this._api, this._cache);

  final ApiClient _api;
  final JsonCache _cache;

  Future<CatalogPage> fetchPage(CatalogQuery query, {int page = 1}) async {
    final cacheKey = 'catalog:${query.key}:p$page';
    try {
      final json = await _api.get(Endpoints.catalog, query: query.toParams(page: page));
      if (page == 1) await _cache.put(cacheKey, json);
      return CatalogPage.fromJson(json);
    } on ApiException catch (e) {
      if (e.isOffline && page == 1) {
        final cached = await _cache.get(cacheKey);
        if (cached != null) return CatalogPage.fromJson(cached.data);
      }
      rethrow;
    }
  }

  Future<List<Category>> fetchCategories() async {
    const cacheKey = 'categories';
    try {
      final json = await _api.get(Endpoints.categories);
      await _cache.put(cacheKey, json);
      return _parseCategories(json);
    } on ApiException catch (e) {
      if (e.isOffline) {
        final cached = await _cache.get(cacheKey);
        if (cached != null) return _parseCategories(cached.data);
      }
      rethrow;
    }
  }

  static List<Category> _parseCategories(Map<String, dynamic> json) =>
      (json['results'] as List? ?? const [])
          .map((e) => Category.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
}

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(ref.watch(apiClientProvider), ref.watch(jsonCacheProvider)),
);
