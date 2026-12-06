import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';
import 'admin_models.dart';

/// Lapisan integrasi data Modul 5: satu metode per endpoint `/api/v1/admin/…`.
/// Halaman admin tidak memanggil [ApiClient] langsung agar mudah diuji.
class AdminService {
  AdminService(this._api);

  /// Membuat service dari [ApiClient] yang disediakan Provider di `main.dart`.
  factory AdminService.of(BuildContext context) => AdminService(context.read<ApiClient>());

  final ApiClient _api;

  List<Map<String, dynamic>> _rows(Object? data) =>
      [for (final e in (data as List? ?? const [])) e as Map<String, dynamic>];

  // ---------------------------------------------------------------- ringkasan
  /// `GET admin/summary/`
  Future<AdminSummary> summary() async =>
      AdminSummary.fromJson(await _api.get('admin/summary/') as Map<String, dynamic>);

  // ---------------------------------------------------------------- kategori
  /// `GET admin/categories/` (aktif dan nonaktif).
  Future<List<Category>> categories() async =>
      _rows(await _api.get('admin/categories/')).map(Category.fromJson).toList();

  Map<String, dynamic> _categoryBody(String name, String description, bool isActive) =>
      {'name': name.trim(), 'description': description.trim(), 'is_active': isActive};

  /// `POST admin/categories/`
  Future<Category> createCategory({required String name, String description = '', bool isActive = true}) async =>
      Category.fromJson(await _api.post('admin/categories/', _categoryBody(name, description, isActive))
          as Map<String, dynamic>);

  /// `PUT admin/categories/<id>/`
  Future<Category> updateCategory(int id,
          {required String name, String description = '', bool isActive = true}) async =>
      Category.fromJson(await _api.put('admin/categories/$id/', _categoryBody(name, description, isActive))
          as Map<String, dynamic>);

  /// `DELETE admin/categories/<id>/` - ditolak server bila kategori masih dipakai kegiatan.
  Future<void> deleteCategory(int id) => _api.delete('admin/categories/$id/');

  // ---------------------------------------------------------------- organisasi
  /// `GET admin/organizations/?status=pending|verified|rejected`
  Future<List<Organization>> organizations({String? status}) async =>
      _rows(await _api.get('admin/organizations/', query: {'status': status}))
          .map(Organization.fromJson)
          .toList();

  /// `POST admin/organizations/<id>/decision/` dengan `approve` atau `reject`.
  Future<Organization> decideOrganization(int id, {required bool approve}) async =>
      Organization.fromJson(await _api.post('admin/organizations/$id/decision/',
          {'decision': approve ? 'approve' : 'reject'}) as Map<String, dynamic>);

  // ---------------------------------------------------------------- kegiatan
  /// `GET admin/activities/?status=pending|approved|rejected`
  Future<List<ModerationItem>> activities({String? status}) async =>
      _rows(await _api.get('admin/activities/', query: {'status': status}))
          .map(ModerationItem.fromJson)
          .toList();

  /// `POST admin/activities/<organizer|moderation>/<id>/decision/`.
  /// Mengembalikan status baru (`approved` / `rejected`).
  Future<String> decideActivity(ModerationItem item, {required bool approve, String note = ''}) async {
    final res = await _api.post('admin/activities/${item.source}/${item.id}/decision/', {
      'decision': approve ? 'approve' : 'reject',
      if (!item.fromOrganizer) 'moderator_note': note.trim(),
    }) as Map<String, dynamic>;
    return '${res['status']}';
  }

  // ---------------------------------------------------------------- laporan
  /// `GET admin/reports/`
  Future<List<UserReport>> reports() async =>
      _rows(await _api.get('admin/reports/')).map(UserReport.fromJson).toList();

  /// `POST admin/reports/` - bisa dipakai semua pengguna yang sudah masuk.
  Future<UserReport> submitReport({required String subject, required String details}) async =>
      UserReport.fromJson(await _api.post('admin/reports/', {
        'subject': subject.trim(),
        'details': details.trim(),
      }) as Map<String, dynamic>);

  /// `PATCH admin/reports/<id>/` dengan status `open|reviewing|resolved`.
  Future<UserReport> updateReportStatus(int id, String status) async =>
      UserReport.fromJson(await _api.patch('admin/reports/$id/', {'status': status}) as Map<String, dynamic>);
}
