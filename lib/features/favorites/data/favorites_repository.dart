import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';
import '../../catalog/data/catalog_models.dart';

@immutable
class FavoritesData {
  const FavoritesData({required this.items, required this.ids});
  final List<Variation> items;
  final Set<int> ids;
  int get count => ids.length;

  factory FavoritesData.fromJson(Map<String, dynamic> j) {
    final items = (j['items'] as List? ?? const [])
        .map((e) => Variation.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final ids = (j['ids'] as List?)?.map((e) => (e as num).toInt()).toSet() ??
        items.map((e) => e.id).toSet();
    return FavoritesData(items: items, ids: ids);
  }

  static const empty = FavoritesData(items: [], ids: {});
}

class FavoritesRepository {
  FavoritesRepository(this._api);
  final ApiClient _api;

  Future<FavoritesData> fetch() async =>
      FavoritesData.fromJson(await _api.get(Endpoints.favorites));

  /// → active после переключения.
  Future<bool> toggle(int variationId) async {
    final j = await _api.post(Endpoints.favoritesToggle, {'variation_id': variationId});
    return j['active'] == true;
  }
}

final favoritesRepositoryProvider =
    Provider<FavoritesRepository>((ref) => FavoritesRepository(ref.watch(apiClientProvider)));
