import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/utils/plural.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/k_icons.dart';
import '../../../core/widgets/skeletons.dart';
import '../../catalog/presentation/widgets/product_card.dart';
import '../../catalog/presentation/widgets/product_grid_delegate.dart';
import '../application/favorites_providers.dart';
import '../data/favorites_repository.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favs = ref.watch(favoritesProvider);
    return Scaffold(
      backgroundColor: KColors.bg,
      appBar: AppBar(
        title: const Text('Избранное'),
        actions: [
          if ((favs.valueOrNull?.count ?? 0) > 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  countWithNoun(favs.requireValue.count, 'товар', 'товара', 'товаров'),
                  style: KText.inter(12.5, color: KColors.navText),
                ),
              ),
            ),
        ],
      ),
      body: RefreshIndicator.adaptive(
        onRefresh: () => ref.read(favoritesProvider.notifier).refresh(),
        child: AsyncView<FavoritesData>(
          value: favs,
          onRetry: () => ref.invalidate(favoritesProvider),
          loading: GridView.builder(
            padding: const EdgeInsets.all(KSpace.page),
            gridDelegate: _delegate,
            itemCount: 4,
            itemBuilder: (_, __) => const ProductCardSkeleton(),
          ),
          data: (d) {
            if (d.items.isEmpty) {
              return ListView(
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.6,
                    child: EmptyView(
                      title: 'В избранном пока пусто',
                      subtitle: 'Нажимайте ♥ на карточках товаров — они появятся здесь',
                      icon: KIcons.heart,
                      actionLabel: 'В каталог',
                      onAction: () => context.go('/catalog'),
                    ),
                  ),
                ],
              );
            }
            return GridView.builder(
              padding: const EdgeInsets.all(KSpace.page),
              gridDelegate: _delegate,
              itemCount: d.items.length,
              itemBuilder: (_, i) => ProductCard(key: ValueKey(d.items[i].id), item: d.items[i]),
            );
          },
        ),
      ),
    );
  }

  static const _delegate = ProductGridDelegate();
}
