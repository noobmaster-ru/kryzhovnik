import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/api/api_client.dart';
import 'core/cache/json_cache.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  final api = await ApiClient.create();
  JsonCache cache;
  try {
    cache = await FileJsonCache.create();
  } catch (_) {
    cache = MemoryJsonCache();
  }

  runApp(
    ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(api),
        jsonCacheProvider.overrideWithValue(cache),
      ],
      child: const KryzhovnikApp(),
    ),
  );
}
