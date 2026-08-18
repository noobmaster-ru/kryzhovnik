import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/utils/plural.dart';
import '../../../core/utils/price_format.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/k_button.dart';
import '../../../core/widgets/k_icons.dart';
import '../../../core/widgets/qty_stepper.dart';
import '../../../core/widgets/skeletons.dart';
import '../application/cart_providers.dart';
import '../data/cart_models.dart';

/// Корзина: строки товаров (степпер, удалить), итог, sticky «Оформить заказ →».
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  void _err(ScaffoldMessengerState messenger, Object e) {
    final msg = e is ApiException ? e.userMessage : 'Не удалось обновить корзину';
    messenger.showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final notifier = ref.read(cartProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    return Scaffold(
      backgroundColor: KColors.bg,
      appBar: AppBar(title: const Text('Корзина')),
      body: RefreshIndicator.adaptive(
        onRefresh: () => notifier.refresh(),
        child: AsyncView<Cart>(
          value: cart,
          onRetry: () => ref.invalidate(cartProvider),
          loading: ListView.separated(
            padding: const EdgeInsets.all(KSpace.page),
            itemCount: 3,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, __) => const Skeleton(height: 84, radius: 14),
          ),
          data: (c) {
            if (c.isEmpty) {
              return ListView(
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.6,
                    child: EmptyView(
                      title: 'Корзина пуста',
                      subtitle: 'Добавьте товары из каталога — семена, грунты, удобрения',
                      actionLabel: 'В каталог →',
                      onAction: () => context.go('/catalog'),
                    ),
                  ),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(KSpace.page, KSpace.page, KSpace.page, 24),
              itemCount: c.items.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                if (i == c.items.length) return _Summary(cart: c);
                final item = c.items[i];
                return Dismissible(
                  key: ValueKey(item.variationId),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                        color: KColors.clay, borderRadius: BorderRadius.circular(KRadii.r)),
                    child: const KIcon(KIcons.close, size: 22, color: Colors.white),
                  ),
                  onDismissed: (_) => notifier
                      .remove(item.variationId)
                      .catchError((Object e) => _err(messenger, e)),
                  child: _CartRow(
                    item: item,
                    onQty: (q) => notifier
                        .setQty(item.variationId, q)
                        .catchError((Object e) => _err(messenger, e)),
                    onRemove: () => notifier
                        .remove(item.variationId)
                        .catchError((Object e) => _err(messenger, e)),
                  ),
                );
              },
            );
          },
        ),
      ),
      bottomNavigationBar: cart.valueOrNull == null || cart.requireValue.isEmpty
          ? null
          : Container(
              padding: EdgeInsets.fromLTRB(
                  KSpace.page, 10, KSpace.page, 10 + MediaQuery.paddingOf(context).bottom),
              decoration: const BoxDecoration(
                color: KColors.paper,
                border: Border(top: BorderSide(color: KColors.line)),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Итого', style: KText.small),
                      Text(formatPrice(cart.requireValue.subtotal),
                          style: KText.priceBig.copyWith(fontSize: 22)),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: KButton(
                      label: 'Оформить заказ',
                      trailing: const KIcon(KIcons.arrowRight, size: 16, color: Colors.white),
                      onPressed: () => context.push('/checkout'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({required this.item, required this.onQty, required this.onRemove});
  final CartItem item;
  final ValueChanged<int> onQty;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: KColors.paper,
        borderRadius: BorderRadius.circular(KRadii.r),
        border: Border.all(color: KColors.line),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => context.push('/product/${item.productId}'),
                child: Container(
                  width: 64,
                  height: 64,
                  decoration:
                      BoxDecoration(color: KColors.thumb, borderRadius: BorderRadius.circular(10)),
                  clipBehavior: Clip.antiAlias,
                  child: item.imageUrl == null
                      ? null
                      : CachedNetworkImage(
                          imageUrl: item.imageUrl!, fit: BoxFit.cover, memCacheWidth: 200),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => context.push('/product/${item.productId}'),
                      child: Text(item.title,
                          style: KText.inter(14, weight: FontWeight.w600, height: 1.3),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ),
                    const SizedBox(height: 4),
                    Text('${formatPrice(item.price)} за упаковку', style: KText.small),
                  ],
                ),
              ),
              KIconButton(
                size: 40,
                background: KColors.paper,
                icon: const KIcon(KIcons.close, size: 16, color: KColors.muted),
                semanticLabel: 'Удалить из корзины',
                onPressed: onRemove,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              QtyStepper(value: item.qty, onChanged: onQty, compact: true),
              const Spacer(),
              Text(formatPrice(item.total), style: KText.inter(16, weight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.cart});
  final Cart cart;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: KColors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KColors.line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text('Товары, ${countWithNoun(cart.count, 'шт', 'шт', 'шт')}', style: KText.muted),
              const Spacer(),
              Text(formatPrice(cart.subtotal), style: KText.muted),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('Доставка СДЭК', style: KText.muted),
              const Spacer(),
              Text('рассчитывается при оформлении', style: KText.inter(12, color: KColors.muted)),
            ],
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider()),
          Row(
            children: [
              Text('Итого', style: KText.inter(18, weight: FontWeight.w800)),
              const Spacer(),
              Text(formatPrice(cart.subtotal), style: KText.inter(18, weight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );
  }
}
