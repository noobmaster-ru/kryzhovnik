import 'package:flutter/foundation.dart';

import '../../../core/utils/media_url.dart';

int _int(dynamic v, [int def = 0]) =>
    v is int ? v : (v is num ? v.toInt() : int.tryParse('$v') ?? def);
double _dbl(dynamic v, [double def = 0]) =>
    v is double ? v : (v is num ? v.toDouble() : double.tryParse('$v') ?? def);
String _str(dynamic v) => v == null ? '' : '$v';

/// Вариация товара — единица каталога/корзины/избранного (`results[]` каталога).
@immutable
class Variation {
  const Variation({
    required this.id,
    required this.productId,
    required this.name,
    this.model = '',
    this.color = '',
    this.article = '',
    this.brand = '',
    this.volume = '',
    this.price = 0,
    this.firstTierPrice,
    this.category = '',
    this.description = '',
    this.image,
    this.images = const [],
    this.rating,
    this.reviewsCount = 0,
  });

  final int id;
  final int productId;
  final String name;
  final String model;
  final String color;
  final String article;
  final String brand;
  final String volume;
  final double price;
  final double? firstTierPrice;
  final String category;
  final String description;
  final String? image;
  final List<String> images;
  final double? rating;
  final int reviewsCount;

  /// Название с моделью, как на сайте: `name · model`.
  String get title => model.isEmpty ? name : '$name · $model';
  String? get imageUrl => mediaUrl(image);
  List<String> get imageUrls => images.map(mediaUrl).whereType<String>().toList();
  bool get isWholesale => firstTierPrice != null;

  factory Variation.fromJson(Map<String, dynamic> j) => Variation(
        id: _int(j['id']),
        productId: _int(j['product_id']),
        name: _str(j['name']),
        model: _str(j['model']),
        color: _str(j['color']),
        article: _str(j['article']),
        brand: _str(j['brand']),
        volume: _str(j['volume']),
        price: _dbl(j['price']),
        firstTierPrice: j['first_tier_price'] == null ? null : _dbl(j['first_tier_price']),
        category: _str(j['category']),
        description: _str(j['description']),
        image: j['image'] as String?,
        images: (j['images'] as List?)?.map((e) => '$e').toList() ?? const [],
        rating: j['rating'] == null ? null : _dbl(j['rating']),
        reviewsCount: _int(j['reviews_count']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'product_id': productId,
        'name': name,
        'model': model,
        'color': color,
        'article': article,
        'brand': brand,
        'volume': volume,
        'price': price,
        'first_tier_price': firstTierPrice,
        'category': category,
        'description': description,
        'image': image,
        'images': images,
        'rating': rating,
        'reviews_count': reviewsCount,
      };

  @override
  bool operator ==(Object other) => other is Variation && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

@immutable
class Category {
  const Category({required this.id, required this.name, required this.count});
  final int id;
  final String name;
  final int count;

  factory Category.fromJson(Map<String, dynamic> j) =>
      Category(id: _int(j['id']), name: _str(j['name']), count: _int(j['count']));
}

enum CatalogSort {
  popularity('popularity', 'по популярности'),
  priceAsc('price_asc', 'сначала дешевле'),
  priceDesc('price_desc', 'сначала дороже');

  const CatalogSort(this.api, this.label);
  final String api;
  final String label;

  static CatalogSort fromApi(String? s) =>
      CatalogSort.values.firstWhere((e) => e.api == s, orElse: () => CatalogSort.popularity);
}

/// Параметры запроса каталога = URL сайта `/catalog?...`.
@immutable
class CatalogQuery {
  const CatalogQuery({
    this.q = '',
    this.sale = false,
    this.categories = const {},
    this.brands = const {},
    this.volumes = const {},
    this.priceMin,
    this.priceMax,
    this.sort = CatalogSort.popularity,
  });

  final String q;
  final bool sale;
  final Set<int> categories;
  final Set<String> brands;
  final Set<String> volumes;
  final int? priceMin;
  final int? priceMax;
  final CatalogSort sort;

  bool get hasFilters =>
      categories.isNotEmpty ||
      brands.isNotEmpty ||
      volumes.isNotEmpty ||
      priceMin != null ||
      priceMax != null;
  int get filterCount =>
      categories.length +
      brands.length +
      volumes.length +
      (priceMin != null || priceMax != null ? 1 : 0);

  Map<String, dynamic> toParams({int page = 1}) => {
        if (q.isNotEmpty) 'q': q,
        if (sale) 'sale': '1',
        if (categories.isNotEmpty) 'cat': categories.toList()..sort(),
        if (brands.isNotEmpty) 'brand': brands.toList()..sort(),
        if (volumes.isNotEmpty) 'volume': volumes.toList()..sort(),
        if (priceMin != null) 'price_min': priceMin,
        if (priceMax != null) 'price_max': priceMax,
        if (sort != CatalogSort.popularity) 'sort': sort.api,
        if (page > 1) 'page': page,
      };

  /// Ключ кэша / deep-link строка.
  String get key =>
      Uri(queryParameters: toParams().map((k, v) => MapEntry(k, v is List ? v.join(',') : '$v')))
          .query;

  /// Из query deep-link'а `/catalog?cat=48&sale=1&q=...`.
  factory CatalogQuery.fromUri(Map<String, List<String>> qp) => CatalogQuery(
        q: qp['q']?.firstOrNull ?? '',
        sale: qp['sale']?.firstOrNull == '1',
        categories: (qp['cat'] ?? const [])
            .expand((s) => s.split(','))
            .map(int.tryParse)
            .whereType<int>()
            .toSet(),
        brands: (qp['brand'] ?? const [])
            .expand((s) => s.split(','))
            .where((s) => s.isNotEmpty)
            .toSet(),
        volumes: (qp['volume'] ?? const [])
            .expand((s) => s.split(','))
            .where((s) => s.isNotEmpty)
            .toSet(),
        priceMin: int.tryParse(qp['price_min']?.firstOrNull ?? ''),
        priceMax: int.tryParse(qp['price_max']?.firstOrNull ?? ''),
        sort: CatalogSort.fromApi(qp['sort']?.firstOrNull),
      );

  CatalogQuery copyWith({
    String? q,
    bool? sale,
    Set<int>? categories,
    Set<String>? brands,
    Set<String>? volumes,
    int? Function()? priceMin,
    int? Function()? priceMax,
    CatalogSort? sort,
  }) =>
      CatalogQuery(
        q: q ?? this.q,
        sale: sale ?? this.sale,
        categories: categories ?? this.categories,
        brands: brands ?? this.brands,
        volumes: volumes ?? this.volumes,
        priceMin: priceMin != null ? priceMin() : this.priceMin,
        priceMax: priceMax != null ? priceMax() : this.priceMax,
        sort: sort ?? this.sort,
      );

  CatalogQuery clearFilters() => CatalogQuery(q: q, sale: sale, sort: sort);

  @override
  bool operator ==(Object other) => other is CatalogQuery && other.key == key;
  @override
  int get hashCode => key.hashCode;
}

/// Страница каталога (`/fapi/catalog/`).
@immutable
class CatalogPage {
  const CatalogPage({
    required this.count,
    required this.page,
    required this.pageSize,
    required this.totalPages,
    required this.priceFloor,
    required this.priceCeil,
    required this.brands,
    required this.volumes,
    required this.results,
  });

  final int count;
  final int page;
  final int pageSize;
  final int totalPages;
  final int priceFloor;
  final int priceCeil;
  final List<String> brands;
  final List<String> volumes;
  final List<Variation> results;

  bool get hasMore => page < totalPages;

  factory CatalogPage.fromJson(Map<String, dynamic> j) => CatalogPage(
        count: _int(j['count']),
        page: _int(j['page'], 1),
        pageSize: _int(j['page_size'], 30),
        totalPages: _int(j['total_pages'], 1),
        priceFloor: _int(j['price_floor']),
        priceCeil: _int(j['price_ceil'], 1),
        brands: (j['brands'] as List?)?.map((e) => '$e').toList() ?? const [],
        volumes: (j['volumes'] as List?)?.map((e) => '$e').toList() ?? const [],
        results: (j['results'] as List?)
                ?.map((e) => Variation.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList() ??
            const [],
      );
}
