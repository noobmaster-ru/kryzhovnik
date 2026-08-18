import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/utils/plural.dart';
import '../../../core/utils/price_format.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/k_icons.dart';
import '../../../core/widgets/skeletons.dart';
import '../../auth/application/auth_providers.dart';
import '../data/orders_repository.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authed = ref.watch(isAuthenticatedProvider);
    final orders = ref.watch(ordersProvider);
    return Scaffold(
      backgroundColor: KColors.bg,
      appBar: AppBar(title: const Text('Мои заказы')),
      body: !authed
          ? EmptyView(
              title: 'Войдите, чтобы увидеть заказы',
              icon: KIcons.user,
              actionLabel: 'Войти',
              onAction: () => context.push('/login'),
            )
          : RefreshIndicator.adaptive(
              onRefresh: () async => ref.refresh(ordersProvider.future),
              child: AsyncView<List<OrderSummary>>(
                value: orders,
                onRetry: () => ref.invalidate(ordersProvider),
                loading: ListView.separated(
                  padding: const EdgeInsets.all(KSpace.page),
                  itemCount: 4,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, __) => const Skeleton(height: 72, radius: 14),
                ),
                data: (list) {
                  if (list.isEmpty) {
                    return ListView(
                      children: [
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * 0.6,
                          child: EmptyView(
                            title: 'Заказов пока нет',
                            icon: KIcons.orders,
                            actionLabel: 'Перейти в каталог',
                            onAction: () => context.go('/catalog'),
                          ),
                        ),
                      ],
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(KSpace.page),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _OrderTile(order: list[i]),
                  );
                },
              ),
            ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});
  final OrderSummary order;

  Color get _statusColor => switch (order.status) {
        'new' || 'pending' => KColors.amber,
        'paid' || 'done' || 'completed' || 'delivered' => KColors.forest,
        'cancelled' || 'canceled' => KColors.clay,
        _ => KColors.muted,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KColors.paper,
        borderRadius: BorderRadius.circular(KRadii.r),
        border: Border.all(color: KColors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Заказ №${order.id}', style: KText.inter(14.5, weight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text('${order.date} · ${countWithNoun(order.count, 'товар', 'товара', 'товаров')}',
                    style: KText.small),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: _statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(order.statusDisplay,
                      style: KText.inter(11.5,
                          weight: FontWeight.w700, color: _statusColor, height: 1.2)),
                ),
              ],
            ),
          ),
          Text(formatPrice(order.total), style: KText.inter(16, weight: FontWeight.w800)),
        ],
      ),
    );
  }
}
