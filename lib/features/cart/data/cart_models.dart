import 'package:flutter/foundation.dart';

import '../../../core/utils/media_url.dart';

@immutable
class CartItem {
  const CartItem({
    required this.variationId,
    required this.productId,
    required this.name,
    required this.model,
    required this.image,
    required this.price,
    required this.qty,
    required this.total,
  });

  final int variationId;
  final int productId;
  final String name;
  final String model;
  final String? image;
  final double price;
  final int qty;
  final double total;

  String get title => model.isEmpty ? name : '$name · $model';
  String? get imageUrl => mediaUrl(image);

  factory CartItem.fromJson(Map<String, dynamic> j) => CartItem(
        variationId: (j['variation_id'] as num).toInt(),
        productId: (j['product_id'] as num?)?.toInt() ?? 0,
        name: '${j['name'] ?? ''}',
        model: '${j['model'] ?? ''}',
        image: j['image'] as String?,
        price: (j['price'] as num?)?.toDouble() ?? 0,
        qty: (j['qty'] as num?)?.toInt() ?? 1,
        total: (j['total'] as num?)?.toDouble() ?? 0,
      );

  CartItem copyWith({int? qty}) => CartItem(
        variationId: variationId,
        productId: productId,
        name: name,
        model: model,
        image: image,
        price: price,
        qty: qty ?? this.qty,
        total: price * (qty ?? this.qty),
      );
}

@immutable
class Cart {
  const Cart({required this.items, required this.count, required this.subtotal});
  final List<CartItem> items;
  final int count;
  final double subtotal;

  bool get isEmpty => items.isEmpty;

  factory Cart.fromJson(Map<String, dynamic> j) => Cart(
        items: (j['items'] as List? ?? const [])
            .map((e) => CartItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        count: (j['count'] as num?)?.toInt() ?? 0,
        subtotal: (j['subtotal'] as num?)?.toDouble() ?? 0,
      );

  static const empty = Cart(items: [], count: 0, subtotal: 0);

  Cart withItems(List<CartItem> items) => Cart(
        items: items,
        count: items.fold(0, (s, e) => s + e.qty),
        subtotal: items.fold(0.0, (s, e) => s + e.total),
      );
}
