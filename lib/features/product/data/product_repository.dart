import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/cache/json_cache.dart';
import 'product_models.dart';

class ProductRepository {
  ProductRepository(this._api, this._cache);
  final ApiClient _api;
  final JsonCache _cache;

  Future<Product> fetch(int id) async {
    final key = 'product:$id';
    try {
      final json = await _api.get(Endpoints.product(id));
      await _cache.put(key, json);
      return Product.fromJson(json);
    } on ApiException catch (e) {
      if (e.isOffline) {
        final c = await _cache.get(key);
        if (c != null) return Product.fromJson(c.data);
      }
      rethrow;
    }
  }

  Future<ReviewsData> fetchReviews(int productId) async =>
      ReviewsData.fromJson(await _api.get(Endpoints.reviews(productId)));

  Future<void> postReview(int productId, {required int rating, required String text}) =>
      _api.post(Endpoints.reviews(productId), {'rating': rating, 'text': text});
}

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(ref.watch(apiClientProvider), ref.watch(jsonCacheProvider)),
);
