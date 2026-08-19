import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/utils/price_format.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/k_badge.dart';
import '../../../core/widgets/k_button.dart';
import '../../../core/widgets/k_icons.dart';
import '../../../core/widgets/orig_mark.dart';
import '../../../core/widgets/qty_stepper.dart';
import '../../../core/widgets/skeletons.dart';
import '../../../core/widgets/stock_line.dart';
import '../../cart/application/cart_providers.dart';
import '../../catalog/data/catalog_models.dart';
import '../../catalog/presentation/widgets/product_card.dart';
import '../../catalog/presentation/widgets/product_grid_delegate.dart';
import '../../favorites/application/favorites_providers.dart';
import '../application/product_providers.dart';
import '../data/product_models.dart';
import 'widgets/reviews_section.dart';

/// Страница товара: галерея, инфо, варианты, описание, преимущества, отзывы, «С этим покупают».
/// Нижняя закреплённая панель: цена · степпер · «В корзину» · сердце (зона большого пальца).
class ProductScreen extends ConsumerStatefulWidget {
  const ProductScreen({super.key, required this.productId, this.preview});
  final int productId;
  final Variation? preview;

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  int _variationIndex = 0;
  int _qty = 1;
  bool _adding = false;

  Future<void> _addToCart(Variation v) async {
    if (_adding) return;
    setState(() => _adding = true);
    try {
      await ref.read(cartProvider.notifier).add(v.id, qty: _qty);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Добавлено в корзину · $_qty шт'),
            action: SnackBarAction(
                label: 'Корзина', textColor: KColors.sage, onPressed: () => context.go('/cart')),
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.userMessage)));
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = ref.watch(productProvider(widget.productId));
    return Scaffold(
      backgroundColor: KColors.bg,
      appBar: AppBar(
        title: Text(product.valueOrNull?.category ?? widget.preview?.category ?? 'Товар'),
        leading:
            BackButton(onPressed: () => context.canPop() ? context.pop() : context.go('/catalog')),
      ),
      body: AsyncView<Product>(
        value: product,
        onRetry: () => ref.invalidate(productProvider(widget.productId)),
        loading: _ProductSkeleton(preview: widget.preview),
        data: (p) {
          if (p.variations.isEmpty) {
            return const EmptyView(title: 'Товар недоступен', subtitle: 'Нет доступных вариантов');
          }
          final idx = _variationIndex.clamp(0, p.variations.length - 1);
          final v = p.variations[idx];
          return _ProductBody(
            product: p,
            variation: v,
            variationIndex: idx,
            onVariation: (i) => setState(() => _variationIndex = i),
          );
        },
      ),
      bottomNavigationBar: product.valueOrNull == null || product.requireValue.variations.isEmpty
          ? null
          : _BuyBar(
              variation: product.requireValue
                  .variations[_variationIndex.clamp(0, product.requireValue.variations.length - 1)],
              qty: _qty,
              adding: _adding,
              onQty: (q) => setState(() => _qty = q),
              onAdd: _addToCart,
            ),
    );
  }
}

class _ProductBody extends StatelessWidget {
  const _ProductBody({
    required this.product,
    required this.variation,
    required this.variationIndex,
    required this.onVariation,
  });
  final Product product;
  final Variation variation;
  final int variationIndex;
  final ValueChanged<int> onVariation;

  @override
  Widget build(BuildContext context) {
    final v = variation;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _Gallery(key: ValueKey(v.id), variation: v),
        Padding(
          padding: const EdgeInsets.fromLTRB(KSpace.page, 16, KSpace.page, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${product.category.isEmpty ? 'Каталог' : product.category}  ·  арт. ${v.article.isEmpty ? v.id : v.article}'
                    .toUpperCase(),
                style: KText.inter(11,
                    color: KColors.muted, weight: FontWeight.w600, letterSpacing: 0.8),
              ),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(
                  text: '${v.model.isEmpty ? product.name : '${product.name} · ${v.model}'} ',
                  children: const [
                    WidgetSpan(
                        alignment: PlaceholderAlignment.middle, child: OrigMark(fontSize: 11))
                  ],
                ),
                style: KText.serif(22, weight: FontWeight.w600, height: 1.15),
              ),
              const SizedBox(height: 10),
              const StockLine(text: 'В наличии'),
              const SizedBox(height: 14),
              _Specs(variation: v),
              const SizedBox(height: 14),
              _Description(text: product.description),
              if (product.variations.length > 1) ...[
                const SizedBox(height: 18),
                Text('Варианты', style: KText.inter(14, weight: FontWeight.w700)),
                const SizedBox(height: 8),
                for (var i = 0; i < product.variations.length; i++)
                  _VariantRow(
                    label: product.variations[i].model.isNotEmpty
                        ? product.variations[i].model
                        : (product.variations[i].color.isNotEmpty
                            ? product.variations[i].color
                            : 'Вариант ${i + 1}'),
                    price: product.variations[i].price,
                    selected: i == variationIndex,
                    onTap: () => onVariation(i),
                  ),
              ],
              const SizedBox(height: 18),
              const _Perks(),
              const SizedBox(height: 24),
              ReviewsSection(productId: product.id),
            ],
          ),
        ),
        if (product.crossSell.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(KSpace.page, 28, KSpace.page, 12),
            child: Text('С этим покупают', style: KText.h2),
          ),
          SizedBox(
            height: productCardHeight(200),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: KSpace.page),
              itemCount: product.crossSell.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => ProductCard(item: product.crossSell[i], width: 200),
            ),
          ),
        ],
      ],
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({super.key, required this.variation});
  final Variation variation;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.variation.imageUrls.isNotEmpty
        ? widget.variation.imageUrls
        : [if (widget.variation.imageUrl != null) widget.variation.imageUrl!];
    return Column(
      children: [
        Stack(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ColoredBox(
                color: KColors.thumb,
                child: images.isEmpty
                    ? const Center(
                        child: FractionallySizedBox(
                            widthFactor: 0.4,
                            child: Image(image: AssetImage('assets/images/logo_small.png'))))
                    : PageView.builder(
                        controller: _controller,
                        itemCount: images.length,
                        onPageChanged: (i) => setState(() => _index = i),
                        itemBuilder: (_, i) => Semantics(
                          image: true,
                          label: 'Фото ${i + 1} из ${images.length}',
                          child: CachedNetworkImage(
                            imageUrl: images[i],
                            fit: BoxFit.contain,
                            memCacheWidth: 1200,
                            placeholder: (_, __) => const SizedBox.shrink(),
                            errorWidget: (_, __, ___) => const Icon(
                                Icons.image_not_supported_outlined,
                                color: KColors.muted),
                          ),
                        ),
                      ),
              ),
            ),
            Positioned(
              left: 14,
              top: 14,
              child: Row(
                children: [
                  if (widget.variation.isWholesale) ...[
                    const KBadge('Опт', kind: KBadgeKind.sale),
                    const SizedBox(width: 6)
                  ],
                  const KBadge('Хит продаж'),
                ],
              ),
            ),
            if (images.length > 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: 12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < images.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _index ? 18 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color:
                              i == _index ? KColors.forest : KColors.forest.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
        if (images.length > 1)
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(KSpace.page, 12, KSpace.page, 0),
              itemCount: images.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => _controller.animateToPage(i,
                    duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: KColors.thumb,
                    borderRadius: BorderRadius.circular(11),
                    border:
                        Border.all(color: i == _index ? KColors.forest : KColors.line, width: 1.5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: CachedNetworkImage(
                      imageUrl: images[i], fit: BoxFit.contain, memCacheWidth: 200),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Specs extends StatelessWidget {
  const _Specs({required this.variation});
  final Variation variation;

  @override
  Widget build(BuildContext context) {
    final v = variation;
    final rows = <Widget>[
      if (v.brand.isNotEmpty)
        _specRow(
          'Бренд',
          v.brand,
          onTap: () =>
              context.go(Uri(path: '/catalog', queryParameters: {'brand': v.brand}).toString()),
        ),
      if (v.volume.isNotEmpty) _specRow('Объём', '${v.volume} л'),
      if (v.article.isNotEmpty) _specRow('Артикул', v.article),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        color: KColors.paper,
        borderRadius: BorderRadius.circular(KRadii.r),
        border: Border.all(color: KColors.line),
      ),
      child: Column(children: rows),
    );
  }

  Widget _specRow(String k, String v, {VoidCallback? onTap}) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Text(k, style: KText.small),
              const Spacer(),
              Text(v,
                  style: KText.inter(13.5,
                      weight: FontWeight.w600,
                      color: onTap != null ? KColors.forest : KColors.ink)),
              if (onTap != null) ...[
                const SizedBox(width: 4),
                const KIcon(KIcons.arrowRight, size: 14, color: KColors.forest)
              ],
            ],
          ),
        ),
      );
}

class _Description extends StatefulWidget {
  const _Description({required this.text});
  final String text;

  @override
  State<_Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<_Description> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final text =
        widget.text.isEmpty ? 'Качественный товар от проверенного производителя.' : widget.text;
    final long = text.length > 320;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: KText.inter(14, height: 1.55),
          maxLines: _expanded || !long ? null : 6,
          overflow: _expanded || !long ? null : TextOverflow.ellipsis,
        ),
        if (long)
          TextButton(
            onPressed: () => setState(() => _expanded = !_expanded),
            style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
            child: Text(_expanded ? 'Свернуть' : 'Читать полностью'),
          ),
      ],
    );
  }
}

class _VariantRow extends StatelessWidget {
  const _VariantRow(
      {required this.label, required this.price, required this.selected, required this.onTap});
  final String label;
  final double price;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? KColors.selectedBg : KColors.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? KColors.forest : KColors.line, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: selected ? KColors.forest : KColors.line2, width: 2),
                  ),
                  child: selected
                      ? Center(
                          child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                  color: KColors.forest, shape: BoxShape.circle)))
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(label, style: KText.inter(14, weight: FontWeight.w600))),
                Text(formatPrice(price), style: KText.inter(14, weight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Perks extends StatelessWidget {
  const _Perks();
  static const _items = [
    (KIcons.truck, 'Доставка СДЭК', '2–5 дней по России'),
    (KIcons.exchange, 'Обмен 14 дней', 'если сорт не подошёл'),
    (KIcons.sprout, 'Всхожесть 96%', 'лабораторно проверено'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: KColors.paper,
        borderRadius: BorderRadius.circular(KRadii.r),
        border: Border.all(color: KColors.line),
      ),
      child: Column(
        children: [
          for (final (icon, t, s) in _items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                        color: KColors.selectedBg, borderRadius: BorderRadius.circular(10)),
                    child: Center(child: KIcon(icon, size: 20, color: KColors.forest)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t, style: KText.inter(13.5, weight: FontWeight.w700, height: 1.2)),
                        Text(s, style: KText.small),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _BuyBar extends ConsumerWidget {
  const _BuyBar({
    required this.variation,
    required this.qty,
    required this.adding,
    required this.onQty,
    required this.onAdd,
  });
  final Variation variation;
  final int qty;
  final bool adding;
  final ValueChanged<int> onQty;
  final Future<void> Function(Variation) onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fav = ref.watch(isFavoriteProvider(variation.id));
    return Container(
      padding: EdgeInsets.fromLTRB(
          KSpace.page, 10, KSpace.page, 10 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: KColors.paper,
        border: Border(top: BorderSide(color: KColors.line)),
        boxShadow: KShadows.sm,
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(formatPrice(variation.price * qty),
                  style: KText.priceBig.copyWith(fontSize: 22)),
              if (qty > 1) Text('${formatPrice(variation.price)} × $qty', style: KText.unit),
            ],
          ),
          const SizedBox(width: 12),
          QtyStepper(value: qty, onChanged: onQty, compact: true),
          const SizedBox(width: 10),
          Expanded(
            child: KButton(
              label: 'В корзину',
              loading: adding,
              onPressed: () => onAdd(variation),
            ),
          ),
          const SizedBox(width: 8),
          KIconButton(
            size: KSpace.touch,
            semanticLabel: fav ? 'Убрать из избранного' : 'В избранное',
            background: fav ? KColors.selectedBg : KColors.paper2,
            border: BorderSide(color: fav ? KColors.forest : KColors.line2),
            icon: KIcon(fav ? KIcons.heartFilled : KIcons.heart,
                size: 20, color: fav ? KColors.clay : KColors.muted),
            onPressed: () async {
              try {
                await ref.read(favoritesProvider.notifier).toggle(variation);
              } on ApiException catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.userMessage)));
              }
            },
          ),
        ],
      ),
    );
  }
}

class _ProductSkeleton extends StatelessWidget {
  const _ProductSkeleton({this.preview});
  final Variation? preview;

  @override
  Widget build(BuildContext context) {
    final url = preview?.imageUrl;
    return ListView(
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: ColoredBox(
            color: KColors.thumb,
            child: url == null
                ? null
                : CachedNetworkImage(imageUrl: url, fit: BoxFit.contain, memCacheWidth: 1200),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(KSpace.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Skeleton(width: 120, height: 10),
              const SizedBox(height: 12),
              if (preview != null)
                Text(preview!.title, style: KText.serif(22, weight: FontWeight.w600, height: 1.15))
              else ...[
                const Skeleton(height: 20),
                const SizedBox(height: 8),
                const Skeleton(width: 200, height: 20),
              ],
              const SizedBox(height: 16),
              const Skeleton(width: 90, height: 10),
              const SizedBox(height: 20),
              const Skeleton(height: 90, radius: 14),
              const SizedBox(height: 16),
              const Skeleton(height: 12),
              const SizedBox(height: 6),
              const Skeleton(height: 12),
              const SizedBox(height: 6),
              const Skeleton(width: 220, height: 12),
            ],
          ),
        ),
      ],
    );
  }
}
