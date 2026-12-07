import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volugreen_mobile/widgets/surfaces.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:volugreen_mobile/core/api_client.dart';
import 'package:volugreen_mobile/core/auth_provider.dart';
import 'package:volugreen_mobile/core/models.dart';
import 'package:volugreen_mobile/screens/admin/activity_moderation_page.dart';
import 'package:volugreen_mobile/screens/admin/admin_shell.dart';
import 'package:volugreen_mobile/screens/admin/categories_page.dart';
import 'package:volugreen_mobile/screens/admin/organizations_page.dart';
import 'package:volugreen_mobile/screens/admin/report_form_screen.dart';
import 'package:volugreen_mobile/screens/admin/reports_page.dart';

import 'fake_backend.dart';

void main() {
  late FakeAdminBackend backend;
  late ApiClient api;

  setUp(() {
    backend = FakeAdminBackend();
    api = backend.client();
  });

  Future<void> pump(WidgetTester tester, Widget child, {bool wrapScaffold = true}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final auth = AuthProvider(api)
      ..ready = true
      ..user = AppUser(id: 1, username: 'admin', name: 'Admin', role: 'admin');
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ApiClient>.value(value: api),
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ],
        child: MaterialApp(home: wrapScaffold ? Scaffold(body: child) : child),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Permintaan tulis terakhir (POST/PUT/PATCH); setelahnya halaman memuat ulang dengan GET.
  http.Request lastWrite() => backend.requests.lastWhere((r) => r.method != 'GET');
  Map<String, dynamic> lastBody() => jsonDecode(lastWrite().body) as Map<String, dynamic>;

  testWidgets('dashboard menampilkan ringkasan, statistik, dan antrean', (tester) async {
    await pump(tester, const AdminShell(), wrapScaffold: false);
    expect(find.text('Ringkasan'), findsWidgets);
    expect(find.text('Menunggu keputusanmu'), findsOneWidget);
    expect(find.text('4'), findsWidgets);
    expect(find.text('Organisasi menunggu'), findsOneWidget);
    expect(find.text('Status data'), findsOneWidget);
    expect(find.text('2 total'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Komunitas Hijau'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Komunitas Hijau'), findsOneWidget);
    // Pintasan "Lihat semua" membuka halaman verifikasi.
    await tester.ensureVisible(find.text('Lihat semua').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat semua').first);
    await tester.pumpAndSettle();
    expect(find.text('Verifikasi organisasi'), findsOneWidget);
    expect(find.text('1 organisasi'), findsOneWidget);
  });

  testWidgets('navigasi bawah admin menampilkan badge antrean', (tester) async {
    await pump(tester, const AdminShell(), wrapScaffold: false);
    await tester.pumpAndSettle();
    final nav = find.byType(GlassTabBar);
    expect(find.descendant(of: nav, matching: find.byKey(const ValueKey('tab-Moderasi'))), findsOneWidget);
    expect(find.descendant(of: nav, matching: find.text('2')), findsWidgets); // badge kegiatan menunggu
    // Kategori dibuka dari kartu ringkasan sebagai halaman tersendiri.
    await tester.tap(find.text('Kategori aktif'));
    await tester.pumpAndSettle();
    expect(find.text('Kategori kegiatan'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Aksi bersih lingkungan'), findsOneWidget);
  });

  testWidgets('verifikasi organisasi lewat dialog konfirmasi', (tester) async {
    await pump(tester, const OrganizationsPage());
    expect(find.text('Komunitas Hijau'), findsOneWidget);
    expect(find.text('Bank Sampah Ceria'), findsNothing); // filter awal: menunggu
    await tester.tap(find.widgetWithText(FilledButton, 'Verifikasi'));
    await tester.pumpAndSettle();
    expect(find.text('Verifikasi?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Verifikasi').last);
    await tester.pumpAndSettle();
    expect(lastBody(), {'decision': 'approve'});
    expect(find.text('Komunitas Hijau terverifikasi.'), findsOneWidget);
    expect(find.text('Tidak ada organisasi pada status ini'), findsOneWidget);
  });

  testWidgets('filter & pencarian organisasi', (tester) async {
    await pump(tester, const OrganizationsPage());
    await tester.tap(find.widgetWithText(ChoiceChip, 'Semua'));
    await tester.pumpAndSettle();
    expect(backend.requests.last.url.query, isEmpty);
    expect(find.text('2 organisasi'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'jakarta');
    await tester.pumpAndSettle();
    expect(find.text('Bank Sampah Ceria'), findsOneWidget);
    expect(find.text('Komunitas Hijau'), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada hasil untuk "zzz"'), findsOneWidget);
  });

  testWidgets('detail organisasi di bottom sheet', (tester) async {
    await pump(tester, const OrganizationsPage());
    await tester.tap(find.text('Detail'));
    await tester.pumpAndSettle();
    expect(find.text('Email kontak'), findsOneWidget);
    expect(find.text('hijau@example.com'), findsWidgets);
  });

  testWidgets('tolak kegiatan antrean moderasi dengan catatan', (tester) async {
    await pump(tester, const ActivityModerationPage());
    expect(find.text('Tanam Mangrove'), findsOneWidget);
    expect(find.text('Antrean moderasi'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Tolak').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Lokasi tidak jelas');
    await tester.tap(find.widgetWithText(FilledButton, 'Tolak'));
    await tester.pumpAndSettle();
    expect(lastWrite().url.path, '/api/v1/admin/activities/moderation/5/decision/');
    expect(lastBody(), {'decision': 'reject', 'moderator_note': 'Lokasi tidak jelas'});
    expect(find.text('Kegiatan ditolak.'), findsOneWidget);
    expect(find.text('Tanam Mangrove'), findsNothing);
  });

  testWidgets('form kategori: validasi lokal lalu simpan', (tester) async {
    await pump(tester, const CategoriesPage());
    expect(find.text('2 kategori'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Nonaktif'));
    await tester.pumpAndSettle();
    expect(find.text('1 kategori'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Tambah kategori'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'abc');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Nama kategori minimal 5 karakter.'), findsOneWidget);
    final before = backend.requests.length;

    await tester.enterText(find.byType(TextFormField).first, 'Urban farming');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(backend.requests.length, before + 1);
    expect(find.text('Nama kategori sudah dipakai.'), findsOneWidget); // galat server

    await tester.enterText(find.byType(TextFormField).first, 'Tanam pohon');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Kategori ditambahkan.'), findsOneWidget);
    expect(backend.categories.any((c) => c['name'] == 'Tanam pohon'), isTrue);
  });

  testWidgets('hapus kategori yang masih dipakai menampilkan galat server', (tester) async {
    await pump(tester, const CategoriesPage());
    await tester.tap(find.byTooltip('Aksi kategori').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ya'));
    await tester.pumpAndSettle();
    expect(find.text('Kategori sudah dipakai kegiatan.'), findsOneWidget);
    expect(backend.categories.length, 2);
  });

  testWidgets('ubah status laporan', (tester) async {
    await pump(tester, const ReportsPage());
    expect(find.text('Kegiatan fiktif'), findsOneWidget);
    expect(find.text('Aplikasi lambat'), findsNothing); // filter awal: belum selesai
    await tester.tap(find.descendant(of: find.byType(SegmentedButton<String>), matching: find.text('Selesai')));
    await tester.pumpAndSettle();
    expect(lastBody(), {'status': 'resolved'});
    expect(find.text('Laporan ditandai "Selesai".'), findsOneWidget);
    expect(find.text('Kegiatan fiktif'), findsNothing);
  });

  testWidgets('form laporan pengguna: validasi lalu POST', (tester) async {
    await pump(tester, const ReportFormScreen(activityName: 'Bersih Ciliwung'), wrapScaffold: false);
    expect(find.text('Laporkan kegiatan'), findsOneWidget);
    await tester.tap(find.text('Kirim laporan'));
    await tester.pumpAndSettle();
    expect(find.text('Detail laporan wajib diisi.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, 'Lokasi kegiatan tidak ditemukan.');
    await tester.tap(find.text('Kirim laporan'));
    await tester.pumpAndSettle();
    expect(lastBody(), {
      'subject': '[Kegiatan bermasalah] Bersih Ciliwung',
      'details': 'Lokasi kegiatan tidak ditemukan.',
    });
    expect(backend.reports.length, 3);
  });

  testWidgets('galat jaringan menampilkan tombol coba lagi', (tester) async {
    backend.down = true;
    await pump(tester, const ReportsPage());
    expect(find.text('Coba lagi'), findsOneWidget);
    backend.down = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Kegiatan fiktif'), findsOneWidget);
  });
}
