import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kryzhovnik_app/core/api/api_exception.dart';

import '../helpers/fake_api.dart';

void main() {
  test('GET returns json map', () async {
    final api = fakeApi({
      '/fapi/me/': (_) => {'authenticated': false}
    });
    final j = await api.get('/fapi/me/');
    expect(j['authenticated'], isFalse);
  });

  test('POST sends json body and maps 4xx error code', () async {
    final adapter = FakeAdapter({
      'POST /fapi/auth/login/': (_) => const FakeResponse(400, {'error': 'email_not_confirmed'}),
    });
    final api = fakeApi({}, adapter: adapter);
    await expectLater(
      api.post('/fapi/auth/login/', {'email': 'a@b.c', 'password': 'x'}),
      throwsA(isA<ApiException>()
          .having((e) => e.code, 'code', 'email_not_confirmed')
          .having((e) => e.kind, 'kind', ApiErrorKind.validation)),
    );
    expect(adapter.calls.single.data, {'email': 'a@b.c', 'password': 'x'});
    expect(adapter.calls.single.contentType, contains('application/json'));
  });

  test('maps 401/403 to auth, 404 to notFound, 500 to server', () async {
    final api = fakeApi({
      '/a': (_) => const FakeResponse(403, {}),
      '/b': (_) => const FakeResponse(404, {}),
      '/c': (_) => const FakeResponse(500, {}),
    });
    await expectLater(api.get('/a'),
        throwsA(isA<ApiException>().having((e) => e.kind, 'kind', ApiErrorKind.auth)));
    await expectLater(api.get('/b'),
        throwsA(isA<ApiException>().having((e) => e.kind, 'kind', ApiErrorKind.notFound)));
    await expectLater(api.get('/c'),
        throwsA(isA<ApiException>().having((e) => e.kind, 'kind', ApiErrorKind.server)));
  });

  test('connection errors become offline ApiException', () async {
    final api = fakeApi({
      '/x': (req) => DioException.connectionError(requestOptions: req, reason: 'no net'),
    });
    await expectLater(
      api.get('/x'),
      throwsA(isA<ApiException>().having((e) => e.isOffline, 'isOffline', isTrue)),
    );
  });
}
