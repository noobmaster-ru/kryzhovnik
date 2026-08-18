import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/k_badge.dart';
import '../../core/widgets/k_icons.dart';
import '../../core/widgets/offline_banner.dart';
import '../../features/cart/application/cart_providers.dart';
import '../../features/favorites/application/favorites_providers.dart';
import '../theme/tokens.dart';

/// Нижняя навигация: Главная · Каталог · Избранное · Корзина · Профиль.
/// Каждая вкладка держит свой стек (indexedStack); повторный тап — к корню вкладки.
class TabShell extends ConsumerWidget {
  const TabShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(cartCountProvider);
    final favCount = ref.watch(favoritesCountProvider);
    return Scaffold(
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(child: shell),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) {
          HapticFeedback.selectionClick();
          shell.goBranch(i, initialLocation: i == shell.currentIndex);
        },
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          const NavigationDestination(
            icon: KIcon(KIcons.home, size: 24, color: KColors.muted),
            selectedIcon: KIcon(KIcons.home, size: 24, color: KColors.forest),
            label: 'Главная',
          ),
          const NavigationDestination(
            icon: KIcon(KIcons.catalog, size: 24, color: KColors.muted),
            selectedIcon: KIcon(KIcons.catalog, size: 24, color: KColors.forest),
            label: 'Каталог',
          ),
          NavigationDestination(
            icon: _Badged(
                count: favCount, child: const KIcon(KIcons.heart, size: 24, color: KColors.muted)),
            selectedIcon: _Badged(
                count: favCount,
                child: const KIcon(KIcons.heartFilled, size: 24, color: KColors.forest)),
            label: 'Избранное',
          ),
          NavigationDestination(
            icon: _Badged(
                count: cartCount, child: const KIcon(KIcons.cart, size: 24, color: KColors.muted)),
            selectedIcon: _Badged(
                count: cartCount, child: const KIcon(KIcons.cart, size: 24, color: KColors.forest)),
            label: 'Корзина',
          ),
          const NavigationDestination(
            icon: KIcon(KIcons.user, size: 24, color: KColors.muted),
            selectedIcon: KIcon(KIcons.user, size: 24, color: KColors.forest),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}

class _Badged extends StatelessWidget {
  const _Badged({required this.count, required this.child});
  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return child;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(right: -10, top: -6, child: KCountBadge(count)),
      ],
    );
  }
}
