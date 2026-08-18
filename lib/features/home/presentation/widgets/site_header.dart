import 'package:flutter/material.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/theme/typography.dart';
import '../../../../core/widgets/k_icons.dart';

/// Зелёная шапка сайта: логотип + название + «Москва · доставка СДЭК по всей России» + слот (поиск).
class SiteHeader extends StatelessWidget {
  const SiteHeader({super.key, this.child, this.compact = false});
  final Widget? child;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      padding: EdgeInsets.fromLTRB(KSpace.page, top + 10, KSpace.page, child == null ? 14 : 16),
      decoration: const BoxDecoration(
        color: KColors.forest,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(KRadii.rl)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration:
                    BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(11)),
                clipBehavior: Clip.antiAlias,
                padding: const EdgeInsets.all(4),
                child: const Image(
                    image: AssetImage('assets/images/logo_small.png'), fit: BoxFit.contain),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Крыжовник',
                        style: KText.serif(19, weight: FontWeight.w600, color: Colors.white)),
                    Text(
                      'товары для сада и огорода',
                      style: KText.inter(11.5, color: KColors.navText, height: 1.2),
                    ),
                  ],
                ),
              ),
              if (!compact)
                Row(
                  children: [
                    const KIcon(KIcons.pin, size: 14, color: KColors.topbarText),
                    const SizedBox(width: 4),
                    Text('Москва',
                        style: KText.inter(12, color: KColors.topbarText, weight: FontWeight.w500)),
                  ],
                ),
            ],
          ),
          if (!compact) ...[
            const SizedBox(height: 6),
            Text(
              'доставка СДЭК по всей России · картой, СБП, при получении',
              style: KText.inter(11.5, color: KColors.topbarText, height: 1.2),
            ),
          ],
          if (child != null) ...[const SizedBox(height: 12), child!],
        ],
      ),
    );
  }
}
