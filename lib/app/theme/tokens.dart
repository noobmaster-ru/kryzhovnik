import 'package:flutter/material.dart';

/// Цвета сайта крыжовник.рф (см. docs/design-tokens.md).
abstract final class KColors {
  static const bg = Color(0xFFE8E1D2);
  static const paper = Color(0xFFFFFFFF);
  static const paper2 = Color(0xFFF7F5EF);
  static const ink = Color(0xFF2D2B26);
  static const muted = Color(0xFF7C7969);
  static const placeholder = Color(0xFF9AA094);
  static const oldPrice = Color(0xFFA7AB9F);
  static const line = Color(0xFFE7DDC7);
  static const line2 = Color(0xFFDDD2BA);
  static const forest = Color(0xFF5F7F39);
  static const forestDark = Color(0xFF4C6A2C);
  static const forestLight = Color(0xFF6F9147);
  static const clay = Color(0xFF6E476F);
  static const clayDark = Color(0xFF573A58);
  static const sage = Color(0xFFA8C27D);
  static const amber = Color(0xFFBF8A3A);
  static const thumb = Color(0xFFF3E6DF);
  static const selectedBg = Color(0xFFF1F6F0);
  static const heroEyebrow = Color(0xFFAECBB3);
  static const heroEm = Color(0xFFE7DDC7);
  static const heroText = Color(0xFFCDD9CD);
  static const heroPaper = Color(0xFFF4EFE2);
  static const clayText = Color(0xFFFDEEE4);
  static const footerText = Color(0xFFBCD1C1);
  static const navText = Color(0xFFEEF3E3);
  static const topbarText = Color(0xFFD6E6DA);
  static const skeleton = Color(0xFFEEE8D8);
  static const error = Color(0xFFB5532F);
  static const errorBg = Color(0xFFFDF0E3);

  /// Пастельные фоны превью товара (сайт: #f3e6df и соседние).
  static const thumbPalette = [
    Color(0xFFF3E6DF),
    Color(0xFFEEF3E6),
    Color(0xFFE7F0F7),
    Color(0xFFF7E2DA),
    Color(0xFFF4EFE2),
  ];
}

abstract final class KRadii {
  static const double r = 14;
  static const double rl = 22;
  static const double btn = 11;
  static const double input = 10;
  static const double chip = 20;
  static const double pill = 999;
}

abstract final class KSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;

  /// Горизонтальный отступ экрана (сайт: .wrap padding 14px на мобильном).
  static const double page = 14;

  /// Минимальный touch-target (Android 48dp / iOS 44pt).
  static const double touch = 48;
}

abstract final class KShadows {
  static const card = [
    BoxShadow(
      color: Color(0x522D2B26),
      blurRadius: 40,
      spreadRadius: -24,
      offset: Offset(0, 18),
    ),
  ];
  static const sm = [
    BoxShadow(
      color: Color(0x472D2B26),
      blurRadius: 18,
      spreadRadius: -12,
      offset: Offset(0, 6),
    ),
  ];
}
