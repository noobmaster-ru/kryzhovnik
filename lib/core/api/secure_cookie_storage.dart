import 'dart:convert';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Хранилище cookie для [PersistCookieJar] поверх Keychain / EncryptedSharedPreferences.
/// Сессия Django (`sessionid`) — это по сути токен, поэтому в plain-файлах её не держим.
class SecureCookieStorage implements Storage {
  SecureCookieStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              // Android: EncryptedSharedPreferences/Keystore (по умолчанию в v10+).
              aOptions: AndroidOptions(),
              // iOS: доступно после первой разблокировки, без iCloud-миграции.
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
            );

  static const _indexKey = 'kz_cookie_index';
  static const _prefix = 'kz_cookie_';

  final FlutterSecureStorage _storage;
  final Set<String> _keys = {};
  bool _inited = false;

  @override
  Future<void> init(bool persistSession, bool ignoreExpires) async {
    if (_inited) return;
    final raw = await _storage.read(key: _indexKey);
    if (raw != null && raw.isNotEmpty) {
      _keys.addAll((jsonDecode(raw) as List).cast<String>());
    }
    _inited = true;
  }

  Future<void> _saveIndex() => _storage.write(key: _indexKey, value: jsonEncode(_keys.toList()));

  @override
  Future<String?> read(String key) => _storage.read(key: '$_prefix$key');

  @override
  Future<void> write(String key, String value) async {
    await _storage.write(key: '$_prefix$key', value: value);
    if (_keys.add(key)) await _saveIndex();
  }

  @override
  Future<void> delete(String key) async {
    await _storage.delete(key: '$_prefix$key');
    if (_keys.remove(key)) await _saveIndex();
  }

  @override
  Future<void> deleteAll(List<String> keys) async {
    for (final k in keys) {
      await _storage.delete(key: '$_prefix$k');
      _keys.remove(k);
    }
    await _saveIndex();
  }
}
