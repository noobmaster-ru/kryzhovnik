import 'package:flutter/foundation.dart';

@immutable
class CheckoutOptions {
  const CheckoutOptions({
    required this.cdekDefaultCity,
    required this.tariffPvz,
    required this.tariffDoor,
    required this.yandexMapsApiKey,
    required this.prefillName,
    required this.prefillEmail,
    required this.prefillPhone,
  });
  final int cdekDefaultCity;
  final int tariffPvz;
  final int tariffDoor;
  final String yandexMapsApiKey;
  final String prefillName;
  final String prefillEmail;
  final String prefillPhone;

  factory CheckoutOptions.fromJson(Map<String, dynamic> j) {
    final p = j['prefill'] is Map
        ? Map<String, dynamic>.from(j['prefill'] as Map)
        : const <String, dynamic>{};
    return CheckoutOptions(
      cdekDefaultCity: (j['cdek_default_city'] as num?)?.toInt() ?? 44,
      tariffPvz: (j['tariff_pvz'] as num?)?.toInt() ?? 136,
      tariffDoor: (j['tariff_door'] as num?)?.toInt() ?? 137,
      yandexMapsApiKey: '${j['yandex_maps_api_key'] ?? ''}',
      prefillName: '${p['name'] ?? ''}',
      prefillEmail: '${p['email'] ?? ''}',
      prefillPhone: '${p['phone'] ?? ''}',
    );
  }
}

@immutable
class CdekCity {
  const CdekCity({required this.code, required this.city, required this.region});
  final int code;
  final String city;
  final String region;
  String get label => region.isEmpty || region == city ? city : '$city, $region';

  factory CdekCity.fromJson(Map<String, dynamic> j) => CdekCity(
        code: (j['code'] as num).toInt(),
        city: '${j['city'] ?? ''}',
        region: '${j['region'] ?? ''}',
      );
}

@immutable
class PvzPoint {
  const PvzPoint({
    required this.code,
    required this.name,
    required this.address,
    required this.addressFull,
    required this.workTime,
    required this.latitude,
    required this.longitude,
    this.metro,
    this.type = 'PVZ',
  });
  final String code;
  final String name;
  final String address;
  final String addressFull;
  final String workTime;
  final double? latitude;
  final double? longitude;
  final String? metro;
  final String type;

  factory PvzPoint.fromJson(Map<String, dynamic> j) {
    final loc = j['location'] is Map
        ? Map<String, dynamic>.from(j['location'] as Map)
        : const <String, dynamic>{};
    return PvzPoint(
      code: '${j['code'] ?? ''}',
      name: '${j['name'] ?? ''}',
      address: '${loc['address'] ?? ''}',
      addressFull: '${loc['address_full'] ?? loc['address'] ?? ''}',
      workTime: '${j['work_time'] ?? ''}',
      latitude: (loc['latitude'] as num?)?.toDouble(),
      longitude: (loc['longitude'] as num?)?.toDouble(),
      metro: j['nearest_metro_station']?.toString(),
      type: '${j['type'] ?? 'PVZ'}',
    );
  }

  Map<String, dynamic> toMapJson() => {
        'code': code,
        'address': address,
        'lat': latitude,
        'lon': longitude,
      };
}

enum ShippingMethod {
  pvz('pvz', 'Пункт выдачи СДЭК', 'Москва и вся Россия · 2–5 дней', 'от 250 ₽'),
  door('door', 'Курьер СДЭК до двери', 'Доставка по адресу · 2–6 дней', 'от 390 ₽');

  const ShippingMethod(this.api, this.title, this.subtitle, this.priceHint);
  final String api;
  final String title;
  final String subtitle;
  final String priceHint;
}

enum PaymentMethod {
  card('card', 'Картой онлайн'),
  sbp('sbp', 'СБП'),
  cash('cash', 'При получении');

  const PaymentMethod(this.api, this.title);
  final String api;
  final String title;
}

@immutable
class PlacedOrder {
  const PlacedOrder({required this.orderId, required this.total, this.paymentUrl});
  final String orderId;
  final double total;
  final String? paymentUrl;

  factory PlacedOrder.fromJson(Map<String, dynamic> j) => PlacedOrder(
        orderId: '${j['order_id'] ?? j['id'] ?? ''}',
        total: (j['total'] as num?)?.toDouble() ?? 0,
        paymentUrl: (j['payment_url'] ?? j['confirmation_url'] ?? j['pay_url'])?.toString(),
      );
}
