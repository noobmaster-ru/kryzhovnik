import 'package:flutter/material.dart';

import 'tokens.dart';

/// Типографика сайта: Inter — текст, Rubik — заголовки (.serif).
abstract final class KText {
  static const String body = 'Inter';
  static const String heading = 'Rubik';

  static TextStyle serif(
    double size, {
    FontWeight weight = FontWeight.w500,
    Color color = KColors.ink,
    double height = 1.08,
  }) =>
      TextStyle(
        fontFamily: heading,
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: -0.01 * size,
      );

  static TextStyle inter(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = KColors.ink,
    double height = 1.5,
    double? letterSpacing,
  }) =>
      TextStyle(
        fontFamily: body,
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  /// h1 страницы (page-head h1: 22–28px)
  static final h1 = serif(24, weight: FontWeight.w600);

  /// h2 секции (cat-head h2: 24px на мобильном)
  static final h2 = serif(22, weight: FontWeight.w600);
  static final h3 = serif(19, weight: FontWeight.w600);
  static final cardTitle = inter(13.5, weight: FontWeight.w600, height: 1.32);
  static final cardDesc = inter(12, color: KColors.muted, height: 1.45);
  static final category = inter(
    10.5,
    color: KColors.muted,
    height: 1.2,
    letterSpacing: 0.84,
  );
  static final stock = inter(11.5, weight: FontWeight.w600, height: 1.2);
  static final priceCard = inter(16, weight: FontWeight.w800, height: 1.1);
  static final priceBig = inter(26, weight: FontWeight.w800, height: 1, letterSpacing: -0.5);
  static final unit = inter(11, color: KColors.muted, height: 1.2);
  static final button = inter(14.5, weight: FontWeight.w600, height: 1.2, color: Colors.white);
  static final badge =
      inter(10.5, weight: FontWeight.w700, height: 1.2, color: Colors.white, letterSpacing: 0.2);
  static final label = inter(12, weight: FontWeight.w600, color: KColors.muted, height: 1.2);
  static final muted = inter(13, color: KColors.muted);
  static final bodyText = inter(14);
  static final small = inter(12.5, color: KColors.muted);
}
