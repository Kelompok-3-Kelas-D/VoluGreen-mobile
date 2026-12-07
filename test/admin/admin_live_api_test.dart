// Tes integrasi Modul 5 terhadap server Django sungguhan.
// Dilewati secara default. Jalankan pada server lokal/dev (bukan produksi)
// karena tes ini menulis data lalu membersihkannya kembali:
//
//   flutter test test/admin/admin_live_api_test.dart \
//     --dart-define=API_BASE=http://127.0.0.1:8000 \
//     --dart-define=ADMIN_TOKEN=<token akun staff>
import 'package:flutter_test/flutter_test.dart';
import 'package:volugreen_mobile/core/api_client.dart';
import 'package:volugreen_mobile/screens/admin/admin_models.dart';
import 'package:volugreen_mobile/screens/admin/admin_service.dart';

const _token = String.fromEnvironment('ADMIN_TOKEN');

void main() {
  final skip = _token.isEmpty ? 'Set --dart-define=ADMIN_TOKEN=... untuk menjalankan tes live.' : null;
  late AdminService service;

  setUp(() => service = AdminService(ApiClient()..token = _token));

  test('ringkasan dan semua daftar admin dapat dibaca & di-parse', () async {
    final s = await service.summary();
    expect(s.kategoriAktif, greaterThanOrEqualTo(0));
    final orgs = await service.organizations();
    final pending = await service.organizations(status: OrgStatus.pending);
    expect(pending.every((o) => o.isPending), isTrue);
    expect(pending.length, s.organisasiMenunggu);
    expect(orgs.length, greaterThanOrEqualTo(pending.length));
    final acts = await service.activities();
    expect(acts.map((a) => a.key).toSet().length, acts.length);
    expect((await service.activities(status: ModerationStatus.pending)).length, s.kegiatanMenunggu);
    await service.categories();
    expect((await service.reports()).where((r) => r.isOpen).length, s.laporanTerbuka);
  }, skip: skip);

  test('kategori: tambah, validasi duplikat, ubah, hapus', () async {
    final name = 'Uji Flutter ${DateTime.now().millisecondsSinceEpoch}';
    final c = await service.createCategory(name: name, description: 'dibuat tes');
    try {
      expect(c.name, name);
      await expectLater(service.createCategory(name: name), throwsA(isA<ApiException>()));
      await expectLater(service.createCategory(name: 'abc'), throwsA(isA<ApiException>()));
      final u = await service.updateCategory(c.id, name: name, isActive: false);
      expect(u.isActive, isFalse);
    } finally {
      await service.deleteCategory(c.id);
    }
    expect((await service.categories()).any((e) => e.id == c.id), isFalse);
  }, skip: skip);

  test('laporan: kirim lalu tandai selesai', () async {
    final r = await service.submitReport(subject: '[Tes] Integrasi Flutter', details: 'Laporan dari tes otomatis.');
    expect(r.status, ReportStatus.open);
    expect((await service.updateReportStatus(r.id, ReportStatus.reviewing)).status, ReportStatus.reviewing);
    expect((await service.updateReportStatus(r.id, ReportStatus.resolved)).isOpen, isFalse);
    await expectLater(service.updateReportStatus(r.id, 'salah'), throwsA(isA<ApiException>()));
  }, skip: skip);

  test('keputusan dengan sumber tidak dikenal ditolak server', () async {
    const bogus = ModerationItem(source: 'salah', id: 1, title: '-', organizerName: '-', location: '', status: 'pending');
    await expectLater(
      service.decideActivity(bogus, approve: true),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 404)),
    );
  }, skip: skip);
}
