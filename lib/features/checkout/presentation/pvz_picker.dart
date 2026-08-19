import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/widgets/k_button.dart';
import '../../../core/widgets/k_icons.dart';
import '../../../core/widgets/k_search_bar.dart';
import '../data/checkout_models.dart';

/// Выбор ПВЗ: вкладки «Список» (поиск по адресу/метро) и «Карта» (Яндекс.Карты JS API в WebView,
/// тот же ключ, что использует сайт). Список — полноценная альтернатива карте (a11y).
Future<PvzPoint?> showPvzPicker(
  BuildContext context, {
  required List<PvzPoint> points,
  required String yandexApiKey,
  required String cityName,
  PvzPoint? selected,
}) {
  return Navigator.of(context).push<PvzPoint>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => _PvzPickerScreen(
          points: points, apiKey: yandexApiKey, cityName: cityName, selected: selected),
    ),
  );
}

class _PvzPickerScreen extends StatefulWidget {
  const _PvzPickerScreen(
      {required this.points, required this.apiKey, required this.cityName, this.selected});
  final List<PvzPoint> points;
  final String apiKey;
  final String cityName;
  final PvzPoint? selected;

  @override
  State<_PvzPickerScreen> createState() => _PvzPickerScreenState();
}

class _PvzPickerScreenState extends State<_PvzPickerScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  final _search = TextEditingController();
  PvzPoint? _selected;
  String _q = '';

  @override
  void initState() {
    super.initState();
    _selected = widget.selected;
    _search.addListener(() => setState(() => _q = _search.text.trim().toLowerCase()));
  }

  @override
  void dispose() {
    _tabs.dispose();
    _search.dispose();
    super.dispose();
  }

  List<PvzPoint> get _filtered => _q.isEmpty
      ? widget.points
      : widget.points
          .where((p) =>
              p.address.toLowerCase().contains(_q) ||
              (p.metro ?? '').toLowerCase().contains(_q) ||
              p.code.toLowerCase().contains(_q))
          .toList();

  @override
  Widget build(BuildContext context) {
    final hasMap = widget.apiKey.isNotEmpty && widget.points.any((p) => p.latitude != null);
    return Scaffold(
      backgroundColor: KColors.bg,
      appBar: AppBar(
        title: Text('ПВЗ СДЭК · ${widget.cityName}'),
        bottom: hasMap
            ? TabBar(
                controller: _tabs,
                indicatorColor: KColors.forest,
                labelColor: KColors.forest,
                unselectedLabelColor: KColors.muted,
                labelStyle: KText.inter(14, weight: FontWeight.w600),
                tabs: const [Tab(text: 'Список'), Tab(text: 'Карта')],
              )
            : null,
      ),
      body: hasMap
          ? TabBarView(
              controller: _tabs,
              children: [
                _list(),
                _PvzMap(
                  apiKey: widget.apiKey,
                  points: widget.points,
                  selected: _selected,
                  onSelect: (p) => setState(() => _selected = p),
                ),
              ],
            )
          : _list(),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
            KSpace.page, 10, KSpace.page, 10 + MediaQuery.paddingOf(context).bottom),
        decoration: const BoxDecoration(
            color: KColors.paper, border: Border(top: BorderSide(color: KColors.line))),
        child: Row(
          children: [
            Expanded(
              child: _selected == null
                  ? Text('Выберите пункт выдачи — отметка на карте или из списка',
                      style: KText.small)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('ПВЗ СДЭК — ${_selected!.address}',
                            style: KText.inter(13.5, weight: FontWeight.w700),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                        Text(_selected!.workTime,
                            style: KText.inter(12, color: KColors.muted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
            ),
            const SizedBox(width: 12),
            KButton(
                label: 'Выбрать',
                onPressed: _selected == null ? null : () => Navigator.of(context).pop(_selected)),
          ],
        ),
      ),
    );
  }

  Widget _list() {
    final items = _filtered;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(KSpace.page, 12, KSpace.page, 8),
          child: KSearchBar(
              controller: _search,
              hint: 'Улица, метро или код ПВЗ',
              showButton: false,
              onClear: _search.clear),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(child: Text('Ничего не найдено', style: KText.muted))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(KSpace.page, 4, KSpace.page, 16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final p = items[i];
                    final sel = p.code == _selected?.code;
                    return Material(
                      color: sel ? KColors.selectedBg : KColors.paper,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: sel ? KColors.forest : KColors.line, width: 1.5),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selected = p);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              KIcon(KIcons.pin,
                                  size: 20, color: sel ? KColors.forest : KColors.muted),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.address,
                                        style: KText.inter(14, weight: FontWeight.w600)),
                                    Text(
                                      [
                                        if (p.metro != null && p.metro!.isNotEmpty) 'м. ${p.metro}',
                                        p.workTime
                                      ].where((s) => s.isNotEmpty).join(' · '),
                                      style: KText.small,
                                    ),
                                  ],
                                ),
                              ),
                              if (sel) const KIcon(KIcons.check, size: 20, color: KColors.forest),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Карта ПВЗ (Яндекс.Карты JS API 2.1) во встроенном WebView; выбор точки → JavaScriptChannel `Pvz`.
class _PvzMap extends StatefulWidget {
  const _PvzMap(
      {required this.apiKey, required this.points, required this.onSelect, this.selected});
  final String apiKey;
  final List<PvzPoint> points;
  final ValueChanged<PvzPoint> onSelect;
  final PvzPoint? selected;

  @override
  State<_PvzMap> createState() => _PvzMapState();
}

class _PvzMapState extends State<_PvzMap> with AutomaticKeepAliveClientMixin {
  late final WebViewController _web;
  bool _ready = false;
  bool _failed = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(KColors.thumb)
      ..addJavaScriptChannel(
        'Pvz',
        onMessageReceived: (m) {
          if (m.message == '__ready__') {
            setState(() => _ready = true);
            _pushPoints();
            return;
          }
          if (m.message == '__error__') {
            setState(() => _failed = true);
            return;
          }
          final p = widget.points.where((e) => e.code == m.message).firstOrNull;
          if (p != null) {
            HapticFeedback.selectionClick();
            widget.onSelect(p);
          }
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onWebResourceError: (e) {
            if (e.isForMainFrame ?? false) setState(() => _failed = true);
          },
        ),
      );
    _load();
  }

  Future<void> _load() async {
    final html = (await rootBundle.loadString('assets/map/pvz_map.html'))
        .replaceAll('__API_KEY__', widget.apiKey);
    await _web.loadHtmlString(html, baseUrl: '${Endpoints.baseUrl}/');
  }

  Future<void> _pushPoints() async {
    final data = jsonEncode(widget.points
        .where((p) => p.latitude != null && p.longitude != null)
        .map((p) => p.toMapJson())
        .toList());
    await _web.runJavaScript(
        'window.setPoints(${jsonEncode(data)}, ${jsonEncode(widget.selected?.code ?? '')})');
  }

  @override
  void didUpdateWidget(covariant _PvzMap old) {
    super.didUpdateWidget(old);
    if (_ready && old.selected?.code != widget.selected?.code) {
      _web.runJavaScript('window.selectPoint(${jsonEncode(widget.selected?.code ?? '')})');
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_failed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text('Карта недоступна. Выберите пункт выдачи из списка.',
              style: KText.muted, textAlign: TextAlign.center),
        ),
      );
    }
    return Stack(
      children: [
        WebViewWidget(controller: _web),
        if (!_ready)
          const ColoredBox(
            color: KColors.thumb,
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}
