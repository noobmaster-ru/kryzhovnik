import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';
import 'typography.dart';

ThemeData buildAppTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: KColors.forest,
    onPrimary: Colors.white,
    secondary: KColors.clay,
    onSecondary: Colors.white,
    error: KColors.error,
    onError: Colors.white,
    surface: KColors.paper,
    onSurface: KColors.ink,
    surfaceContainerHighest: KColors.paper2,
    outline: KColors.line2,
    outlineVariant: KColors.line,
    tertiary: KColors.sage,
    onTertiary: KColors.ink,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: KColors.bg,
    fontFamily: KText.body,
    splashFactory: InkSparkle.splashFactory,
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: KText.body,
      bodyColor: KColors.ink,
      displayColor: KColors.ink,
    ),
    appBarTheme: AppBarTheme(
      // Шапка сайта на мобильном — светлая (paper) с тонкой линией снизу.
      backgroundColor: KColors.paper,
      foregroundColor: KColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: KText.serif(19, weight: FontWeight.w600, color: KColors.ink),
      iconTheme: const IconThemeData(color: KColors.ink),
      shape: const Border(bottom: BorderSide(color: KColors.line)),
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    cardTheme: CardThemeData(
      color: KColors.paper,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(KRadii.rl),
        side: const BorderSide(color: KColors.line),
      ),
    ),
    dividerTheme: const DividerThemeData(color: KColors.line, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: KColors.paper2,
      hintStyle: KText.inter(14, color: KColors.oldPrice),
      labelStyle: KText.label,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(KRadii.input),
        borderSide: const BorderSide(color: KColors.line2, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(KRadii.input),
        borderSide: const BorderSide(color: KColors.line2, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(KRadii.input),
        borderSide: const BorderSide(color: KColors.forest, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(KRadii.input),
        borderSide: const BorderSide(color: KColors.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(KRadii.input),
        borderSide: const BorderSide(color: KColors.error, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: KColors.forest,
        foregroundColor: Colors.white,
        minimumSize: const Size(KSpace.touch, KSpace.touch),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        textStyle: KText.button,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KRadii.btn)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: KColors.ink,
        backgroundColor: KColors.paper,
        minimumSize: const Size(KSpace.touch, KSpace.touch),
        side: const BorderSide(color: KColors.line2, width: 1.5),
        textStyle: KText.button.copyWith(color: KColors.ink),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KRadii.btn)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: KColors.forest,
        minimumSize: const Size(KSpace.touch, KSpace.touch),
        textStyle: KText.inter(13.5, weight: FontWeight.w600),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: KColors.paper,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(KRadii.rl)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: KColors.paper,
      surfaceTintColor: Colors.transparent,
      indicatorColor: KColors.selectedBg,
      height: 64,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => KText.inter(
          11,
          weight: FontWeight.w600,
          color: states.contains(WidgetState.selected) ? KColors.forest : KColors.muted,
          height: 1.2,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? KColors.forest : KColors.muted,
          size: 24,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: KColors.ink,
      contentTextStyle: KText.inter(13.5, color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KRadii.r)),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: KColors.paper,
      side: const BorderSide(color: KColors.line2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KRadii.chip)),
      labelStyle: KText.inter(12.5, weight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: KColors.forest),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      },
    ),
  );
}
