import 'package:flutter/material.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/theme/typography.dart';
import '../../../../core/widgets/k_icons.dart';

/// Полоса преимуществ сайта (`.trust`): на мобильном — сетка 2 колонки,
/// иконка над жирным заголовком, тонкие линии сверху/снизу и между колонками.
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
    final rows = <Widget>[];
    for (var i = 0; i < _items.length; i += 2) {
      final left = _items[i];
      final right = i + 1 < _items.length ? _items[i + 1] : null;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _Item(left)),
              if (right != null)
                Expanded(
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      border: Border(left: BorderSide(color: KColors.line)),
                    ),
                    child: _Item(right),
                  ),
                )
              else
                const Expanded(child: SizedBox.shrink()),
            ],
          ),
        ),
      );
    }
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: KColors.line),
          bottom: BorderSide(color: KColors.line),
        ),
      ),
      child: Column(children: rows),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item(this.item);
  final (String, String, String) item;

  @override
  Widget build(BuildContext context) {
    final (icon, title, sub) = item;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          KIcon(icon, size: 34, color: KColors.forest),
          const SizedBox(height: 8),
          Text(
            title,
            style: KText.inter(13.5, weight: FontWeight.w700, height: 1.2),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(sub,
              style: KText.inter(11.5, color: KColors.muted, height: 1.25),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
