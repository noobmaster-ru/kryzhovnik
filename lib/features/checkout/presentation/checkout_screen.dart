import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/utils/plural.dart';
import '../../../core/utils/price_format.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/k_button.dart';
import '../../../core/widgets/k_icons.dart';
import '../../cart/application/cart_providers.dart';
import '../application/checkout_notifier.dart';
import '../data/checkout_models.dart';
import 'city_picker.dart';
import 'pvz_picker.dart';

/// Оформление заказа — одна страница как на сайте: 1 Корзина · 2 Доставка · 3 Получатель · 4 Оплата,
/// внизу закреплён итог + «Оформить заказ».
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _comment = TextEditingController();
  bool _prefilled = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _address, _comment]) {
      c.dispose();
    }
    super.dispose();
  }

  void _prefill(CheckoutState s) {
    if (_prefilled) return;
    _prefilled = true;
    _name.text = s.name;
    _phone.text = s.phone;
    _email.text = s.email;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final order = await ref.read(checkoutProvider.notifier).place();
    if (order == null || !mounted) return;
    unawaited(HapticFeedback.heavyImpact());
    if (order.paymentUrl != null && order.paymentUrl!.startsWith('http')) {
      await launchUrl(Uri.parse(order.paymentUrl!), mode: LaunchMode.inAppBrowserView);
    }
    if (!mounted) return;
    context.pushReplacement(
      Uri(
          path: '/checkout/success',
          queryParameters: {'order': order.orderId, 'total': '${order.total}'}).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(checkoutProvider);
    final cart = ref.watch(cartProvider).valueOrNull;
    final n = ref.read(checkoutProvider.notifier);

    return Scaffold(
      backgroundColor: KColors.bg,
      appBar: AppBar(title: const Text('Оформление заказа')),
      body: AsyncView<CheckoutState>(
        value: st,
        onRetry: () => ref.invalidate(checkoutProvider),
        data: (s) {
          _prefill(s);
          if (cart != null && cart.isEmpty) {
            return EmptyView(
              title: 'Корзина пуста',
              actionLabel: 'В каталог →',
              onAction: () => context.go('/catalog'),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(KSpace.page, KSpace.page, KSpace.page, 24),
            children: [
              // 1. Корзина
              _Block(
                n: 1,
                title: 'Корзина',
                trailing: TextButton(
                  onPressed: () => context.go('/cart'),
                  child: const Text('Изменить'),
                ),
                child: cart == null
                    ? const SizedBox(height: 40, child: Center(child: CircularProgressIndicator()))
                    : Column(
                        children: [
                          for (final it in cart.items)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                children: [
                                  Expanded(
                                      child: Text('${it.title} × ${it.qty}',
                                          style: KText.inter(13.5),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis)),
                                  const SizedBox(width: 12),
                                  Text(formatPrice(it.total),
                                      style: KText.inter(13.5, weight: FontWeight.w700)),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              // 2. Доставка
              _Block(
                n: 2,
                title: 'Доставка',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final m in ShippingMethod.values)
                      _ShipOption(
                        method: m,
                        selected: s.shipping == m,
                        cost: s.shipping == m ? s.deliveryCost : null,
                        loading: s.shipping == m && s.deliveryLoading,
                        onTap: () => n.setShipping(m),
                      ),
                    const SizedBox(height: 10),
                    Text('Город доставки', style: KText.label),
                    const SizedBox(height: 6),
                    _PickerField(
                      icon: KIcons.pin,
                      value: s.cityName,
                      hint: 'Выберите город',
                      onTap: () async {
                        final c = await showCityPicker(context,
                            search: n.searchCities, initial: s.cityName);
                        if (c != null) await n.setCity(c);
                      },
                    ),
                    const SizedBox(height: 12),
                    if (s.shipping == ShippingMethod.pvz) ...[
                      Text('Пункт выдачи', style: KText.label),
                      const SizedBox(height: 6),
                      _PickerField(
                        icon: KIcons.pin,
                        value: s.pvz == null ? null : 'ПВЗ СДЭК — ${s.pvz!.address}',
                        subtitle: s.pvz?.workTime,
                        hint: s.pointsLoading
                            ? 'Загружаем пункты выдачи…'
                            : s.points.isEmpty
                                ? 'В этом городе нет пунктов выдачи'
                                : 'Выбрать из ${countWithNoun(s.points.length, 'пункта', 'пунктов', 'пунктов')} на карте или в списке',
                        onTap: s.points.isEmpty
                            ? null
                            : () async {
                                final p = await showPvzPicker(
                                  context,
                                  points: s.points,
                                  selected: s.pvz,
                                  yandexApiKey: s.options?.yandexMapsApiKey ?? '',
                                  cityName: s.cityName,
                                );
                                if (p != null) n.setPvz(p);
                              },
                      ),
                    ] else ...[
                      Text('Адрес доставки', style: KText.label),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _address,
                        onChanged: n.setAddress,
                        textCapitalization: TextCapitalization.sentences,
                        autofillHints: const [AutofillHints.fullStreetAddress],
                        decoration: const InputDecoration(hintText: 'Улица, дом, квартира'),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // 3. Получатель
              _Block(
                n: 3,
                title: 'Получатель',
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Имя и фамилия', style: KText.label),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _name,
                        onChanged: n.setName,
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.name],
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      Text('Телефон', style: KText.label),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _phone,
                        onChanged: n.setPhone,
                        keyboardType: TextInputType.phone,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(hintText: '+7 (___) ___-__-__'),
                      ),
                      const SizedBox(height: 12),
                      Text('E-mail для электронного чека', style: KText.label),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _email,
                        onChanged: n.setEmail,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      Text('Комментарий к заказу — необязательно', style: KText.label),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _comment,
                        onChanged: n.setComment,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                            hintText: 'Например: позвонить за час до доставки'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // 4. Оплата
              _Block(
                n: 4,
                title: 'Оплата',
                child: Row(
                  children: [
                    for (final p in PaymentMethod.values) ...[
                      Expanded(
                          child: _PayOption(
                              method: p, selected: s.payment == p, onTap: () => n.setPayment(p))),
                      if (p != PaymentMethod.values.last) const SizedBox(width: 10),
                    ],
                  ],
                ),
              ),
              if (s.error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                      color: KColors.errorBg, borderRadius: BorderRadius.circular(10)),
                  child: Text(s.error!,
                      style: KText.inter(13, color: KColors.error, weight: FontWeight.w600)),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Нажимая «Оформить заказ», вы соглашаетесь с публичной офертой и политикой конфиденциальности.',
                style: KText.inter(11.5, color: KColors.muted),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: st.valueOrNull == null || (cart?.isEmpty ?? true)
          ? null
          : _TotalBar(
              state: st.requireValue,
              subtotal: cart?.subtotal ?? 0,
              count: cart?.count ?? 0,
              onSubmit: _submit,
            ),
    );
  }
}

class _TotalBar extends StatelessWidget {
  const _TotalBar(
      {required this.state, required this.subtotal, required this.count, required this.onSubmit});
  final CheckoutState state;
  final double subtotal;
  final int count;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final delivery = state.deliveryCost;
    final total = subtotal + (delivery ?? 0);
    return Container(
      padding: EdgeInsets.fromLTRB(
          KSpace.page, 12, KSpace.page, 12 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: KColors.paper,
        border: Border(top: BorderSide(color: KColors.line)),
        boxShadow: KShadows.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text('Товары, $count шт', style: KText.small),
              const Spacer(),
              Text(formatPrice(subtotal), style: KText.small),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Text('Доставка СДЭК', style: KText.small),
              const Spacer(),
              Text(
                state.deliveryLoading
                    ? 'рассчитываем…'
                    : (delivery != null ? formatPrice(delivery) : 'рассчитывается'),
                style: KText.small,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Итого', style: KText.small),
                  Text(formatPrice(total), style: KText.priceBig.copyWith(fontSize: 22)),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KButton(
                  label: 'Оформить заказ',
                  trailing: const KIcon(KIcons.arrowRight, size: 16, color: Colors.white),
                  loading: state.submitting,
                  onPressed: state.canSubmit ? onSubmit : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.n, required this.title, required this.child, this.trailing});
  final int n;
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KColors.paper,
        borderRadius: BorderRadius.circular(KRadii.rl),
        border: Border.all(color: KColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(color: KColors.forest, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text('$n',
                    style: KText.inter(13, weight: FontWeight.w700, color: Colors.white)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: KText.inter(16, weight: FontWeight.w700))),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _ShipOption extends StatelessWidget {
  const _ShipOption(
      {required this.method,
      required this.selected,
      required this.onTap,
      this.cost,
      this.loading = false});
  final ShippingMethod method;
  final bool selected;
  final VoidCallback onTap;
  final double? cost;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? KColors.selectedBg : KColors.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? KColors.forest : KColors.line, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: selected ? KColors.forest : KColors.line2, width: 2)),
                  child: selected
                      ? Center(
                          child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                  color: KColors.forest, shape: BoxShape.circle)))
                      : null,
                ),
                const SizedBox(width: 12),
                Text('CDEK',
                    style: KText.inter(11,
                        weight: FontWeight.w800, color: KColors.forest, letterSpacing: 0.5)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(method.title, style: KText.inter(14, weight: FontWeight.w600)),
                      Text(method.subtitle, style: KText.small),
                    ],
                  ),
                ),
                if (loading)
                  const SizedBox(
                      width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                else
                  Text(cost != null ? formatPrice(cost!) : method.priceHint,
                      style: KText.inter(14, weight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PayOption extends StatelessWidget {
  const _PayOption({required this.method, required this.selected, required this.onTap});
  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = switch (method) {
      PaymentMethod.card => KIcons.payCard,
      PaymentMethod.sbp => KIcons.paySbp,
      PaymentMethod.cash => KIcons.payCash,
    };
    return Material(
      color: selected ? KColors.selectedBg : KColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? KColors.forest : KColors.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          child: Column(
            children: [
              KIcon(icon, size: 22, color: KColors.forest),
              const SizedBox(height: 8),
              Text(method.title,
                  style: KText.inter(12, weight: FontWeight.w600, height: 1.2),
                  textAlign: TextAlign.center,
                  maxLines: 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField(
      {required this.icon, required this.hint, this.value, this.subtitle, this.onTap});
  final String icon;
  final String hint;
  final String? value;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final has = value != null;
    return Material(
      color: has ? KColors.paper : KColors.paper2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(KRadii.input),
        side: BorderSide(color: has ? KColors.forest : KColors.line2, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              KIcon(icon, size: 20, color: has ? KColors.forest : KColors.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value ?? hint,
                        style: KText.inter(14,
                            weight: has ? FontWeight.w600 : FontWeight.w400,
                            color: has ? KColors.ink : KColors.muted,
                            height: 1.3)),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(subtitle!, style: KText.inter(12, color: KColors.muted)),
                  ],
                ),
              ),
              if (onTap != null) const KIcon(KIcons.chevronRight, size: 18, color: KColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
