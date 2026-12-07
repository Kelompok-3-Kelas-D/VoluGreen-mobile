import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:volugreen_mobile/core/api_client.dart';

/// Backend admin tiruan di memori yang meniru `api/views_admin.py`,
/// supaya tes service dan widget berjalan tanpa server Django.
class FakeAdminBackend {
  final requests = <http.Request>[];

  final categories = <Map<String, dynamic>>[
    {'id': 1, 'name': 'Aksi bersih lingkungan', 'description': 'Bersih sungai', 'is_active': true},
    {'id': 2, 'name': 'Urban farming', 'description': '', 'is_active': false},
  ];

  final organizations = <Map<String, dynamic>>[
    {
      'id': 10, 'name': 'Komunitas Hijau', 'type': 'Komunitas', 'contact_email': 'hijau@example.com',
      'city': 'Depok', 'description': 'Komunitas lingkungan', 'website': '', 'status': 'pending',
      'status_label': 'Menunggu verifikasi', 'submitted_at': '2026-11-01T08:00:00+00:00',
      'verified_at': null, 'verified_by': null,
    },
    {
      'id': 11, 'name': 'Bank Sampah Ceria', 'type': 'Bank sampah', 'contact_email': 'ceria@example.com',
      'city': 'Jakarta', 'description': '', 'website': 'https://ceria.id', 'status': 'verified',
      'status_label': 'Terverifikasi', 'submitted_at': '2026-10-01T08:00:00+00:00',
      'verified_at': '2026-10-02T08:00:00+00:00', 'verified_by': 'admin',
    },
  ];

  final activities = <Map<String, dynamic>>[
    {
      'source': 'organizer', 'id': 5, 'title': 'Bersih Ciliwung', 'organizer_name': 'Komunitas Hijau',
      'category': 'Aksi bersih lingkungan', 'event_date': '2026-12-20T01:00:00+00:00',
      'location': 'Jakarta', 'status': 'pending', 'moderator_note': '',
    },
    {
      'source': 'moderation', 'id': 5, 'title': 'Tanam Mangrove', 'organizer_name': 'Pantai Lestari',
      'category': null, 'event_date': '', 'location': 'Muara Angke', 'status': 'pending', 'moderator_note': '',
    },
  ];

  final reports = <Map<String, dynamic>>[
    {
      'id': 1, 'reporter': 'budi', 'subject': 'Kegiatan fiktif', 'details': 'Lokasi tidak ada',
      'status': 'open', 'status_label': 'Baru', 'created_at': '2026-11-05T08:00:00+00:00',
    },
    {
      'id': 2, 'reporter': 'sari', 'subject': 'Aplikasi lambat', 'details': 'Loading lama sekali',
      'status': 'resolved', 'status_label': 'Selesai', 'created_at': '2026-11-04T08:00:00+00:00',
    },
  ];

  /// Diset ke true untuk mensimulasikan server mati.
  bool down = false;

  static const _orgLabels = {'pending': 'Menunggu verifikasi', 'verified': 'Terverifikasi', 'rejected': 'Ditolak'};
  static const _reportLabels = {'open': 'Baru', 'reviewing': 'Ditinjau', 'resolved': 'Selesai'};

  ApiClient client() => ApiClient(client: MockClient(_handle))..token = 'test-token';

  http.Response _json(Object? body, [int status = 200]) => http.Response.bytes(
      utf8.encode(jsonEncode(body)), status,
      headers: {'content-type': 'application/json; charset=utf-8'});

  http.Response _fail(String detail, [int status = 400]) => _json({'detail': detail}, status);

  Future<http.Response> _handle(http.Request req) async {
    requests.add(req);
    if (down) throw http.ClientException('offline');
    final path = req.url.path.replaceFirst('/api/v1/admin/', '');
    final body = req.body.isEmpty ? <String, dynamic>{} : jsonDecode(req.body) as Map<String, dynamic>;
    final status = req.url.queryParameters['status'];
    final m = req.method;

    if (path == 'summary/' && m == 'GET') {
      return _json({
        'kategori_aktif': categories.where((c) => c['is_active'] == true).length,
        'organisasi_menunggu': organizations.where((o) => o['status'] == 'pending').length,
        'kegiatan_menunggu': activities.where((a) => a['status'] == 'pending').length,
        'laporan_terbuka': reports.where((r) => r['status'] != 'resolved').length,
      });
    }
    if (path == 'categories/') {
      if (m == 'GET') return _json(categories);
      if (m == 'POST') return _saveCategory(null, body);
    }
    final cat = RegExp(r'^categories/(\d+)/$').firstMatch(path);
    if (cat != null) {
      final id = int.parse(cat[1]!);
      final c = categories.where((e) => e['id'] == id).firstOrNull;
      if (c == null) return _fail('Not found.', 404);
      if (m == 'PUT') return _saveCategory(c, body);
      if (m == 'DELETE') {
        if (id == 1) return _fail('Kategori sudah dipakai kegiatan.');
        categories.remove(c);
        return http.Response('', 204);
      }
    }
    if (path == 'organizations/' && m == 'GET') {
      return _json([for (final o in organizations) if (status == null || o['status'] == status) o]);
    }
    final org = RegExp(r'^organizations/(\d+)/decision/$').firstMatch(path);
    if (org != null && m == 'POST') {
      final o = organizations.firstWhere((e) => e['id'] == int.parse(org[1]!));
      final s = body['decision'] == 'approve' ? 'verified' : 'rejected';
      o
        ..['status'] = s
        ..['status_label'] = _orgLabels[s]
        ..['verified_by'] = 'admin'
        ..['verified_at'] = '2026-12-06T08:00:00+00:00';
      return _json(o);
    }
    if (path == 'activities/' && m == 'GET') {
      return _json([for (final a in activities) if (status == null || a['status'] == status) a]);
    }
    final act = RegExp(r'^activities/(\w+)/(\d+)/decision/$').firstMatch(path);
    if (act != null && m == 'POST') {
      if (!{'organizer', 'moderation'}.contains(act[1])) return _fail("source harus 'organizer' atau 'moderation'.", 404);
      final a = activities.firstWhere((e) => e['source'] == act[1] && e['id'] == int.parse(act[2]!));
      a['status'] = body['decision'] == 'approve' ? 'approved' : 'rejected';
      if (act[1] == 'moderation') a['moderator_note'] = body['moderator_note'] ?? '';
      return _json({'status': a['status']});
    }
    if (path == 'reports/') {
      if (m == 'GET') return _json(reports);
      if (m == 'POST') {
        final r = {
          'id': reports.length + 1, 'reporter': 'tester', 'subject': body['subject'], 'details': body['details'],
          'status': 'open', 'status_label': 'Baru', 'created_at': '2026-12-06T08:00:00+00:00',
        };
        reports.add(r);
        return _json(r, 201);
      }
    }
    final rep = RegExp(r'^reports/(\d+)/$').firstMatch(path);
    if (rep != null && m == 'PATCH') {
      final r = reports.firstWhere((e) => e['id'] == int.parse(rep[1]!));
      if (!_reportLabels.containsKey(body['status'])) return _fail('Status laporan tidak valid.');
      r
        ..['status'] = body['status']
        ..['status_label'] = _reportLabels[body['status']];
      return _json(r);
    }
    return _fail('Not found.', 404);
  }

  http.Response _saveCategory(Map<String, dynamic>? existing, Map<String, dynamic> body) {
    final name = '${body['name'] ?? ''}'.trim();
    if (name.length < 5) return _fail('Panjang Nama Kategori harus lebih besar sama dengan 5');
    if (categories.any((c) => c['name'] == name && c != existing)) return _fail('Nama kategori sudah dipakai.');
    final c = existing ?? {'id': categories.length + 100};
    c
      ..['name'] = name
      ..['description'] = body['description'] ?? ''
      ..['is_active'] = body['is_active'] ?? true;
    if (existing == null) categories.add(c);
    return _json(c, existing == null ? 201 : 200);
  }
}
