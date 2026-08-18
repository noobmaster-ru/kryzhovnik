import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Иконки сайта (те же SVG-path'ы, что в вёрстке крыжовник.рф).
abstract final class KIcons {
  static const String _h =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none">';
  static const String _e = '</svg>';

  static const search =
      '$_h<circle cx="11" cy="11" r="7" stroke="currentColor" stroke-width="1.8"/><path d="m20 20-3-3" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>$_e';
  static const user =
      '$_h<circle cx="12" cy="8" r="4" stroke="currentColor" stroke-width="1.6"/><path d="M4 20c0-4 3.6-6 8-6s8 2 8 6" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/>$_e';
  static const heart =
      '$_h<path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10Z" stroke="currentColor" stroke-width="1.6"/>$_e';
  static const heartFilled =
      '$_h<path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10Z" fill="currentColor" stroke="currentColor" stroke-width="1.6"/>$_e';
  static const cart =
      '$_h<path d="M5 7h14l-1.2 9.4a2 2 0 0 1-2 1.6H8.2a2 2 0 0 1-2-1.6L5 7Zm3 0a4 4 0 0 1 8 0" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>$_e';
  static const plus =
      '$_h<path d="M12 6v12M6 12h12" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>$_e';
  static const minus =
      '$_h<path d="M6 12h12" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>$_e';
  static const arrowRight =
      '$_h<path d="M5 12h14m-6-6 6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>$_e';
  static const pin =
      '$_h<path d="M12 21s-7-5.6-7-11a7 7 0 1 1 14 0c0 5.4-7 11-7 11Z" stroke="currentColor" stroke-width="1.6"/><circle cx="12" cy="10" r="2.4" stroke="currentColor" stroke-width="1.6"/>$_e';
  static const check =
      '$_h<path d="m5 12 4.5 4.5L19 7" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>$_e';
  static const close =
      '$_h<path d="M6 6l12 12M18 6 6 18" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>$_e';
  static const home =
      '$_h<path d="M4 11.5 12 5l8 6.5V19a1 1 0 0 1-1 1h-4.5v-5h-5v5H5a1 1 0 0 1-1-1v-7.5Z" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round"/>$_e';
  static const catalog =
      '$_h<rect x="4" y="4" width="7" height="7" rx="2" stroke="currentColor" stroke-width="1.7"/><rect x="13" y="4" width="7" height="7" rx="2" stroke="currentColor" stroke-width="1.7"/><rect x="4" y="13" width="7" height="7" rx="2" stroke="currentColor" stroke-width="1.7"/><rect x="13" y="13" width="7" height="7" rx="2" stroke="currentColor" stroke-width="1.7"/>$_e';
  static const filter =
      '$_h<path d="M4 6h16M7 12h10M10 18h4" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>$_e';
  static const sort =
      '$_h<path d="M7 5v14m0 0-3-3m3 3 3-3M17 19V5m0 0-3 3m3-3 3 3" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>$_e';
  static const star =
      '$_h<path d="m12 3 2.6 5.6 6 .8-4.4 4.2 1.1 6L12 17l-5.3 2.6 1.1-6L3.4 9.4l6-.8L12 3Z" fill="currentColor"/>$_e';
  static const chat =
      '$_h<path d="M4 6.5A2.5 2.5 0 0 1 6.5 4h11A2.5 2.5 0 0 1 20 6.5v8a2.5 2.5 0 0 1-2.5 2.5H9l-4.2 3.2A.5.5 0 0 1 4 19.8V6.5Z" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round"/>$_e';
  static const truck =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="9" width="13" height="10" rx="1"/><path d="M16 12h4.7l3.8 3.3V19H16z"/><rect x="17.5" y="13" width="3.3" height="2.7" rx="0.4"/><circle cx="8.8" cy="21" r="2.1"/><circle cx="20.2" cy="21" r="2.1"/></svg>';
  static const leaf =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M16 10.5v9"/><path d="M16 8.5c-.7-1.4-1.8-2-2.7-1.8M16 8.5c.7-1.4 1.8-2 2.7-1.8"/><path d="M16 11C13 6.5 6.5 6 5 9c-1.1 2.2 1.6 3.9 4.8 4-3.2.6-5.2 3.8-3.5 5.8C7.9 20.6 13.5 19 16 14.5Z"/><path d="M16 11C19 6.5 25.5 6 27 9c1.1 2.2-1.6 3.9-4.8 4 3.2.6 5.2 3.8 3.5 5.8C24.1 20.6 18.5 19 16 14.5Z"/></svg>';
  static const card =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><rect x="11" y="6" width="17" height="11" rx="2"/><rect x="4" y="12" width="17" height="11" rx="2" fill="#e8e1d2"/><rect x="7" y="15.5" width="4" height="3.2" rx="0.7"/><path d="M15 18h4"/></svg>';
  static const globe =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><circle cx="16" cy="12" r="7"/><path d="M9 12h14M16 5c-2.5 2.5-2.5 11.5 0 14M16 5c2.5 2.5 2.5 11.5 0 14M8 25c2-3.5 5-5 8-5s6 1.5 8 5"/></svg>';
  static const tag =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M5 6h9l12 12-9 9L5 15V6Z"/><circle cx="10.5" cy="11.5" r="1.8"/></svg>';
  static const payCard =
      '$_h<rect x="3" y="5" width="18" height="14" rx="2.5" stroke="currentColor" stroke-width="1.7"/><path d="M3 9h18" stroke="currentColor" stroke-width="1.7"/>$_e';
  static const paySbp =
      '$_h<rect x="5" y="3" width="14" height="18" rx="2.5" stroke="currentColor" stroke-width="1.7"/><path d="M10 18h4" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"/>$_e';
  static const payCash =
      '$_h<path d="M4 8h16v9a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V8Z" stroke="currentColor" stroke-width="1.7"/><path d="M4 8l3-3h10l3 3" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round"/>$_e';
  static const exchange =
      '$_h<path d="M4 9a8 8 0 0 1 14-3l2 2M20 15a8 8 0 0 1-14 3l-2-2M18 4v4h-4M6 20v-4h4" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"/>$_e';
  static const sprout =
      '$_h<path d="M12 22c0-6 1-10 7-13-1 6-4 10-7 11m0 2c0-5-1-9-7-11 1 5 4 8 7 9" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>$_e';
  static const logout =
      '$_h<path d="M10 4H6a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h4M15 8l4 4-4 4M19 12H9" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"/>$_e';
  static const orders =
      '$_h<path d="M6 4h9l4 4v12a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1Z" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round"/><path d="M9 12h6M9 16h4" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"/>$_e';
  static const mail =
      '$_h<rect x="3" y="5" width="18" height="14" rx="2.5" stroke="currentColor" stroke-width="1.7"/><path d="m4 7 8 6 8-6" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round"/>$_e';
  static const telegram =
      '$_h<path d="M21.5 5.5 3.8 12.3c-1.2.5-1.2 1.2-.2 1.5l4.5 1.4 1.7 5.3c.2.6.5.7 1 .4l2.5-1.8 4.7 3.5c.9.5 1.5.2 1.7-.8l3.1-14.6c.3-1.3-.5-1.9-1.5-1.4Z" fill="currentColor"/>$_e';
  static const doc =
      '$_h<path d="M7 3h7l5 5v12a1 1 0 0 1-1 1H7a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1Z" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round"/><path d="M14 3v5h5" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round"/>$_e';
  static const chevronRight =
      '$_h<path d="m9 6 6 6-6 6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>$_e';
  static const menu =
      '$_h<path d="M4 7h16M4 12h16M4 17h16" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>$_e';
  static const send =
      '$_h<path d="M5 12h14m-6-6 6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>$_e';
  static const refresh =
      '$_h<path d="M20 12a8 8 0 1 1-2.3-5.7M20 4v5h-5" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>$_e';
  static const wifiOff =
      '$_h<path d="M2 8.5a15 15 0 0 1 20 0M5 12a10 10 0 0 1 14 0M8.5 15.5a5 5 0 0 1 7 0M12 19h.01M4 4l16 16" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>$_e';
}

/// Иконка из SVG-строки, окрашенная в [color] (заменяет currentColor).
class KIcon extends StatelessWidget {
  const KIcon(this.svg, {super.key, this.size = 22, this.color, this.semanticLabel});

  final String svg;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = color ?? DefaultTextStyle.of(context).style.color ?? const Color(0xFF2D2B26);
    return SvgPicture.string(
      svg.replaceAll('currentColor', _hex(c)),
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }

  static String _hex(Color c) {
    final v = c.toARGB32() & 0xFFFFFF;
    return '#${v.toRadixString(16).padLeft(6, '0')}';
  }
}
