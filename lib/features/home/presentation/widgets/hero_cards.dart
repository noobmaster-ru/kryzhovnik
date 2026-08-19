import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/theme/typography.dart';
import '../../../../core/widgets/k_icons.dart';

/// Hero-плитки главной: большая зелёная (каталог), clay (распродажа), светлая (советы).
class HeroCards extends StatelessWidget {
  const HeroCards({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _MainCard(onTap: () => context.go('/catalog')),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _SaleCard(onTap: () => context.go('/catalog?sale=1'))),
            const SizedBox(width: 12),
            Expanded(child: _BlogCard(onTap: () => context.push('/blog'))),
          ],
        ),
      ],
    );
  }
}

class _MainCard extends StatelessWidget {
  const _MainCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(KRadii.rl),
      child: Material(
        color: KColors.forestDark,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 272,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: 230,
                  child: Image(
                    image: AssetImage('assets/images/hero-main.webp'),
                    fit: BoxFit.cover,
                    alignment: Alignment.centerRight,
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        KColors.forestDark,
                        KColors.forestDark,
                        Color(0x804C6A2C),
                        Color(0x004C6A2C)
                      ],
                      stops: [0, 0.34, 0.6, 1],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'СЕЗОН 2026 · ПОСАДКА ОТКРЫТА',
                        style: KText.inter(11,
                            weight: FontWeight.w600,
                            color: KColors.heroEyebrow,
                            letterSpacing: 2,
                            height: 1.2),
                      ),
                      const SizedBox(height: 10),
                      Text.rich(
                        const TextSpan(
                          text: 'Всё для сада\n',
                          children: [
                            TextSpan(text: 'и огорода', style: TextStyle(color: KColors.heroEm))
                          ],
                        ),
                        style: KText.serif(27,
                            weight: FontWeight.w600, color: KColors.heroPaper, height: 1.04),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: 250,
                        child: Text(
                          'Проверенные семена, удобрения, средства защиты и товары для дачи. Доставка СДЭК по всей стране.',
                          style: KText.inter(13, color: KColors.heroText, height: 1.4),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: BoxDecoration(
                            color: KColors.clay, borderRadius: BorderRadius.circular(KRadii.btn)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Перейти в каталог',
                                style:
                                    KText.inter(14, weight: FontWeight.w700, color: Colors.white)),
                            const SizedBox(width: 8),
                            const KIcon(KIcons.arrowRight, size: 16, color: Colors.white),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SaleCard extends StatelessWidget {
  const _SaleCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(KRadii.rl),
      child: Material(
        color: KColors.clay,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 150,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const Image(
                    image: AssetImage('assets/images/hero-sale.webp'),
                    fit: BoxFit.cover,
                    alignment: Alignment.centerRight),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Color(0xEB6E476F), Color(0xC76E476F), Color(0x996E476F)],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ТОЛЬКО ДО ВОСКРЕСЕНЬЯ',
                            style: KText.inter(9.5,
                                weight: FontWeight.w600,
                                color: KColors.clayText.withValues(alpha: 0.75),
                                letterSpacing: 1.1,
                                height: 1.2),
                          ),
                          const SizedBox(height: 6),
                          Text('Скидки\nи акции',
                              style: KText.serif(19,
                                  weight: FontWeight.w600, color: KColors.clayText, height: 1.05)),
                        ],
                      ),
                      Row(
                        children: [
                          Flexible(
                              child: Text('Смотреть распродажу',
                                  style: KText.inter(12.5,
                                      weight: FontWeight.w600,
                                      color: KColors.clayText,
                                      height: 1.2),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: 4),
                          const KIcon(KIcons.arrowRight, size: 14, color: KColors.clayText),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BlogCard extends StatelessWidget {
  const _BlogCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF3EFE4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(KRadii.rl),
        side: const BorderSide(color: KColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 150,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const Positioned(
                right: -6,
                bottom: -4,
                width: 90,
                height: 90,
                child: Image(
                    image: AssetImage('assets/images/hero-basket.webp'),
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomRight),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ПОЛЕЗНОЕ',
                            style: KText.inter(9.5,
                                weight: FontWeight.w600,
                                color: KColors.muted,
                                letterSpacing: 1.1,
                                height: 1.2)),
                        const SizedBox(height: 6),
                        FractionallySizedBox(
                          widthFactor: 0.78,
                          child: Text('Хороший урожай начинается здесь',
                              style: KText.serif(15, weight: FontWeight.w600, height: 1.1),
                              maxLines: 3),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Flexible(
                            child: Text('Советы агронома',
                                style: KText.inter(12.5,
                                    weight: FontWeight.w600, color: KColors.forest, height: 1.2),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis)),
                        const SizedBox(width: 4),
                        const KIcon(KIcons.arrowRight, size: 14, color: KColors.forest),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
