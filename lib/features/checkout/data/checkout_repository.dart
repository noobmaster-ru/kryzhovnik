import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import 'checkout_models.dart';

class CheckoutRepository {
  CheckoutRepository(this._api);
  final ApiClient _api;

  Future<CheckoutOptions> options() async =>
      CheckoutOptions.fromJson(await _api.get(Endpoints.checkoutOptions));

  Future<List<CdekCity>> cities(String q) async {
    final j = await _api.get(Endpoints.cdekCities, query: {'q': q});
    return (j['cities'] as List? ?? const [])
        .map((e) => CdekCity.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<PvzPoint>> pvz(int cityCode) async {
    final j = await _api.get(Endpoints.cdekPvz, query: {'city_code': cityCode});
    return (j['points'] as List? ?? const [])
        .map((e) => PvzPoint.fromJson(Map<String, dynamic>.from(e as Map)))
        .where((p) => p.code.isNotEmpty)
        .toList();
  }

  /// → стоимость доставки или null, если рассчитать не удалось.
  Future<double?> calc({required int toCityCode, required int tariffCode}) async {
    final j = await _api
        .post(Endpoints.cdekCalc, {'to_city_code': toCityCode, 'tariff_code': tariffCode});
    return (j['total_sum'] as num?)?.toDouble();
  }

  Future<PlacedOrder> place(Map<String, dynamic> form) async =>
      PlacedOrder.fromJson(await _api.post(Endpoints.checkoutPlace, form));
}

final checkoutRepositoryProvider =
    Provider<CheckoutRepository>((ref) => CheckoutRepository(ref.watch(apiClientProvider)));
