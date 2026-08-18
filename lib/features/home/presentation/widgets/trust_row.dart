import 'package:flutter/material.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/theme/typography.dart';
import '../../../../core/widgets/k_icons.dart';

/// Полоса преимуществ сайта (`.trust`): горизонтальная лента.
class TrustRow extends StatelessWidget {
  const TrustRow({super.key});

  static const _items = [
    (KIcons.tag, 'Низкие цены', 'без наценок'),
    (KIcons.truck, 'Быстрая доставка', 'СДЭК за 2–5 дней'),
    (KIcons.globe, 'Отправляем', 'по всей России'),
    (KIcons.leaf, 'Поддержка', 'садоводов'),
    (KIcons.card, 'Удобная оплата', 'картой, СБП, при получении'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: KSpace.page),
        itemCount: _items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final (icon, title, sub) = _items[i];
          return Container(
            width: 150,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: KColors.paper,
              borderRadius: BorderRadius.circular(KRadii.r),
              border: Border.all(color: KColors.line),
            ),
            child: Row(
              children: [
                KIcon(icon, size: 30, color: KColors.forest),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: KText.inter(12.5, weight: FontWeight.w700, height: 1.2),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(sub,
                          style: KText.inter(11, color: KColors.muted, height: 1.25),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
