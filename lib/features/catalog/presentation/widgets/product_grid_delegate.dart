import 'dart:math' as math;

import 'package:flutter/rendering.dart';

/// Высота текстовой части карточки товара (всё, что ниже квадратного превью).
const double kProductCardBodyExtent = 192;

/// Высота карточки при заданной ширине (превью 1:1 + тело).
double productCardHeight(double width) => width + kProductCardBodyExtent;

/// Грид карточек: колонки по maxCrossAxisExtent, высота = ширина + тело —
/// карточка никогда не переполняется независимо от ширины экрана.
class ProductGridDelegate extends SliverGridDelegate {
  const ProductGridDelegate({this.maxCrossAxisExtent = 240, this.spacing = 12});

  final double maxCrossAxisExtent;
  final double spacing;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final cross = constraints.crossAxisExtent;
    final count = math.max(1, ((cross + spacing) / (maxCrossAxisExtent + spacing)).ceil());
    final childCross = (cross - spacing * (count - 1)) / count;
    final childMain = productCardHeight(childCross);
    return SliverGridRegularTileLayout(
      crossAxisCount: count,
      mainAxisStride: childMain + spacing,
      crossAxisStride: childCross + spacing,
      childMainAxisExtent: childMain,
      childCrossAxisExtent: childCross,
      reverseCrossAxis: axisDirectionIsReversed(constraints.crossAxisDirection),
    );
  }

  @override
  bool shouldRelayout(covariant ProductGridDelegate old) =>
      old.maxCrossAxisExtent != maxCrossAxisExtent || old.spacing != spacing;
}
