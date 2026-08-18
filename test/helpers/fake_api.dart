import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kryzhovnik_app/core/api/api_client.dart';
import 'package:kryzhovnik_app/core/cache/json_cache.dart';

typedef FakeHandler = Object Function(RequestOptions req);

/// Фейковый HTTP-адаптер: путь → JSON (или [FakeResponse] со статусом).
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.routes);
  final Map<String, FakeHandler> routes;
  final List<RequestOptions> calls = [];

  @override
  Future<ResponseBody> fetch(
      RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    calls.add(options);
    final key = '${options.method} ${options.path}';
    final handler = routes[key] ?? routes[options.path];
    if (handler == null) {
      return ResponseBody.fromString('{"error":"not_found"}', 404, headers: _json);
    }
    final res = handler(options);
    if (res is FakeResponse) {
      return ResponseBody.fromString(jsonEncode(res.body), res.status, headers: _json);
    }
    if (res is Exception) throw res;
    return ResponseBody.fromString(jsonEncode(res), 200, headers: _json);
  }

  static final _json = {
    Headers.contentTypeHeader: ['application/json']
  };

  @override
  void close({bool force = false}) {}
}

class FakeResponse {
  const FakeResponse(this.status, this.body);
  final int status;
  final Object body;
}

Object fixture(String name) => jsonDecode(File('test/fixtures/$name').readAsStringSync()) as Object;

ApiClient fakeApi(Map<String, FakeHandler> routes, {FakeAdapter? adapter}) {
  final dio = Dio(BaseOptions(
      baseUrl: 'https://test.local', validateStatus: (_) => true, responseType: ResponseType.json));
  dio.httpClientAdapter = adapter ?? FakeAdapter(routes);
  return ApiClient.test(dio);
}

/// Стандартный набор маршрутов для экранных тестов.
Map<String, FakeHandler> defaultRoutes() => {
      '/fapi/catalog/': (_) => fixture('catalog_page1.json'),
      '/fapi/categories/': (_) => fixture('categories.json'),
      '/fapi/product/4082/': (_) => fixture('product_4082.json'),
      '/fapi/product/4082/reviews/': (_) =>
          {'reviews': [], 'count': 0, 'avg': 0, 'authenticated': false, 'mine': null},
      '/fapi/cart/': (_) => fixture('cart.json'),
      '/fapi/favorites/': (_) => fixture('favorites_empty.json'),
      '/fapi/me/': (_) => fixture('me_guest.json'),
      '/fapi/checkout/options/': (_) => fixture('checkout_options.json'),
    };

List<Override> testOverrides(ApiClient api) => [
      apiClientProvider.overrideWithValue(api),
      jsonCacheProvider.overrideWithValue(MemoryJsonCache()),
    ];
