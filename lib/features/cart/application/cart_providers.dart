import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cart_models.dart';
import '../data/cart_repository.dart';

/// Серверная корзина (гостевая или пользователя). Оптимистичные апдейты qty/удаления.
class CartNotifier extends AsyncNotifier<Cart> {
  @override
  Future<Cart> build() => ref.watch(cartRepositoryProvider).fetch();

  Future<void> add(int variationId, {int qty = 1}) async {
    unawaited(HapticFeedback.lightImpact());
    final cart = await ref.read(cartRepositoryProvider).add(variationId, qty: qty);
    // Ответ add на сайте не всегда содержит корзину целиком — перечитываем при пустом.
    state = AsyncData(cart.items.isEmpty && cart.count == 0
        ? await ref.read(cartRepositoryProvider).fetch()
        : cart);
  }

  Future<void> setQty(int variationId, int qty) async {
    if (qty < 1) return remove(variationId);
    final prev = state.valueOrNull ?? Cart.empty;
    state = AsyncData(
      prev.withItems(
          prev.items.map((e) => e.variationId == variationId ? e.copyWith(qty: qty) : e).toList()),
    );
    try {
      state = AsyncData(await ref.read(cartRepositoryProvider).update(variationId, qty));
    } catch (_) {
      state = AsyncData(prev);
      rethrow;
    }
  }

  Future<void> remove(int variationId) async {
    final prev = state.valueOrNull ?? Cart.empty;
    unawaited(HapticFeedback.mediumImpact());
    state =
        AsyncData(prev.withItems(prev.items.where((e) => e.variationId != variationId).toList()));
    try {
      state = AsyncData(await ref.read(cartRepositoryProvider).remove(variationId));
    } catch (_) {
      state = AsyncData(prev);
      rethrow;
    }
  }

  Future<void> refresh() async {
    state = AsyncData(await ref.read(cartRepositoryProvider).fetch());
  }
}

final cartProvider = AsyncNotifierProvider<CartNotifier, Cart>(CartNotifier.new);

final cartCountProvider =
    Provider<int>((ref) => ref.watch(cartProvider.select((s) => s.valueOrNull?.count ?? 0)));

/// Количество конкретной вариации в корзине (для карточек: «В корзине · 2»).
final cartQtyProvider = Provider.family<int, int>(
  (ref, variationId) => ref.watch(
    cartProvider.select(
      (s) =>
          s.valueOrNull?.items
              .where((e) => e.variationId == variationId)
              .fold<int>(0, (a, e) => a + e.qty) ??
          0,
    ),
  ),
);
