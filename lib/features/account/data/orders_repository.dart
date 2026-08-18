import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';

@immutable
class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.date,
    required this.count,
    required this.status,
    required this.statusDisplay,
    required this.total,
  });
  final int id;
  final String date;
  final int count;
  final String status;
  final String statusDisplay;
  final double total;

  factory OrderSummary.fromJson(Map<String, dynamic> j) => OrderSummary(
        id: (j['id'] as num).toInt(),
        date: '${j['date'] ?? ''}',
        count: (j['count'] as num?)?.toInt() ?? 0,
        status: '${j['status'] ?? ''}',
        statusDisplay: '${j['status_display'] ?? j['status'] ?? ''}',
        total: (j['total'] as num?)?.toDouble() ?? 0,
      );
}

class OrdersRepository {
  OrdersRepository(this._api);
  final ApiClient _api;

  Future<List<OrderSummary>> fetch() async {
    final j = await _api.get(Endpoints.orders);
    return (j['results'] as List? ?? const [])
        .map((e) => OrderSummary.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}

final ordersRepositoryProvider =
    Provider<OrdersRepository>((ref) => OrdersRepository(ref.watch(apiClientProvider)));

final ordersProvider = FutureProvider.autoDispose<List<OrderSummary>>(
    (ref) => ref.watch(ordersRepositoryProvider).fetch());
