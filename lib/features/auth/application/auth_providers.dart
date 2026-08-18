import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cart/application/cart_providers.dart';
import '../../favorites/application/favorites_providers.dart';
import '../data/auth_repository.dart';

/// Текущий пользователь (`/fapi/me/`). После login/logout корзина и избранное перечитываются —
/// сервер сливает гостевую сессию с аккаунтом.
class AuthNotifier extends AsyncNotifier<Me> {
  @override
  Future<Me> build() => ref.watch(authRepositoryProvider).me();

  Future<void> login(String email, String password) async {
    await ref.read(authRepositoryProvider).login(email: email, password: password);
    await _reload();
  }

  Future<void> logout() async {
    try {
      await ref.read(authRepositoryProvider).logout();
    } finally {
      await _reload();
    }
  }

  Future<void> _reload() async {
    state = AsyncData(await ref.read(authRepositoryProvider).me());
    ref.invalidate(cartProvider);
    ref.invalidate(favoritesProvider);
  }

  Future<void> refresh() => _reload();
}

final authProvider = AsyncNotifierProvider<AuthNotifier, Me>(AuthNotifier.new);

final isAuthenticatedProvider = Provider<bool>(
    (ref) => ref.watch(authProvider.select((s) => s.valueOrNull?.authenticated ?? false)));
