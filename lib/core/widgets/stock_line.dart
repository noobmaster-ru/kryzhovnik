import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';

/// «● В наличии · доставка от 2 дней» (сайт `.stock.in`).
class StockLine extends StatelessWidget {
  const StockLine({super.key, this.text = 'В наличии · доставка от 2 дней', this.low = false});
  final String text;
  final bool low;

  @override
  Widget build(BuildContext context) {
    final color = low ? KColors.clay : KColors.forest;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: KText.stock.copyWith(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
