import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';
import 'k_icons.dart';

/// Степпер − 1 + . Кнопки 44×44 (touch-target), сайт: `.stepper` / `.qty`.
class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
    this.compact = false,
    this.enabled = true,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final bool compact;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 40.0 : KSpace.touch;
    Widget btn(String svg, VoidCallback? onTap, String label) => Semantics(
          button: true,
          label: label,
          child: SizedBox(
            width: size,
            height: size,
            child: Material(
              color: KColors.paper,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(compact ? 8 : 10),
                side: const BorderSide(color: KColors.line2, width: 1.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap == null
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        onTap();
                      },
                child: Center(
                  child: KIcon(
                    svg,
                    size: 18,
                    color: onTap == null ? KColors.line2 : KColors.ink,
                  ),
                ),
              ),
            ),
          ),
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        btn(KIcons.minus, enabled && value > min ? () => onChanged(value - 1) : null, 'Уменьшить'),
        SizedBox(
          width: compact ? 34 : 40,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: KText.inter(15, weight: FontWeight.w700),
          ),
        ),
        btn(KIcons.plus, enabled && value < max ? () => onChanged(value + 1) : null, 'Увеличить'),
      ],
    );
  }
}
