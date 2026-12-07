import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:volugreen_mobile/core/api_client.dart';
import 'package:volugreen_mobile/core/auth_provider.dart';

const _organizer = {
  'id': 7,
  'username': 'komunitas@example.com',
  'role': 'organizer',
  'name': 'Komunitas Hijau',
  'organization_type': 'environmental_community',
  'organization_status': 'pending',
};

http.Response _json(Object value, [int status = 200]) =>
    http.Response(jsonEncode(value), status);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('pendaftaran menyimpan sesi dan profil penyelenggara', () async {
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/register/');
        expect(request.headers, isNot(contains('authorization')));
        expect(jsonDecode(request.body), containsPair('role', 'organizer'));
        return _json({'token': 'issued', 'user': _organizer}, 201);
      }),
    );
    final auth = AuthProvider(api);
    await auth.register({'role': 'organizer'});

    expect(auth.user?.organizationStatus, 'pending');
    expect(auth.user?.isOrganizer, isTrue);
    expect(
      (await SharedPreferences.getInstance()).getString('token'),
      'issued',
    );
  });

  test(
    'gagal memuat sesi sementara bisa dicoba lagi, lalu keluar tanpa koneksi',
    () async {
      SharedPreferences.setMockInitialValues({'token': 'stored'});
      final prefs = await SharedPreferences.getInstance();
      var unavailable = true;
      final api = ApiClient(
        client: MockClient((request) async {
          expect(request.headers['authorization'], 'Token stored');
          if (request.url.path.endsWith('/logout/') || unavailable) {
            throw http.ClientException('Offline');
          }
          return _json(_organizer);
        }),
      );
      final auth = AuthProvider(api);

      await auth.restore();
      expect(auth.ready, isTrue);
      expect(auth.restoreError, isNotNull);
      expect(prefs.getString('token'), 'stored');

      unavailable = false;
      await auth.restore();
      expect(auth.restoreError, isNull);
      expect(auth.loggedIn, isTrue);
      await auth.logout();
      expect(auth.loggedIn, isFalse);
      expect(prefs.getString('token'), isNull);
    },
  );

  test('401 untuk token lama tidak menghapus token pengganti', () async {
    SharedPreferences.setMockInitialValues({'token': 'old'});
    final oldRequest = Completer<http.Response>();
    final api = ApiClient(
      client: MockClient((request) async {
        final token = request.headers['authorization'];
        switch (request.url.path) {
          case '/api/v1/auth/me/':
            return token == 'Token old' ? _json(_organizer) : _json({}, 401);
          case '/api/v1/auth/password/':
            expect(token, 'Token old');
            expect(jsonDecode(request.body), {
              'old_password': 'KataSandiLama',
              'new_password1': 'KataSandiBaru',
              'new_password2': 'KataSandiBaru',
            });
            return _json({'token': 'rotated'});
          case '/api/v1/bookmarks/':
            expect(token, 'Token old');
            return oldRequest.future;
          default:
            fail('Rute tak terduga: ${request.url.path}');
        }
      }),
    );
    final auth = AuthProvider(api);
    final prefs = await SharedPreferences.getInstance();
    await auth.restore();

    final pending = expectLater(
      api.get('bookmarks/'),
      throwsA(isA<ApiException>()),
    );
    await auth.changePassword(
      'KataSandiLama',
      'KataSandiBaru',
      'KataSandiBaru',
    );
    oldRequest.complete(_json({}, 401));
    await pending;
    expect(auth.loggedIn, isTrue);
    expect(prefs.getString('token'), 'rotated');

    await expectLater(auth.refreshProfile(), throwsA(isA<ApiException>()));
    expect(auth.loggedIn, isFalse);
    expect(prefs.getString('token'), isNull);
  });
}
