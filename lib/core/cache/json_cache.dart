import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// Кэш JSON-ответов (offline «показать что было»). Данные не чувствительные (каталог, товары).
abstract class JsonCache {
  Future<void> put(String key, Map<String, dynamic> json);

  /// Возвращает данные и время записи или null.
  Future<CacheEntry?> get(String key);

  Future<void> clear();
}

class CacheEntry {
  const CacheEntry(this.data, this.savedAt);
  final Map<String, dynamic> data;
  final DateTime savedAt;
}

/// Файловый кэш в cache-директории приложения (ключ → файл).
class FileJsonCache implements JsonCache {
  FileJsonCache(this._dir);

  final Directory _dir;

  static Future<FileJsonCache> create() async {
    final base = await getApplicationCacheDirectory();
    final dir = Directory('${base.path}/json_cache');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return FileJsonCache(dir);
  }

  File _file(String key) => File('${_dir.path}/${_hash(key)}.json');

  static String _hash(String s) {
    // FNV-1a 64 — достаточно для имени файла.
    var h = 0xcbf29ce484222325;
    for (final c in utf8.encode(s)) {
      h ^= c;
      h = (h * 0x100000001b3) & 0xFFFFFFFFFFFFFFFF;
    }
    return h.toRadixString(16);
  }

  @override
  Future<void> put(String key, Map<String, dynamic> json) async {
    try {
      final env = {'ts': DateTime.now().millisecondsSinceEpoch, 'data': json};
      await _file(key).writeAsString(jsonEncode(env), flush: true);
    } catch (_) {
      // кэш — best effort
    }
  }

  @override
  Future<CacheEntry?> get(String key) async {
    try {
      final f = _file(key);
      if (!f.existsSync()) return null;
      final env = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      return CacheEntry(
        Map<String, dynamic>.from(env['data'] as Map),
        DateTime.fromMillisecondsSinceEpoch(env['ts'] as int),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clear() async {
    try {
      if (_dir.existsSync()) await _dir.delete(recursive: true);
      _dir.createSync(recursive: true);
    } catch (_) {}
  }
}

/// Кэш в памяти — для тестов и как запасной вариант, если файловая система недоступна.
class MemoryJsonCache implements JsonCache {
  final Map<String, CacheEntry> _m = {};

  @override
  Future<void> put(String key, Map<String, dynamic> json) async {
    _m[key] = CacheEntry(Map<String, dynamic>.from(json), DateTime.now());
  }

  @override
  Future<CacheEntry?> get(String key) async => _m[key];

  @override
  Future<void> clear() async => _m.clear();
}

final jsonCacheProvider = Provider<JsonCache>((ref) {
  throw UnimplementedError('jsonCacheProvider must be overridden in ProviderScope');
});
