import 'package:flutter/foundation.dart';

import '../../catalog/data/catalog_models.dart';

@immutable
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.isOnSale,
    required this.freeDelivery,
    required this.variations,
    required this.crossSell,
  });

  final int id;
  final String name;
  final String description;
  final String category;
  final bool isOnSale;
  final bool freeDelivery;
  final List<Variation> variations;
  final List<Variation> crossSell;

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: (j['id'] as num).toInt(),
        name: '${j['name'] ?? ''}',
        description: '${j['description'] ?? ''}',
        category: '${j['category'] ?? ''}',
        isOnSale: j['is_on_sale'] == true,
        freeDelivery: j['free_delivery'] == true,
        variations: (j['variations'] as List? ?? const [])
            .map((e) => Variation.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        crossSell: (j['cross_sell'] as List? ?? const [])
            .map((e) => Variation.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

@immutable
class Review {
  const Review({required this.name, required this.rating, required this.text, this.date});
  final String name;
  final int rating;
  final String text;
  final String? date;

  factory Review.fromJson(Map<String, dynamic> j) => Review(
        name: '${j['name'] ?? j['author'] ?? 'Покупатель'}',
        rating: (j['rating'] as num?)?.toInt() ?? 0,
        text: '${j['text'] ?? ''}',
        date: j['date']?.toString() ?? j['created']?.toString(),
      );
}

@immutable
class ReviewsData {
  const ReviewsData({
    required this.reviews,
    required this.count,
    required this.avg,
    required this.authenticated,
    this.mine,
  });
  final List<Review> reviews;
  final int count;
  final double avg;
  final bool authenticated;
  final Review? mine;

  factory ReviewsData.fromJson(Map<String, dynamic> j) => ReviewsData(
        reviews: (j['reviews'] as List? ?? const [])
            .map((e) => Review.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        count: (j['count'] as num?)?.toInt() ?? 0,
        avg: (j['avg'] as num?)?.toDouble() ?? 0,
        authenticated: j['authenticated'] == true,
        mine:
            j['mine'] is Map ? Review.fromJson(Map<String, dynamic>.from(j['mine'] as Map)) : null,
      );
}
