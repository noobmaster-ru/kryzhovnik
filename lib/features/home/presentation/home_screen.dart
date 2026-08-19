import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/k_chip.dart';
import '../../../core/widgets/k_icons.dart';
import '../../../core/widgets/k_search_bar.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/skeletons.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/data/catalog_models.dart';
import '../../catalog/presentation/widgets/product_card.dart';
import '../../catalog/presentation/widgets/product_grid_delegate.dart';
import 'widgets/hero_cards.dart';
import 'widgets/site_header.dart';
import 'widgets/trust_row.dart';

/// Главная = главная сайта: шапка + поиск, hero-плитки, преимущества, категории, «Хиты сезона».
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _submitSearch(String q) {
    final t = q.trim();
    context
        .go(t.isEmpty ? '/catalog' : Uri(path: '/catalog', queryParameters: {'q': t}).toString());
    _search.clear();
  }

  Future<void> _refresh() async {
    ref.invalidate(categoriesProvider);
    await ref.read(catalogListProvider(const CatalogQuery()).notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    const hitsQuery = CatalogQuery();
    final hits = ref.watch(catalogListProvider(hitsQuery));
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: KColors.bg,
      body: RefreshIndicator.adaptive(
        onRefresh: _refresh,
        edgeOffset: 120,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: SiteHeader(
                child: KSearchBar(
                  controller: _search,
                  hint: 'Поиск по 2 000+ товаров — семена, удобрения…',
                  showButton: false,
                  onSubmitted: _submitSearch,
                ),
              ),
            ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(KSpace.page, 16, KSpace.page, 0),
              sliver: SliverToBoxAdapter(child: HeroCards()),
            ),
            const SliverPadding(
              padding: EdgeInsets.only(top: 24, bottom: 8),
              sliver: SliverToBoxAdapter(child: TrustRow()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(KSpace.page, 8, KSpace.page, 0),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Каталог',
                  subtitle: 'Более 2 000 товаров для сада и дачи',
                  actionLabel: 'Все',
                  onAction: () => context.go('/catalog'),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 64,
                child: categories.when(
                  data: (list) {
                    final sorted = [...list.where((c) => c.count > 0)]
                      ..sort((a, b) => b.count.compareTo(a.count));
                    return ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(KSpace.page, 12, KSpace.page, 12),
                      itemCount: sorted.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) => KChip(
                        label: sorted[i].name,
                        count: sorted[i].count,
                        onTap: () => context.go('/catalog?cat=${sorted[i].id}'),
                      ),
                    );
                  },
                  loading: () => ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(KSpace.page, 12, KSpace.page, 12),
                    itemCount: 6,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, __) => const Skeleton(width: 110, height: 40, radius: 20),
                  ),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(KSpace.page, 28, KSpace.page, 12),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Хиты сезона',
                  subtitle: 'Что чаще всего заказывают этой весной',
                  actionLabel: 'Все',
                  onAction: () => context.go('/catalog'),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: KSpace.page),
              sliver: hits.when(
                skipLoadingOnRefresh: true,
                data: (s) => _grid(s.items.take(8).map((v) => ProductCard(item: v)).toList()),
                loading: () => _grid(List.generate(4, (_) => const ProductCardSkeleton())),
                error: (e, _) => SliverToBoxAdapter(
                  child: ErrorView(error: e, onRetry: _refresh),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(KSpace.page, 28, KSpace.page, 28),
              sliver: SliverToBoxAdapter(child: _FooterCard(onChat: () => context.push('/chat'))),
            ),
          ],
        ),
      ),
    );
  }

  static SliverGrid _grid(List<Widget> children) => SliverGrid(
        gridDelegate: const ProductGridDelegate(),
        delegate: SliverChildListDelegate.fixed(children),
      );
}

/// Блок «Написать в чат» + контакты (футер сайта, компактно).
class _FooterCard extends StatelessWidget {
  const _FooterCard({required this.onChat});
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: KColors.forest,
        borderRadius: BorderRadius.circular(KRadii.rl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Крыжовник', style: KText.serif(20, weight: FontWeight.w600, color: Colors.white)),
          const SizedBox(height: 6),
          Text(
            'Интернет-магазин для сада, огорода и дачи. Более 2 000 товаров от проверенных российских производителей с доставкой по всей стране.',
            style: KText.inter(13, color: KColors.footerText, height: 1.45),
          ),
          const SizedBox(height: 16),
          Material(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(KRadii.btn),
            child: InkWell(
              onTap: onChat,
              borderRadius: BorderRadius.circular(KRadii.btn),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    const KIcon(KIcons.chat, size: 20, color: Colors.white),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Написать в чат →',
                              style: KText.inter(14,
                                  weight: FontWeight.w700, color: Colors.white, height: 1.2)),
                          const SizedBox(height: 2),
                          Text('Чат-бот 24/7, оператор 9:00–20:00',
                              style: KText.inter(12, color: KColors.footerText, height: 1.2)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _link(context, 'Контакты', '/contacts'),
              _link(context, 'Советы агронома', '/blog'),
              _link(context, 'Политика конфиденциальности', '/privacy'),
              _link(context, 'Публичная оферта', '/offer'),
            ],
          ),
          const SizedBox(height: 12),
          Text('© 2026 «Крыжовник» — товары для сада и огорода',
              style: KText.inter(11.5, color: KColors.footerText)),
        ],
      ),
    );
  }

  Widget _link(BuildContext context, String label, String path) => InkWell(
        onTap: () => context.push(path),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(label, style: KText.inter(13, weight: FontWeight.w600, color: Colors.white)),
        ),
      );
}
