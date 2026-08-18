import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';

enum KBadgeKind { hit, sale, newItem, count }

/// `.bdg` сайта: hit (forest), sale (clay), new (amber). Пилюля 999.
class KBadge extends StatelessWidget {
  const KBadge(this.text, {super.key, this.kind = KBadgeKind.hit});

  final String text;
  final KBadgeKind kind;

  @override
  Widget build(BuildContext context) {
    final bg = switch (kind) {
      KBadgeKind.hit => KColors.forest,
      KBadgeKind.sale => KColors.clay,
      KBadgeKind.newItem => KColors.amber,
      KBadgeKind.count => KColors.clay,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(KRadii.pill),
      ),
      child: Text(text, style: KText.badge),
    );
  }
}

/// Круглый счётчик на иконке корзины (`.act .bdg`).
class KCountBadge extends StatelessWidget {
  const KCountBadge(this.count, {super.key});
  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    return Container(
      constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: KColors.clay,
        borderRadius: BorderRadius.circular(9),
      ),
      alignment: Alignment.center,
      child: Text(
        count > 99 ? '99+' : '$count',
        style: KText.inter(10, weight: FontWeight.w700, color: Colors.white, height: 1.2),
      ),
    );
  }
}
