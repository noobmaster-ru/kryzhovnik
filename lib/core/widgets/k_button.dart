import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';

enum KButtonKind { primary, clay, ghost }

/// Кнопка сайта `.btn` (primary forest / .clay / .ghost). Высота ≥ 48 — touch-target.
class KButton extends StatelessWidget {
  const KButton({
    super.key,
    required this.label,
    this.onPressed,
    this.kind = KButtonKind.primary,
    this.icon,
    this.trailing,
    this.expanded = false,
    this.loading = false,
    this.height = KSpace.touch,
    this.haptic = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final KButtonKind kind;
  final Widget? icon;
  final Widget? trailing;
  final bool expanded;
  final bool loading;
  final double height;
  final bool haptic;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, side) = switch (kind) {
      KButtonKind.primary => (KColors.forest, Colors.white, BorderSide.none),
      KButtonKind.clay => (KColors.clay, Colors.white, BorderSide.none),
      KButtonKind.ghost => (
          KColors.paper,
          KColors.ink,
          const BorderSide(color: KColors.line2, width: 1.5),
        ),
    };
    final disabled = onPressed == null || loading;
    final child = Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        else if (icon != null)
          IconTheme(data: IconThemeData(color: fg, size: 18), child: icon!),
        if (loading || icon != null) const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            style: KText.button.copyWith(color: fg),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          IconTheme(data: IconThemeData(color: fg, size: 18), child: trailing!),
        ],
      ],
    );
    return SizedBox(
      height: height,
      width: expanded ? double.infinity : null,
      child: Material(
        color: disabled ? bg.withValues(alpha: 0.55) : bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KRadii.btn),
          side: side,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: disabled
              ? null
              : () {
                  if (haptic) HapticFeedback.lightImpact();
                  onPressed!();
                },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Квадратная иконка-кнопка (сайт: `.add` 44×44, `.fav` 34×34 → touch 48).
class KIconButton extends StatelessWidget {
  const KIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.size = 44,
    this.background = KColors.paper2,
    this.border = const BorderSide(color: KColors.line2),
    this.radius = KRadii.btn,
    this.haptic = true,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final double size;
  final Color background;
  final BorderSide border;
  final double radius;
  final bool haptic;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: SizedBox(
        width: size,
        height: size,
        child: Material(
          color: background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side: border,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed == null
                ? null
                : () {
                    if (haptic) HapticFeedback.selectionClick();
                    onPressed!();
                  },
            child: Center(child: icon),
          ),
        ),
      ),
    );
  }
}
