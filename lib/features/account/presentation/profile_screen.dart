import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/k_button.dart';
import '../../../core/widgets/k_icons.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/auth_repository.dart';
import '../../cart/application/cart_providers.dart';
import '../../favorites/application/favorites_providers.dart';
import '../data/orders_repository.dart';

/// Профиль: гость → Войти/Регистрация; пользователь → карточка, статистика, «Мои заказы», выход.
/// Плюс ссылки: Советы агронома, Контакты, Чат, Политика, Оферта.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authProvider);
    return Scaffold(
      backgroundColor: KColors.bg,
      appBar: AppBar(title: const Text('Профиль')),
      body: RefreshIndicator.adaptive(
        onRefresh: () => ref.read(authProvider.notifier).refresh(),
        child: AsyncView<Me>(
          value: me,
          onRetry: () => ref.invalidate(authProvider),
          data: (m) => ListView(
            padding: const EdgeInsets.all(KSpace.page),
            children: [
              if (m.authenticated) _UserCard(me: m) else const _GuestCard(),
              const SizedBox(height: 16),
              _Section(
                children: [
                  if (m.authenticated)
                    _Tile(
                        icon: KIcons.orders,
                        title: 'Мои заказы',
                        onTap: () => context.go('/account/orders')),
                  _Tile(
                      icon: KIcons.chat,
                      title: 'Чат с консультантом',
                      subtitle: 'бот 24/7 · оператор 9:00–20:00',
                      onTap: () => context.push('/chat')),
                  _Tile(
                      icon: KIcons.leaf,
                      title: 'Советы агронома',
                      onTap: () => context.push('/blog')),
                  _Tile(
                      icon: KIcons.pin,
                      title: 'Контакты и доставка',
                      onTap: () => context.push('/contacts')),
                ],
              ),
              const SizedBox(height: 16),
              _Section(
                children: [
                  _Tile(
                      icon: KIcons.doc,
                      title: 'Политика конфиденциальности',
                      onTap: () => context.push('/privacy')),
                  _Tile(
                      icon: KIcons.doc,
                      title: 'Публичная оферта',
                      onTap: () => context.push('/offer')),
                ],
              ),
              if (m.authenticated) ...[
                const SizedBox(height: 20),
                KButton(
                  label: 'Выйти',
                  kind: KButtonKind.clay,
                  icon: const KIcon(KIcons.logout, size: 18, color: Colors.white),
                  expanded: true,
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog.adaptive(
                        title: const Text('Выйти из аккаунта?'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Отмена')),
                          TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Выйти')),
                        ],
                      ),
                    );
                    if (ok == true) await ref.read(authProvider.notifier).logout();
                  },
                ),
              ],
              const SizedBox(height: 24),
              Center(
                  child: Text('Крыжовник · версия 1.0.0',
                      style: KText.inter(11.5, color: KColors.muted))),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuestCard extends StatelessWidget {
  const _GuestCard();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: KColors.paper,
        borderRadius: BorderRadius.circular(KRadii.rl),
        border: Border.all(color: KColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Войдите в аккаунт', style: KText.h3),
          const SizedBox(height: 6),
          Text('История заказов, быстрое оформление и отзывы на товары.', style: KText.muted),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: KButton(label: 'Войти', onPressed: () => context.push('/login'))),
              const SizedBox(width: 10),
              Expanded(
                  child: KButton(
                      label: 'Регистрация',
                      kind: KButtonKind.ghost,
                      onPressed: () => context.push('/register'))),
            ],
          ),
        ],
      ),
    );
  }
}

class _UserCard extends ConsumerWidget {
  const _UserCard({required this.me});
  final Me me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider).valueOrNull?.length;
    final favs = ref.watch(favoritesCountProvider);
    final cart = ref.watch(cartCountProvider);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: KColors.paper,
        borderRadius: BorderRadius.circular(KRadii.rl),
        border: Border.all(color: KColors.line),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [KColors.forest, KColors.forestLight]),
            ),
            alignment: Alignment.center,
            child: Text(me.initials,
                style: KText.inter(28, weight: FontWeight.w700, color: Colors.white)),
          ),
          const SizedBox(height: 12),
          Text(me.fio.isEmpty ? 'Покупатель' : me.fio,
              style: KText.inter(19, weight: FontWeight.w700), textAlign: TextAlign.center),
          if (me.email.isNotEmpty) Text(me.email, style: KText.small),
          if (me.phone.isNotEmpty) Text(me.phone, style: KText.small),
          const SizedBox(height: 16),
          Row(
            children: [
              _Stat(
                  value: orders?.toString() ?? '…',
                  label: 'заказов',
                  onTap: () => context.go('/account/orders')),
              const SizedBox(width: 8),
              _Stat(value: '$favs', label: 'в избранном', onTap: () => context.go('/favorites')),
              const SizedBox(width: 8),
              _Stat(value: '$cart', label: 'в корзине', onTap: () => context.go('/cart')),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.onTap});
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Material(
          color: KColors.paper2,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), side: const BorderSide(color: KColors.line)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Column(
                children: [
                  Text(value,
                      style: KText.inter(20,
                          weight: FontWeight.w700, color: KColors.forest, height: 1.1)),
                  Text(label, style: KText.inter(11, color: KColors.muted)),
                ],
              ),
            ),
          ),
        ),
      );
}

class _Section extends StatelessWidget {
  const _Section({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: KColors.paper,
          borderRadius: BorderRadius.circular(KRadii.r),
          border: Border.all(color: KColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const Divider(indent: 56),
              children[i],
            ],
          ],
        ),
      );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, this.subtitle, required this.onTap});
  final String icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        minTileHeight: 56,
        leading: Container(
          width: 36,
          height: 36,
          decoration:
              BoxDecoration(color: KColors.selectedBg, borderRadius: BorderRadius.circular(10)),
          child: Center(child: KIcon(icon, size: 20, color: KColors.forest)),
        ),
        title: Text(title, style: KText.inter(14.5, weight: FontWeight.w600)),
        subtitle: subtitle == null ? null : Text(subtitle!, style: KText.small),
        trailing: const KIcon(KIcons.chevronRight, size: 18, color: KColors.muted),
      );
}
