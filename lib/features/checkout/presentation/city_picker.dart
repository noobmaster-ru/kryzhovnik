import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/widgets/k_icons.dart';
import '../../../core/widgets/k_search_bar.dart';
import '../data/checkout_models.dart';

/// Полноэкранный выбор города СДЭК: поиск с задержкой 350 мс (как на сайте).
Future<CdekCity?> showCityPicker(
  BuildContext context, {
  required Future<List<CdekCity>> Function(String q) search,
  String initial = '',
}) {
  return Navigator.of(context).push<CdekCity>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => _CityPickerScreen(search: search, initial: initial),
    ),
  );
}

class _CityPickerScreen extends StatefulWidget {
  const _CityPickerScreen({required this.search, required this.initial});
  final Future<List<CdekCity>> Function(String q) search;
  final String initial;

  @override
  State<_CityPickerScreen> createState() => _CityPickerScreenState();
}

class _CityPickerScreenState extends State<_CityPickerScreen> {
  final _c = TextEditingController();
  Timer? _debounce;
  List<CdekCity> _items = const [];
  bool _loading = false;
  int _req = 0;

  @override
  void initState() {
    super.initState();
    _c.addListener(_onChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _c.dispose();
    super.dispose();
  }

  void _onChanged() {
    _debounce?.cancel();
    final q = _c.text.trim();
    if (q.length < 2) {
      setState(() {
        _items = const [];
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final id = ++_req;
      try {
        final r = await widget.search(q);
        if (!mounted || id != _req) return;
        setState(() {
          _items = r;
          _loading = false;
        });
      } catch (_) {
        if (!mounted || id != _req) return;
        setState(() {
          _items = const [];
          _loading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KColors.bg,
      appBar: AppBar(title: const Text('Город доставки')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(KSpace.page),
            child: KSearchBar(
              controller: _c,
              autofocus: true,
              hint: 'Начните вводить город — например, Москва',
              showButton: false,
              onClear: _c.clear,
            ),
          ),
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: _items.isEmpty
                ? Center(
                    child: Text(
                      _c.text.trim().length < 2
                          ? 'Введите минимум 2 буквы'
                          : (_loading ? '' : 'Ничего не найдено'),
                      style: KText.muted,
                    ),
                  )
                : ListView.separated(
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => const Divider(indent: 16),
                    itemBuilder: (_, i) {
                      final c = _items[i];
                      return ListTile(
                        leading: const KIcon(KIcons.pin, size: 20, color: KColors.forest),
                        title: Text(c.city, style: KText.inter(15, weight: FontWeight.w600)),
                        subtitle: c.region.isEmpty ? null : Text(c.region, style: KText.small),
                        onTap: () => Navigator.of(context).pop(c),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
