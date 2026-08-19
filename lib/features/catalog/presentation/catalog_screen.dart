import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/utils/plural.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/k_chip.dart';
import '../../../core/widgets/k_icons.dart';
import '../../../core/widgets/k_search_bar.dart';
import '../../../core/widgets/skeletons.dart';
import '../application/catalog_providers.dart';
import '../data/catalog_models.dart';
import 'filters_sheet.dart';
import 'sort_sheet.dart';
import 'widgets/product_card.dart';
import 'widgets/product_grid_delegate.dart';

/// Каталог: поиск, фильтры (шит), сортировка, грид 2 колонки с подгрузкой страниц.
class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key, this.initialQuery = const CatalogQuery()});
  final CatalogQuery initialQuery;

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  late CatalogQuery _query = widget.initialQuery;
  late final _search = TextEditingController(text: widget.initialQuery.q);
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 900) {
      ref.read(catalogListProvider(_query).notifier).loadMore();
    }
  }

  void _setQuery(CatalogQuery q) {
    if (q == _query) return;
    setState(() => _query = q);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _openFilters(CatalogPage? page, List<Category> categories) async {
    final result = await showFiltersSheet(
      context,
      query: _query,
      page: page,
      categories: categories,
    );
    if (result != null) _setQuery(result);
  }

  Future<void> _openSort() async {
    final s = await showSortSheet(context, current: _query.sort);
    if (s != null) _setQuery(_query.copyWith(sort: s));
  }

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(catalogListProvider(_query));
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const <Category>[];
    final page = list.valueOrNull?.first;
    final top = MediaQuery.paddingOf(context).top;
    final catById = {for (final c in categories) c.id: c};

    return Scaffold(
      backgroundColor: KColors.bg,
      body: RefreshIndicator.adaptive(
        onRefresh: () => ref.read(catalogListProvider(_query).notifier).refresh(),
        edgeOffset: 130,
        child: CustomScrollView(
          controller: _scroll,
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: _SearchHeader(
                topPadding: top,
                child: KSearchBar(
                  controller: _search,
                  hint: 'Поиск по 2 000+ товаров — семена, удобрения…',
                  showButton: false,
                  onSubmitted: (v) => _setQuery(_query.copyWith(q: v.trim())),
                  onClear: () {
                    _search.clear();
                    _setQuery(_query.copyWith(q: ''));
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 58,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(KSpace.page, 10, KSpace.page, 8),
                  children: [
                    KChip(
                      label: 'Фильтры',
                      count: _query.filterCount > 0 ? _query.filterCount : null,
                      selected: _query.hasFilters,
                      leading: KIcon(KIcons.filter,
                          size: 16, color: _query.hasFilters ? Colors.white : KColors.ink),
                      onTap: () => _openFilters(page, categories),
                    ),
                    const SizedBox(width: 8),
                    KChip(
                      label: _query.sort.label,
                      leading: const KIcon(KIcons.sort, size: 16, color: KColors.ink),
                      onTap: _openSort,
                    ),
                    const SizedBox(width: 8),
                    KChip(
                      label: 'Распродажа',
                      selected: _query.sale,
                      onTap: () => _setQuery(_query.copyWith(sale: !_query.sale)),
                    ),
                    for (final id in _query.categories) ...[
                      const SizedBox(width: 8),
                      KChip(
                        label: catById[id]?.name ?? 'Категория $id',
                        selected: true,
                        onRemove: () => _setQuery(
                            _query.copyWith(categories: {..._query.categories}..remove(id))),
                      ),
                    ],
                    for (final b in _query.brands) ...[
                      const SizedBox(width: 8),
                      KChip(
                        label: b,
                        selected: true,
                        onRemove: () =>
                            _setQuery(_query.copyWith(brands: {..._query.brands}..remove(b))),
                      ),
                    ],
                    if (_query.priceMin != null || _query.priceMax != null) ...[
                      const SizedBox(width: 8),
                      KChip(
                        label: 'Цена ${_query.priceMin ?? 0}–${_query.priceMax ?? '…'} ₽',
                        selected: true,
                        onRemove: () =>
                            _setQuery(_query.copyWith(priceMin: () => null, priceMax: () => null)),
                      ),
                    ],
                    if (_query.hasFilters) ...[
                      const SizedBox(width: 8),
                      KChip(label: 'Очистить', onTap: () => _setQuery(_query.clearFilters())),
                    ],
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(KSpace.page, 4, KSpace.page, 10),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _query.q.isNotEmpty
                            ? 'Результаты по «${_query.q}»'
                            : _query.categories.length == 1 &&
                                    catById[_query.categories.first] != null
                                ? catById[_query.categories.first]!.name
                                : (_query.sale ? 'Распродажа' : 'Каталог'),
                        style: KText.h2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (page != null)
                      Text(
                        'Найдено ${countWithNoun(page.count, 'товар', 'товара', 'товаров')}',
                        style: KText.small,
                      ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: KSpace.page),
              sliver: list.when(
                skipLoadingOnRefresh: true,
                data: (s) {
                  if (s.items.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyView(
                        title: 'Товары не найдены',
                        subtitle: 'Попробуйте изменить запрос или сбросить фильтры',
                        icon: KIcons.search,
                        actionLabel: _query.hasFilters || _query.q.isNotEmpty || _query.sale
                            ? 'Сбросить всё'
                            : null,
                        onAction: () {
                          _search.clear();
                          _setQuery(const CatalogQuery());
                        },
                      ),
                    );
                  }
                  return SliverGrid(
                    gridDelegate: _gridDelegate,
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => ProductCard(key: ValueKey(s.items[i].id), item: s.items[i]),
                      childCount: s.items.length,
                      addAutomaticKeepAlives: false,
                    ),
                  );
                },
                loading: () => SliverGrid(
                  gridDelegate: _gridDelegate,
                  delegate: SliverChildBuilderDelegate((_, __) => const ProductCardSkeleton(),
                      childCount: 6),
                ),
                error: (e, _) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorView(
                      error: e, onRetry: () => ref.invalidate(catalogListProvider(_query))),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: list.valueOrNull == null
                  ? const SizedBox(height: 24)
                  : _LoadMoreFooter(
                      state: list.requireValue,
                      onRetry: () => ref.read(catalogListProvider(_query).notifier).loadMore(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  static const _gridDelegate = ProductGridDelegate();
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({required this.state, required this.onRetry});
  final CatalogListState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (state.loadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
            child: SizedBox(
                width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5))),
      );
    }
    if (state.moreError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: TextButton.icon(
            onPressed: onRetry,
            icon: const KIcon(KIcons.refresh, size: 16, color: KColors.forest),
            label: const Text('Не удалось загрузить ещё — повторить'),
          ),
        ),
      );
    }
    if (!state.hasMore && state.items.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
              'Показаны все ${countWithNoun(state.items.length, 'товар', 'товара', 'товаров')}',
              style: KText.small),
        ),
      );
    }
    return const SizedBox(height: 24);
  }
}

/// Закреплённая зелёная шапка с поиском (как шапка сайта).
class _SearchHeader extends SliverPersistentHeaderDelegate {
  _SearchHeader({required this.topPadding, required this.child});
  final double topPadding;
  final Widget child;

  @override
  double get minExtent => topPadding + 50 + 18;
  @override
  double get maxExtent => minExtent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      padding: EdgeInsets.fromLTRB(KSpace.page, topPadding + 8, KSpace.page, 10),
      decoration: const BoxDecoration(
        color: KColors.paper,
        border: Border(bottom: BorderSide(color: KColors.line)),
      ),
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _SearchHeader old) =>
      old.topPadding != topPadding || old.child != child;
}
