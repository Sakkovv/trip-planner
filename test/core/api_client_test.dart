import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trip_planner/core/api/api_client.dart';
import 'package:trip_planner/core/api/api_exception.dart';
import 'package:trip_planner/core/storage/secure_store.dart';

void main() {
  test('attaches Bearer token from SecureStore and decodes JSON', () async {
    final store = FakeSecureStore();
    await store.writeToken('secret_jwt');
    String? sentAuth;
    final mock = MockClient((req) async {
      sentAuth = req.headers['Authorization'];
      return http.Response('{"ok": true}', 200);
    });

    final client = ApiClient(mock, host: 'example.com', secureStore: store);
    final res = await client.get('/ping');

    expect(sentAuth, 'Bearer secret_jwt');
    expect(res, {'ok': true});
  });

  test(
    'maps 401 to UnauthorizedException and 404 to NotFoundException',
    () async {
      final store = FakeSecureStore();
      final mock = MockClient((req) async {
        if (req.url.path == '/auth') return http.Response('', 401);
        return http.Response('', 404);
      });
      final client = ApiClient(mock, host: 'example.com', secureStore: store);

      await expectLater(
        client.get('/auth'),
        throwsA(isA<UnauthorizedException>()),
      );
      await expectLater(
        client.get('/missing'),
        throwsA(isA<NotFoundException>()),
      );
    },
  );

  test(
    'throws BadResponseException on invalid JSON and NoConnectionException on timeout',
    () async {
      final store = FakeSecureStore();
      final badJsonClient = ApiClient(
        MockClient((_) async => http.Response('not-json', 200)),
        host: 'example.com',
        secureStore: store,
      );
      await expectLater(
        badJsonClient.get('/bad'),
        throwsA(isA<BadResponseException>()),
      );

      final slowClient = ApiClient(
        MockClient(
          (_) => Future.delayed(
            const Duration(milliseconds: 200),
            () => http.Response('{}', 200),
          ),
        ),
        host: 'example.com',
        secureStore: store,
        timeout: const Duration(milliseconds: 20),
      );
      await expectLater(
        slowClient.get('/slow'),
        throwsA(isA<NoConnectionException>()),
      );
    },
  );
}
