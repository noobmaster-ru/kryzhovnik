import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';
import 'k_icons.dart';

/// Чип фильтра/категории (сайт `.chip`). Высота 40 → с отступами touch ≥ 48.
class KChip extends StatelessWidget {
  const KChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.onRemove,
    this.count,
    this.leading,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;
  final int? count;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? KColors.forest : KColors.paper;
    final fg = selected ? Colors.white : KColors.ink;
    return Semantics(
      selected: selected,
      button: onTap != null,
      label: label,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KRadii.chip),
          side: BorderSide(color: selected ? KColors.forest : KColors.line2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.only(
              left: 13,
              right: onRemove != null ? 6 : 13,
              top: 10,
              bottom: 10,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 7)],
                Text(label,
                    style: KText.inter(12.5, weight: FontWeight.w600, color: fg, height: 1.2)),
                if (count != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    '$count',
                    style: KText.inter(
                      11.5,
                      weight: FontWeight.w600,
                      color: selected ? Colors.white70 : KColors.muted,
                      height: 1.2,
                    ),
                  ),
                ],
                if (onRemove != null) ...[
                  const SizedBox(width: 7),
                  InkWell(
                    onTap: onRemove,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: selected ? Colors.white24 : KColors.paper2,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: KIcon(KIcons.close,
                            size: 12, color: selected ? Colors.white : KColors.muted),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
