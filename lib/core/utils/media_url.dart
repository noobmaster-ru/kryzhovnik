import '../api/endpoints.dart';

/// `/media/products/...` → абсолютный URL. Уже абсолютные — как есть.
String? mediaUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http://') || path.startsWith('https://')) return path;
  return '${Endpoints.baseUrl}${path.startsWith('/') ? '' : '/'}$path';
}
