import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'theme/theme.dart';

class KryzhovnikApp extends ConsumerWidget {
  const KryzhovnikApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Крыжовник',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: router,
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        // Ограничиваем масштаб системного шрифта, чтобы вёрстка не ломалась,
        // но крупный текст (a11y) оставался доступен.
        final mq = MediaQuery.of(context);
        final scale = mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.4);
        return MediaQuery(data: mq.copyWith(textScaler: scale), child: child!);
      },
    );
  }
}
