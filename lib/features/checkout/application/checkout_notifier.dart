import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../cart/application/cart_providers.dart';
import '../data/checkout_models.dart';
import '../data/checkout_repository.dart';

@immutable
class CheckoutState {
  const CheckoutState({
    this.options,
    this.name = '',
    this.phone = '',
    this.email = '',
    this.cityCode = 44,
    this.cityName = 'Москва',
    this.shipping = ShippingMethod.pvz,
    this.pvz,
    this.address = '',
    this.payment = PaymentMethod.card,
    this.comment = '',
    this.points = const [],
    this.pointsLoading = false,
    this.deliveryCost,
    this.deliveryLoading = false,
    this.submitting = false,
    this.error,
  });

  final CheckoutOptions? options;
  final String name;
  final String phone;
  final String email;
  final int cityCode;
  final String cityName;
  final ShippingMethod shipping;
  final PvzPoint? pvz;
  final String address;
  final PaymentMethod payment;
  final String comment;
  final List<PvzPoint> points;
  final bool pointsLoading;
  final double? deliveryCost;
  final bool deliveryLoading;
  final bool submitting;
  final String? error;

  bool get canSubmit =>
      !submitting &&
      name.trim().isNotEmpty &&
      phone.trim().length >= 10 &&
      (shipping == ShippingMethod.pvz ? pvz != null : address.trim().isNotEmpty);

  Map<String, dynamic> toForm() => {
        'name': name.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'city_code': '$cityCode',
        'shipping': shipping.api,
        'pvz_code': shipping == ShippingMethod.pvz ? (pvz?.code ?? '') : '',
        'address': shipping == ShippingMethod.door ? address.trim() : '',
        'payment': payment.api,
        'comment': comment.trim(),
      };

  CheckoutState copyWith({
    CheckoutOptions? options,
    String? name,
    String? phone,
    String? email,
    int? cityCode,
    String? cityName,
    ShippingMethod? shipping,
    PvzPoint? Function()? pvz,
    String? address,
    PaymentMethod? payment,
    String? comment,
    List<PvzPoint>? points,
    bool? pointsLoading,
    double? Function()? deliveryCost,
    bool? deliveryLoading,
    bool? submitting,
    String? Function()? error,
  }) =>
      CheckoutState(
        options: options ?? this.options,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        cityCode: cityCode ?? this.cityCode,
        cityName: cityName ?? this.cityName,
        shipping: shipping ?? this.shipping,
        pvz: pvz != null ? pvz() : this.pvz,
        address: address ?? this.address,
        payment: payment ?? this.payment,
        comment: comment ?? this.comment,
        points: points ?? this.points,
        pointsLoading: pointsLoading ?? this.pointsLoading,
        deliveryCost: deliveryCost != null ? deliveryCost() : this.deliveryCost,
        deliveryLoading: deliveryLoading ?? this.deliveryLoading,
        submitting: submitting ?? this.submitting,
        error: error != null ? error() : this.error,
      );
}

/// Оформление заказа: опции → город → ПВЗ/адрес → расчёт → получатель → оплата → place.
class CheckoutNotifier extends AutoDisposeAsyncNotifier<CheckoutState> {
  CheckoutRepository get _repo => ref.read(checkoutRepositoryProvider);

  @override
  Future<CheckoutState> build() async {
    final o = await _repo.options();
    final s = CheckoutState(
      options: o,
      name: o.prefillName,
      email: o.prefillEmail,
      phone: o.prefillPhone,
      cityCode: o.cdekDefaultCity,
    );
    // Загружаем ПВЗ и стоимость для города по умолчанию (не блокируем экран).
    unawaited(Future.microtask(() => _loadPointsAndCost(s)));
    return s;
  }

  CheckoutState get _s => state.valueOrNull ?? const CheckoutState();
  void _set(CheckoutState s) => state = AsyncData(s);

  Future<void> _loadPointsAndCost(CheckoutState base) async {
    await Future.wait([_loadPoints(base.cityCode), _calc(base)]);
  }

  Future<void> _loadPoints(int cityCode) async {
    _set(_s.copyWith(pointsLoading: true));
    try {
      final pts = await _repo.pvz(cityCode);
      if (_s.cityCode != cityCode) return;
      _set(_s.copyWith(points: pts, pointsLoading: false));
    } catch (_) {
      _set(_s.copyWith(points: const [], pointsLoading: false));
    }
  }

  Future<void> _calc(CheckoutState base) async {
    final o = base.options;
    if (o == null) return;
    _set(_s.copyWith(deliveryLoading: true));
    try {
      final cost = await _repo.calc(
        toCityCode: base.cityCode,
        tariffCode: base.shipping == ShippingMethod.pvz ? o.tariffPvz : o.tariffDoor,
      );
      _set(_s.copyWith(deliveryCost: () => cost, deliveryLoading: false));
    } catch (_) {
      _set(_s.copyWith(deliveryCost: () => null, deliveryLoading: false));
    }
  }

  void setName(String v) => _set(_s.copyWith(name: v));
  void setPhone(String v) => _set(_s.copyWith(phone: v));
  void setEmail(String v) => _set(_s.copyWith(email: v));
  void setAddress(String v) => _set(_s.copyWith(address: v));
  void setComment(String v) => _set(_s.copyWith(comment: v));
  void setPayment(PaymentMethod p) => _set(_s.copyWith(payment: p));
  void setPvz(PvzPoint? p) => _set(_s.copyWith(pvz: () => p));

  Future<void> setShipping(ShippingMethod m) async {
    if (m == _s.shipping) return;
    final s = _s.copyWith(shipping: m, deliveryCost: () => null);
    _set(s);
    await _calc(s);
  }

  Future<void> setCity(CdekCity c) async {
    if (c.code == _s.cityCode) return;
    final s = _s.copyWith(
        cityCode: c.code,
        cityName: c.city,
        pvz: () => null,
        points: const [],
        deliveryCost: () => null);
    _set(s);
    await _loadPointsAndCost(s);
  }

  Future<List<CdekCity>> searchCities(String q) =>
      q.trim().length < 2 ? Future.value(const []) : _repo.cities(q.trim());

  /// → заказ или null при ошибке (текст в state.error).
  Future<PlacedOrder?> place() async {
    final s = _s;
    if (!s.canSubmit) {
      _set(s.copyWith(
          error: () =>
              'Укажите имя и телефон, выберите ${s.shipping == ShippingMethod.pvz ? 'пункт выдачи' : 'адрес'}'));
      return null;
    }
    _set(s.copyWith(submitting: true, error: () => null));
    try {
      final order = await _repo.place(s.toForm());
      ref.invalidate(cartProvider);
      _set(_s.copyWith(submitting: false));
      return order;
    } on ApiException catch (e) {
      final msg = switch (e.code) {
        'name_phone_required' => 'Укажите имя и телефон',
        'cart_empty' => 'Корзина пуста',
        _ => e.isOffline ? e.userMessage : 'Не удалось оформить заказ',
      };
      _set(_s.copyWith(submitting: false, error: () => msg));
      return null;
    }
  }
}

final checkoutProvider =
    AsyncNotifierProvider.autoDispose<CheckoutNotifier, CheckoutState>(CheckoutNotifier.new);
