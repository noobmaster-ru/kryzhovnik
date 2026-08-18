import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import 'cart_models.dart';

class CartRepository {
  CartRepository(this._api);
  final ApiClient _api;

  Future<Cart> fetch() async => Cart.fromJson(await _api.get(Endpoints.cart));

  Future<Cart> add(int variationId, {int qty = 1}) async =>
      Cart.fromJson(await _api.post(Endpoints.cartAdd, {'variation_id': variationId, 'qty': qty}));

  Future<Cart> update(int variationId, int qty) async => Cart.fromJson(
      await _api.post(Endpoints.cartUpdate, {'variation_id': variationId, 'qty': qty}));

  Future<Cart> remove(int variationId) async =>
      Cart.fromJson(await _api.post(Endpoints.cartRemove, {'variation_id': variationId}));
}

final cartRepositoryProvider =
    Provider<CartRepository>((ref) => CartRepository(ref.watch(apiClientProvider)));
