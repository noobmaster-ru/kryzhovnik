import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/theme/typography.dart';
import '../../../../core/api/api_exception.dart';
import '../../../../core/utils/price_format.dart';
import '../../../../core/widgets/k_badge.dart';
import '../../../../core/widgets/k_button.dart';
import '../../../../core/widgets/k_icons.dart';
import '../../../../core/widgets/orig_mark.dart';
import '../../../../core/widgets/stock_line.dart';
import '../../../cart/application/cart_providers.dart';
import '../../../favorites/application/favorites_providers.dart';
import '../../data/catalog_models.dart';

/// Карточка товара 1:1 с сайтом (`article.card`).
/// Тап по карточке → страница товара; сердце — избранное; «+» — в корзину.
class ProductCard extends ConsumerWidget {
  const ProductCard({super.key, required this.item, this.width});

  final Variation item;

  /// Для горизонтальных лент; в гриде — null (растягивается).
  final double? width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = Material(
      color: KColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(KRadii.rl),
        side: const BorderSide(color: KColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/product/${item.productId}', extra: item),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Thumb(item: item),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (item.category.isEmpty ? 'Каталог' : item.category).toUpperCase(),
                      style: KText.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text.rich(
                      TextSpan(
                        text: '${item.title} ',
                        children: const [
                          WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: OrigMark(fontSize: 9.5)),
                        ],
                      ),
                      style: KText.cardTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.description.isEmpty
                          ? 'Качественный товар от проверенного производителя.'
                          : item.description,
                      style: KText.cardDesc,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    const StockLine(),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(formatPrice(item.price), style: KText.priceCard),
                              const SizedBox(height: 3),
                              Text('за упаковку', style: KText.unit),
                            ],
                          ),
                        ),
                        _AddButton(item: item),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return width == null ? card : SizedBox(width: width, child: card);
  }
}

class _Thumb extends ConsumerWidget {
  const _Thumb({required this.item});
  final Variation item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = item.imageUrl;
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: KColors.thumb,
            child: url == null
                ? const _Placeholder()
                : CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    memCacheWidth: 600,
                    fadeInDuration: const Duration(milliseconds: 200),
                    placeholder: (_, __) => const SizedBox.shrink(),
                    errorWidget: (_, __, ___) => const _Placeholder(),
                  ),
          ),
          Positioned(
            left: 10,
            top: 10,
            child: Row(
              children: [
                if (item.isWholesale) ...[
                  const KBadge('Опт', kind: KBadgeKind.sale),
                  const SizedBox(width: 6),
                ],
                const KBadge('Хит'),
              ],
            ),
          ),
          Positioned(
            right: 6,
            top: 6,
            child: _FavButton(item: item),
          ),
        ],
      ),
    );
  }
}

/// Иллюстрация-заглушка (крыжовник) — как svg.ill на сайте.
class _Placeholder extends StatelessWidget {
  const _Placeholder();
  @override
  Widget build(BuildContext context) => const Center(
        child: FractionallySizedBox(
          widthFactor: 0.45,
          child: Image(image: AssetImage('assets/images/logo_small.png'), fit: BoxFit.contain),
        ),
      );
}

class _FavButton extends ConsumerWidget {
  const _FavButton({required this.item});
  final Variation item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(isFavoriteProvider(item.id));
    // Визуально 34×34 (как на сайте), touch-зона 44×44.
    return Semantics(
      button: true,
      label: active ? 'Убрать из избранного' : 'В избранное',
      child: SizedBox(
        width: 44,
        height: 44,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(9),
            onTap: () async {
              try {
                final nowActive = await ref.read(favoritesProvider.notifier).toggle(item);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(nowActive ? 'Добавлено в избранное' : 'Убрано из избранного'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
              } on ApiException catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.userMessage)));
              }
            },
            child: Center(
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xDBFBF9F4),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Center(
                  child: KIcon(
                    active ? KIcons.heartFilled : KIcons.heart,
                    size: 18,
                    color: active ? KColors.clay : KColors.muted,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddButton extends ConsumerStatefulWidget {
  const _AddButton({required this.item});
  final Variation item;

  @override
  ConsumerState<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends ConsumerState<_AddButton> {
  bool _busy = false;

  Future<void> _add() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(cartProvider.notifier).add(widget.item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Добавлено в корзину'),
            action: SnackBarAction(
              label: 'Корзина',
              textColor: KColors.sage,
              onPressed: () => context.go('/cart'),
            ),
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.userMessage)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inCart = ref.watch(cartQtyProvider(widget.item.id));
    return Stack(
      clipBehavior: Clip.none,
      children: [
        KIconButton(
          size: 44,
          onPressed: _busy ? null : _add,
          semanticLabel: 'В корзину',
          background: inCart > 0 ? KColors.selectedBg : KColors.paper2,
          border: BorderSide(color: inCart > 0 ? KColors.forest : KColors.line2),
          icon: _busy
              ? const SizedBox(
                  width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const KIcon(KIcons.plus, size: 20, color: KColors.forest),
        ),
        if (inCart > 0) Positioned(right: -4, top: -4, child: KCountBadge(inCart)),
      ],
    );
  }
}
