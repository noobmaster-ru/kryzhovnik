import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/data/catalog_models.dart';
import '../data/favorites_repository.dart';

/// Избранное: список + set id для мгновенной подсветки «сердца» на карточках.
class FavoritesNotifier extends AsyncNotifier<FavoritesData> {
  @override
  Future<FavoritesData> build() => ref.watch(favoritesRepositoryProvider).fetch();

  bool contains(int variationId) => state.valueOrNull?.ids.contains(variationId) ?? false;

  /// Оптимистичное переключение; при ошибке откатываем.
  Future<bool> toggle(Variation v) async {
    final prev = state.valueOrNull ?? FavoritesData.empty;
    final wasActive = prev.ids.contains(v.id);
    unawaited(HapticFeedback.lightImpact());
    state = AsyncData(
      FavoritesData(
        items: wasActive ? prev.items.where((e) => e.id != v.id).toList() : [v, ...prev.items],
        ids: wasActive ? (prev.ids.toSet()..remove(v.id)) : {...prev.ids, v.id},
      ),
    );
    try {
      final active = await ref.read(favoritesRepositoryProvider).toggle(v.id);
      if (active != !wasActive) {
        // Сервер разошёлся с оптимистичным состоянием — синхронизируемся.
        state = AsyncData(await ref.read(favoritesRepositoryProvider).fetch());
      }
      return active;
    } catch (e) {
      state = AsyncData(prev);
      rethrow;
    }
  }

  Future<void> refresh() async {
    state = AsyncData(await ref.read(favoritesRepositoryProvider).fetch());
  }
}

final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, FavoritesData>(FavoritesNotifier.new);

final isFavoriteProvider = Provider.family<bool, int>(
  (ref, id) => ref.watch(favoritesProvider.select((s) => s.valueOrNull?.ids.contains(id) ?? false)),
);

final favoritesCountProvider =
    Provider<int>((ref) => ref.watch(favoritesProvider.select((s) => s.valueOrNull?.count ?? 0)));
