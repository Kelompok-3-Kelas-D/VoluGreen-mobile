import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:volugreen_mobile/core/api_client.dart';
import 'package:volugreen_mobile/core/auth_provider.dart';
import 'package:volugreen_mobile/main.dart';

void main() {
  /// Memompa aplikasi lalu menunggu layar pembuka selesai.
  Future<void> pumpApp(WidgetTester tester, AuthProvider auth) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ApiClient>.value(value: auth.api),
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ],
        child: const VoluGreenApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('tanpa sesi, aplikasi menampilkan layar masuk', (tester) async {
    final api = ApiClient();
    final auth = AuthProvider(api)..ready = true;
    await pumpApp(tester, auth);
    expect(find.text('VoluGreen'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Belum punya akun? Daftar'), findsOneWidget);
  });

  testWidgets('pendaftaran menampilkan validasi sesuai peran', (tester) async {
    tester.view.physicalSize = const Size(412, 840);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final auth = AuthProvider(ApiClient())..ready = true;
    await pumpApp(tester, auth);
    await tester.ensureVisible(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();

    final submit = find.widgetWithText(FilledButton, 'Daftar');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Setujui Syarat & Ketentuan untuk mendaftar'), findsOneWidget);
    expect(find.text('Kota domisili'), findsOneWidget);

    await tester.ensureVisible(find.text('Penyelenggara'));
    await tester.tap(find.text('Penyelenggara'));
    await tester.pumpAndSettle();
    expect(find.text('Nama organisasi'), findsOneWidget);
    expect(find.text('Jenis organisasi'), findsOneWidget);
    expect(find.text('Kota (opsional)'), findsOneWidget);
  });

  testWidgets('setelah daftar, layar masuk terisi email dan kata sandi', (tester) async {
    tester.view.physicalSize = const Size(412, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/register/');
        return http.Response(
          jsonEncode({
            'token': 'baru',
            'user': {'id': 9, 'username': 'sari@example.com', 'role': 'volunteer'},
          }),
          201,
        );
      }),
    );
    final auth = AuthProvider(api)..ready = true;
    await pumpApp(tester, auth);
    await tester.ensureVisible(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();

    Future<void> fill(String label, String value) async {
      final field = find.widgetWithText(TextFormField, label);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
    }

    await fill('Nama lengkap', 'Sari Hijau');
    await fill('Email', 'sari@example.com');
    await fill('Nomor HP', '+62 812 3456 7890');
    await fill('Kota domisili', 'Depok');
    await fill('Kata sandi (minimal 8 karakter)', 'RahasiaHijau8');
    await fill('Ulangi kata sandi', 'RahasiaHijau8');
    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.tap(find.byType(CheckboxListTile));
    final submit = find.widgetWithText(FilledButton, 'Daftar');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    // Kembali ke layar masuk tanpa sesi, dengan kredensial sudah terisi.
    expect(auth.user, isNull);
    expect(find.text('Masuk ke akunmu'), findsOneWidget);
    expect(find.text('sari@example.com'), findsOneWidget);
    final password = tester.widget<EditableText>(
      find.descendant(of: find.widgetWithText(TextFormField, 'Kata sandi'), matching: find.byType(EditableText)),
    );
    expect(password.controller.text, 'RahasiaHijau8');
  });

  testWidgets('sesi berakhir ketika pengguna menyimpan profil', (tester) async {
    tester.view.physicalSize = const Size(600, 840);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final api = ApiClient(
      client: MockClient((request) async {
        switch (request.url.path) {
          case '/api/v1/auth/login/':
            return http.Response(
              jsonEncode({
                'token': 'organizer-token',
                'user': {
                  'id': 7,
                  'role': 'organizer',
                  'username': 'organizer@example.com',
                  'name': 'Komunitas Hijau',
                  'phone_number': '081234567890',
                  'organization_type': 'campus',
                  'organization_status': 'pending',
                },
              }),
              200,
            );
          case '/api/v1/organizer/summary/':
            return http.Response(
              jsonEncode({
                'organization_status': 'pending',
                'total_kegiatan': 0,
                'draft': 0,
                'terbit': 0,
                'pendaftar_menunggu': 0,
                'perlu_laporan_dampak': 0,
              }),
              200,
            );
          case '/api/v1/auth/me/':
            expect(request.method, 'PATCH');
            expect(request.headers['authorization'], 'Token organizer-token');
            expect(jsonDecode(request.body), containsPair('organization_type', 'campus'));
            return http.Response('{"detail":"Token tidak valid."}', 401);
          default:
            return http.Response('[]', 200);
        }
      }),
    );
    final auth = AuthProvider(api)..ready = true;
    await pumpApp(tester, auth);

    await tester.enterText(find.widgetWithText(TextFormField, 'Email atau username'), 'organizer@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Kata sandi'), 'KataSandi');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard penyelenggara'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tab-Profil')));
    await tester.pumpAndSettle();
    expect(find.text('Menunggu verifikasi'), findsOneWidget);
    final editProfile = find.text('Ubah profil');
    await tester.ensureVisible(editProfile);
    await tester.pumpAndSettle();
    await tester.tap(editProfile);
    await tester.pumpAndSettle();
    final save = find.widgetWithText(FilledButton, 'Simpan');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Ubah profil'), findsNothing);
    expect(find.text('Masuk'), findsOneWidget);
    expect(auth.loggedIn, isFalse);
  });
}
