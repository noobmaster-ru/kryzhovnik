import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';

/// Мерцающий скелетон в цветах сайта.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.width, this.height = 14, this.radius = 8});
  const Skeleton.circle({super.key, double size = 40})
      : width = size,
        height = size,
        radius = 999;

  final double? width;
  final double height;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
        ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.55, end: 1.0)
          .animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: KColors.skeleton,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// Скелетон карточки товара (совпадает с ProductCard по размерам).
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: KColors.paper,
        borderRadius: BorderRadius.circular(KRadii.rl),
        border: Border.all(color: KColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(aspectRatio: 1, child: ColoredBox(color: KColors.thumb)),
          Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Skeleton(width: 60, height: 9),
                SizedBox(height: 10),
                Skeleton(height: 12),
                SizedBox(height: 6),
                Skeleton(width: 120, height: 12),
                SizedBox(height: 14),
                Skeleton(width: 90, height: 10),
                SizedBox(height: 14),
                Row(
                  children: [
                    Skeleton(width: 60, height: 18),
                    Spacer(),
                    Skeleton(width: 40, height: 40, radius: 11),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
