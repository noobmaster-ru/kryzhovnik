import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/widgets/k_button.dart';
import '../../../core/widgets/k_chip.dart';
import '../data/catalog_models.dart';

/// Шит фильтров как боковая панель сайта: цена от/до, категории (с количеством), бренды, объём.
Future<CatalogQuery?> showFiltersSheet(
  BuildContext context, {
  required CatalogQuery query,
  required CatalogPage? page,
  required List<Category> categories,
}) {
  return showModalBottomSheet<CatalogQuery>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (ctx, controller) => _FiltersBody(
        query: query,
        page: page,
        categories: categories,
        scrollController: controller,
      ),
    ),
  );
}

class _FiltersBody extends StatefulWidget {
  const _FiltersBody({
    required this.query,
    required this.page,
    required this.categories,
    required this.scrollController,
  });
  final CatalogQuery query;
  final CatalogPage? page;
  final List<Category> categories;
  final ScrollController scrollController;

  @override
  State<_FiltersBody> createState() => _FiltersBodyState();
}

class _FiltersBodyState extends State<_FiltersBody> {
  late CatalogQuery _q = widget.query;
  late final _min = TextEditingController(text: _q.priceMin?.toString() ?? '');
  late final _max = TextEditingController(text: _q.priceMax?.toString() ?? '');

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  CatalogQuery _result() {
    final min = int.tryParse(_min.text.trim());
    final max = int.tryParse(_max.text.trim());
    return _q.copyWith(priceMin: () => min, priceMax: () => max);
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    final brands = page?.brands ?? const <String>[];
    final volumes = page?.volumes ?? const <String>[];
    final floor = page?.priceFloor ?? 0;
    final ceil = page?.priceCeil ?? 0;
    final cats = [...widget.categories]..sort((a, b) => b.count.compareTo(a.count));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(KSpace.page + 4, 0, KSpace.page, 8),
          child: Row(
            children: [
              Text('Фильтры', style: KText.h3),
              const Spacer(),
              TextButton(
                onPressed: () {
                  setState(() {
                    _q = _q.clearFilters();
                    _min.clear();
                    _max.clear();
                  });
                },
                style: TextButton.styleFrom(foregroundColor: KColors.clay),
                child: const Text('Очистить'),
              ),
            ],
          ),
        ),
        const Divider(),
        Expanded(
          child: ListView(
            controller: widget.scrollController,
            padding: const EdgeInsets.fromLTRB(KSpace.page, 12, KSpace.page, 24),
            children: [
              _title('Цена, ₽', floor < ceil ? 'от $floor до $ceil' : null),
              Row(
                children: [
                  Expanded(child: _priceField(_min, 'от')),
                  const SizedBox(width: 10),
                  Expanded(child: _priceField(_max, 'до')),
                ],
              ),
              const SizedBox(height: 22),
              _title('Категории', null),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in cats)
                    KChip(
                      label: c.name,
                      count: c.count,
                      selected: _q.categories.contains(c.id),
                      onTap: () => setState(() {
                        final s = {..._q.categories};
                        s.contains(c.id) ? s.remove(c.id) : s.add(c.id);
                        _q = _q.copyWith(categories: s);
                      }),
                    ),
                ],
              ),
              if (brands.isNotEmpty) ...[
                const SizedBox(height: 22),
                _title('Бренды', null),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final b in brands)
                      KChip(
                        label: b,
                        selected: _q.brands.contains(b),
                        onTap: () => setState(() {
                          final s = {..._q.brands};
                          s.contains(b) ? s.remove(b) : s.add(b);
                          _q = _q.copyWith(brands: s);
                        }),
                      ),
                  ],
                ),
              ],
              if (volumes.isNotEmpty) ...[
                const SizedBox(height: 22),
                _title('Объём', null),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final v in volumes)
                      KChip(
                        label: '$v л',
                        selected: _q.volumes.contains(v),
                        onTap: () => setState(() {
                          final s = {..._q.volumes};
                          s.contains(v) ? s.remove(v) : s.add(v);
                          _q = _q.copyWith(volumes: s);
                        }),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 22),
              _title('Распродажа', null),
              SwitchListTile.adaptive(
                value: _q.sale,
                onChanged: (v) => setState(() => _q = _q.copyWith(sale: v)),
                contentPadding: EdgeInsets.zero,
                activeTrackColor: KColors.forest,
                title: Text('Только товары со скидкой', style: KText.bodyText),
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(
              KSpace.page, 12, KSpace.page, 12 + MediaQuery.paddingOf(context).bottom),
          decoration: const BoxDecoration(
            color: KColors.paper,
            border: Border(top: BorderSide(color: KColors.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: KButton(
                  label: 'Отмена',
                  kind: KButtonKind.ghost,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: KButton(
                  label: 'Применить',
                  onPressed: () => Navigator.of(context).pop(_result()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _title(String t, String? sub) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(t, style: KText.inter(14, weight: FontWeight.w700)),
            if (sub != null) ...[const SizedBox(width: 8), Text(sub, style: KText.small)],
          ],
        ),
      );

  Widget _priceField(TextEditingController c, String hint) => TextField(
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration:
            InputDecoration(hintText: hint, prefixText: '$hint  ', prefixStyle: KText.small),
      );
}
