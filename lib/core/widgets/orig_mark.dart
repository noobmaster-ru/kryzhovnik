import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';

/// «✓ Оригинал» — зелёная галочка в круге (сайт `.orig`).
class OrigMark extends StatelessWidget {
  const OrigMark({super.key, this.fontSize = 10});
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final iconSize = fontSize * 1.25;
    return Tooltip(
      message: 'Оригинальный товар — гарантия подлинности',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: iconSize,
            height: iconSize,
            decoration: const BoxDecoration(color: KColors.forest, shape: BoxShape.circle),
            child: Icon(Icons.check_rounded, size: iconSize * 0.75, color: Colors.white),
          ),
          const SizedBox(width: 3),
          Text(
            'Оригинал',
            style: KText.inter(fontSize, weight: FontWeight.w700, color: KColors.forest, height: 1),
          ),
        ],
      ),
    );
  }
}
