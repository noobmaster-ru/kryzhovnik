import 'dart:async';
import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_exception.dart';
import 'endpoints.dart';
import 'secure_cookie_storage.dart';

/// HTTP-клиент к `/fapi/*` сайта. Cookie-сессия (гостевая корзина, авторизация)
/// хранится в защищённом хранилище и переживает перезапуск приложения.
class ApiClient {
  ApiClient._(this._dio, this._jar);

  final Dio _dio;
  final CookieJar _jar;

  static Future<ApiClient> create({String baseUrl = Endpoints.baseUrl}) async {
    final jar = PersistCookieJar(storage: SecureCookieStorage());
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
        headers: {
          HttpHeaders.acceptHeader: 'application/json',
          HttpHeaders.userAgentHeader: 'KryzhovnikApp/1.0 (${Platform.operatingSystem})',
        },
        responseType: ResponseType.json,
        // Django отдаёт 4xx с телом {"error": code}; обрабатываем сами.
        validateStatus: (_) => true,
      ),
    );
    dio.interceptors.add(CookieManager(jar));
    dio.interceptors.add(_CsrfInterceptor(jar, baseUrl));
    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor(requestBody: false, responseBody: false));
    }
    return ApiClient._(dio, jar);
  }

  /// Для тестов.
  @visibleForTesting
  factory ApiClient.test(Dio dio) => ApiClient._(dio, CookieJar());

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final res = await _run(() => _dio.get<dynamic>(path, queryParameters: query));
    return _json(res);
  }

  Future<Map<String, dynamic>> post(
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final res = await _run(
      () => _dio.post<dynamic>(
        path,
        data: body ?? const <String, dynamic>{},
        options: Options(contentType: Headers.jsonContentType),
      ),
    );
    return _json(res);
  }

  Future<void> clearSession() => _jar.deleteAll();

  Future<Response<dynamic>> _run(Future<Response<dynamic>> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw _map(e);
    } on SocketException {
      throw const ApiException(ApiErrorKind.network);
    }
  }

  Map<String, dynamic> _json(Response<dynamic> res) {
    final status = res.statusCode ?? 0;
    final data = res.data;
    final map = data is Map<String, dynamic>
        ? data
        : data is Map
            ? Map<String, dynamic>.from(data)
            : <String, dynamic>{};
    if (status >= 200 && status < 300) return map;
    final code = map['error']?.toString() ?? map['detail']?.toString();
    final kind = switch (status) {
      401 || 403 => ApiErrorKind.auth,
      404 => ApiErrorKind.notFound,
      >= 400 && < 500 => ApiErrorKind.validation,
      >= 500 => ApiErrorKind.server,
      _ => ApiErrorKind.unknown,
    };
    throw ApiException(kind, status: status, code: code, message: code);
  }

  ApiException _map(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(ApiErrorKind.timeout);
      case DioExceptionType.connectionError:
        return const ApiException(ApiErrorKind.network);
      case DioExceptionType.badCertificate:
        return const ApiException(ApiErrorKind.network, message: 'Ошибка сертификата');
      case DioExceptionType.cancel:
        return const ApiException(ApiErrorKind.unknown, message: 'Запрос отменён');
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        if (e.error is SocketException) return const ApiException(ApiErrorKind.network);
        return ApiException(ApiErrorKind.unknown, message: e.message);
    }
  }
}

/// Django CSRF: если сервер выдал cookie `csrftoken`, дублируем её в заголовок
/// `X-CSRFToken` на POST — сайт этого не делает (эндпоинты csrf-exempt), но так
/// приложение переживёт включение CsrfViewMiddleware без изменений.
class _CsrfInterceptor extends Interceptor {
  _CsrfInterceptor(this._jar, this._baseUrl);
  final CookieJar _jar;
  final String _baseUrl;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.method == 'POST') {
      try {
        final cookies = await _jar.loadForRequest(Uri.parse(_baseUrl));
        final csrf = cookies.where((c) => c.name == 'csrftoken').firstOrNull;
        if (csrf != null) {
          options.headers['X-CSRFToken'] = csrf.value;
          options.headers[HttpHeaders.refererHeader] = '$_baseUrl/';
        }
      } catch (_) {}
    }
    handler.next(options);
  }
}

/// Инициализируется в main() до runApp (см. lib/main.dart).
final apiClientProvider = Provider<ApiClient>((ref) {
  throw UnimplementedError('apiClientProvider must be overridden in ProviderScope');
});
