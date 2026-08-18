import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/catalog_models.dart';
import '../data/catalog_repository.dart';

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  ref.keepAlive();
  return ref.watch(catalogRepositoryProvider).fetchCategories();
});

/// Состояние бесконечного списка каталога для конкретного запроса.
class CatalogListState {
  const CatalogListState({
    required this.first,
    required this.items,
    this.loadingMore = false,
    this.moreError,
  });

  final CatalogPage first;
  final List<Variation> items;
  final bool loadingMore;
  final Object? moreError;

  int get loadedPages => (items.length / first.pageSize).ceil().clamp(1, first.totalPages);
  bool get hasMore => loadedPages < first.totalPages;

  CatalogListState copyWith({
    CatalogPage? first,
    List<Variation>? items,
    bool? loadingMore,
    Object? Function()? moreError,
  }) =>
      CatalogListState(
        first: first ?? this.first,
        items: items ?? this.items,
        loadingMore: loadingMore ?? this.loadingMore,
        moreError: moreError != null ? moreError() : this.moreError,
      );
}

class CatalogListNotifier extends AutoDisposeFamilyAsyncNotifier<CatalogListState, CatalogQuery> {
  int _nextPage = 2;

  @override
  Future<CatalogListState> build(CatalogQuery arg) async {
    // Держим последние открытые запросы, чтобы возврат назад не перезагружал грид.
    final link = ref.keepAlive();
    ref.onCancel(() => Future.delayed(const Duration(minutes: 5), link.close));
    ref.onResume(() {});
    _nextPage = 2;
    final page = await ref.read(catalogRepositoryProvider).fetchPage(arg);
    return CatalogListState(first: page, items: page.results);
  }

  Future<void> loadMore() async {
    final s = state.valueOrNull;
    if (s == null || s.loadingMore || !s.hasMore) return;
    state = AsyncData(s.copyWith(loadingMore: true, moreError: () => null));
    try {
      final page = await ref.read(catalogRepositoryProvider).fetchPage(arg, page: _nextPage);
      _nextPage++;
      final seen = s.items.map((e) => e.id).toSet();
      state = AsyncData(
        s.copyWith(
          items: [...s.items, ...page.results.where((v) => seen.add(v.id))],
          loadingMore: false,
        ),
      );
    } catch (e) {
      state = AsyncData(s.copyWith(loadingMore: false, moreError: () => e));
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final catalogListProvider =
    AsyncNotifierProvider.autoDispose.family<CatalogListNotifier, CatalogListState, CatalogQuery>(
  CatalogListNotifier.new,
);
