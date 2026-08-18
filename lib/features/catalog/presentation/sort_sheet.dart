import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/widgets/k_icons.dart';
import '../data/catalog_models.dart';

Future<CatalogSort?> showSortSheet(BuildContext context, {required CatalogSort current}) {
  return showModalBottomSheet<CatalogSort>(
    context: context,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(KSpace.page, 0, KSpace.page, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
            child: Text('Сортировать', style: KText.h3),
          ),
          for (final s in CatalogSort.values)
            ListTile(
              onTap: () => Navigator.of(ctx).pop(s),
              minTileHeight: KSpace.touch,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KRadii.btn)),
              title: Text(s.label,
                  style: KText.inter(15, weight: s == current ? FontWeight.w700 : FontWeight.w500)),
              trailing:
                  s == current ? const KIcon(KIcons.check, size: 20, color: KColors.forest) : null,
              selected: s == current,
              selectedTileColor: KColors.selectedBg,
            ),
        ],
      ),
    ),
  );
}
