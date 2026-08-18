import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/product_models.dart';
import '../data/product_repository.dart';

final productProvider = FutureProvider.autoDispose.family<Product, int>((ref, id) {
  final link = ref.keepAlive();
  ref.onCancel(() => Future.delayed(const Duration(minutes: 3), link.close));
  return ref.watch(productRepositoryProvider).fetch(id);
});

final reviewsProvider = FutureProvider.autoDispose.family<ReviewsData, int>(
  (ref, id) => ref.watch(productRepositoryProvider).fetchReviews(id),
);
