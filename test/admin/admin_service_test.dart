import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:volugreen_mobile/core/api_client.dart';
import 'package:volugreen_mobile/screens/admin/admin_models.dart';
import 'package:volugreen_mobile/screens/admin/admin_service.dart';

import 'fake_backend.dart';

void main() {
  late FakeAdminBackend backend;
  late AdminService service;

  setUp(() {
    backend = FakeAdminBackend();
    service = AdminService(backend.client());
  });

  Map<String, dynamic> lastBody() => jsonDecode(backend.requests.last.body) as Map<String, dynamic>;

  group('model', () {
    test('Organization.fromJson membaca semua kolom dan tanggal', () {
      final o = Organization.fromJson(backend.organizations[1]);
      expect(o.name, 'Bank Sampah Ceria');
      expect(o.isVerified, isTrue);
      expect(o.verifiedBy, 'admin');
      expect(o.submittedAt, isNotNull);
      expect(o.website, 'https://ceria.id');
    });

    test('ModerationItem menangani tanggal & kategori kosong dari antrean moderasi', () {
      final m = ModerationItem.fromJson(backend.activities[1]);
      expect(m.fromOrganizer, isFalse);
      expect(m.eventDate, isNull);
      expect(m.category, isNull);
      expect(m.key, 'moderation-5');
      expect(m.statusLabel, 'Menunggu');
      expect(formatAdminDate(m.eventDate), '-');
    });

    test('kunci ModerationItem unik walau id dua sumber sama', () {
      final keys = backend.activities.map((j) => ModerationItem.fromJson(j).key).toSet();
      expect(keys.length, 2);
    });

    test('AdminSummary.totalTindakan menjumlahkan antrean', () {
      final s = AdminSummary.fromJson(
          {'kategori_aktif': 4, 'organisasi_menunggu': 1, 'kegiatan_menunggu': 2, 'laporan_terbuka': 3});
      expect(s.totalTindakan, 6);
    });

    test('UserReport.isOpen benar untuk open/reviewing', () {
      expect(UserReport.fromJson(backend.reports[0]).isOpen, isTrue);
      expect(UserReport.fromJson(backend.reports[1]).isOpen, isFalse);
    });
  });

  group('validasi lokal sama dengan server', () {
    test('nama kategori', () {
      expect(CategoryRules.validateName(''), isNotNull);
      expect(CategoryRules.validateName('   '), isNotNull);
      expect(CategoryRules.validateName('abcd'), contains('minimal 5'));
      expect(CategoryRules.validateName('a' * 81), contains('maksimal 80'));
      expect(CategoryRules.validateName('Tanam pohon'), isNull);
    });

    test('laporan', () {
      expect(ReportRules.validateSubject(''), isNotNull);
      expect(ReportRules.validateSubject('Spam'), isNull);
      expect(ReportRules.validateDetails('pendek'), isNotNull);
      expect(ReportRules.validateDetails('Lokasi kegiatan tidak ditemukan'), isNull);
    });
  });

  group('endpoint', () {
    test('GET admin/summary/', () async {
      final s = await service.summary();
      expect(backend.requests.single.url.path, '/api/v1/admin/summary/');
      expect(backend.requests.single.headers['Authorization'], 'Token test-token');
      expect(s.organisasiMenunggu, 1);
      expect(s.kegiatanMenunggu, 2);
      expect(s.laporanTerbuka, 1);
      expect(s.kategoriAktif, 1);
    });

    test('GET admin/categories/ memuat kategori aktif & nonaktif', () async {
      final list = await service.categories();
      expect(list.map((c) => c.isActive), [true, false]);
    });

    test('POST admin/categories/ mengirim nama yang sudah di-trim', () async {
      final c = await service.createCategory(name: '  Tanam pohon  ', description: 'x');
      expect(backend.requests.last.method, 'POST');
      expect(lastBody(), {'name': 'Tanam pohon', 'description': 'x', 'is_active': true});
      expect(c.name, 'Tanam pohon');
    });

    test('POST admin/categories/ meneruskan galat validasi server', () async {
      expect(
        () => service.createCategory(name: 'Urban farming'),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Nama kategori sudah dipakai.')),
      );
    });

    test('PUT admin/categories/<id>/', () async {
      final c = await service.updateCategory(2, name: 'Urban farming', isActive: true);
      expect(backend.requests.last.method, 'PUT');
      expect(backend.requests.last.url.path, '/api/v1/admin/categories/2/');
      expect(c.isActive, isTrue);
    });

    test('DELETE admin/categories/<id>/ sukses dan ditolak bila dipakai', () async {
      await service.deleteCategory(2);
      expect(backend.categories.length, 1);
      expect(() => service.deleteCategory(1), throwsA(isA<ApiException>()));
    });

    test('GET admin/organizations/?status= memakai query', () async {
      final list = await service.organizations(status: OrgStatus.pending);
      expect(backend.requests.last.url.queryParameters, {'status': 'pending'});
      expect(list.single.name, 'Komunitas Hijau');
      await service.organizations();
      expect(backend.requests.last.url.query, isEmpty);
    });

    test('POST admin/organizations/<id>/decision/', () async {
      final o = await service.decideOrganization(10, approve: true);
      expect(lastBody(), {'decision': 'approve'});
      expect(o.isVerified, isTrue);
      final r = await service.decideOrganization(10, approve: false);
      expect(lastBody(), {'decision': 'reject'});
      expect(r.isRejected, isTrue);
    });

    test('GET admin/activities/?status=', () async {
      final list = await service.activities(status: ModerationStatus.pending);
      expect(backend.requests.last.url.queryParameters, {'status': 'pending'});
      expect(list.length, 2);
    });

    test('POST admin/activities/organizer/<id>/decision/ tanpa catatan', () async {
      final item = ModerationItem.fromJson(backend.activities[0]);
      final s = await service.decideActivity(item, approve: true, note: 'abaikan');
      expect(backend.requests.last.url.path, '/api/v1/admin/activities/organizer/5/decision/');
      expect(lastBody(), {'decision': 'approve'});
      expect(s, 'approved');
    });

    test('POST admin/activities/moderation/<id>/decision/ dengan catatan', () async {
      final item = ModerationItem.fromJson(backend.activities[1]);
      final s = await service.decideActivity(item, approve: false, note: ' Lokasi tidak jelas ');
      expect(backend.requests.last.url.path, '/api/v1/admin/activities/moderation/5/decision/');
      expect(lastBody(), {'decision': 'reject', 'moderator_note': 'Lokasi tidak jelas'});
      expect(s, 'rejected');
    });

    test('GET dan POST admin/reports/', () async {
      expect((await service.reports()).length, 2);
      final r = await service.submitReport(subject: ' Spam ', details: ' Isi laporan panjang ');
      expect(lastBody(), {'subject': 'Spam', 'details': 'Isi laporan panjang'});
      expect(r.status, ReportStatus.open);
      expect(backend.reports.length, 3);
    });

    test('PATCH admin/reports/<id>/', () async {
      final r = await service.updateReportStatus(1, ReportStatus.reviewing);
      expect(backend.requests.last.method, 'PATCH');
      expect(r.statusLabel, 'Ditinjau');
    });

    test('server mati -> pesan koneksi yang ramah', () async {
      backend.down = true;
      expect(
        () => service.summary(),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', contains('Tidak dapat terhubung'))),
      );
    });
  });
}
