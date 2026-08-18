import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/utils/price_format.dart';
import '../../../core/widgets/k_button.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.orderId, required this.total});
  final String orderId;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KColors.bg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(color: KColors.forest, shape: BoxShape.circle),
                  child: const Icon(Icons.check_rounded, color: Colors.white, size: 52),
                ),
                const SizedBox(height: 22),
                Text('Заказ №$orderId оформлен 🎉',
                    style: KText.serif(26, weight: FontWeight.w600), textAlign: TextAlign.center),
                const SizedBox(height: 10),
                Text(
                  'Сумма: ${formatPrice(total)}. Мы свяжемся с вами для подтверждения.',
                  style: KText.inter(14.5, color: KColors.muted, height: 1.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 26),
                KButton(
                    label: 'Продолжить покупки',
                    expanded: true,
                    onPressed: () => context.go('/catalog')),
                const SizedBox(height: 10),
                KButton(
                    label: 'Мои заказы',
                    kind: KButtonKind.ghost,
                    expanded: true,
                    onPressed: () => context.go('/account/orders')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
