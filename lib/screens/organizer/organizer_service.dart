import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';
import 'organizer_models.dart';

/// Lapisan integrasi data Modul 4: satu metode per endpoint `/api/v1/organizer/…`
/// (plus `categories/` untuk pilihan kategori di form kegiatan).
/// Halaman penyelenggara tidak memanggil [ApiClient] langsung agar mudah diuji.
class OrganizerService {
  OrganizerService(this._api);

  /// Membuat service dari [ApiClient] yang disediakan Provider di `main.dart`.
  factory OrganizerService.of(BuildContext context) => OrganizerService(context.read<ApiClient>());

  final ApiClient _api;

  List<Map<String, dynamic>> _rows(Object? data) =>
      [for (final e in (data as List? ?? const [])) e as Map<String, dynamic>];

  // ---------------------------------------------------------------- ringkasan
  /// `GET organizer/summary/`
  Future<OrganizerSummary> summary() async =>
      OrganizerSummary.fromJson(await _api.get('organizer/summary/') as Map<String, dynamic>);

  // ---------------------------------------------------------------- kegiatan
  /// `GET organizer/activities/` - semua kegiatan milik penyelenggara (draft, terbit, arsip).
  Future<List<Activity>> activities() async =>
      _rows(await _api.get('organizer/activities/')).map(Activity.fromJson).toList();

  /// `GET organizer/activities/<id>/`
  Future<Activity> activity(int id) async =>
      Activity.fromJson(await _api.get('organizer/activities/$id/') as Map<String, dynamic>);

  /// `POST organizer/activities/` - selalu masuk antrean tinjauan admin sebagai draft.
  Future<Activity> createActivity(ActivityInput input) async =>
      Activity.fromJson(await _api.post('organizer/activities/', input.toJson()) as Map<String, dynamic>);

  /// `PUT organizer/activities/<id>/` - hanya draft; server menolak kegiatan terbit/arsip.
  Future<Activity> updateActivity(int id, ActivityInput input) async =>
      Activity.fromJson(await _api.put('organizer/activities/$id/', input.toJson()) as Map<String, dynamic>);

  /// `DELETE organizer/activities/<id>/` - hanya draft.
  Future<void> deleteActivity(int id) => _api.delete('organizer/activities/$id/');

  /// `GET categories/` - kategori aktif untuk dropdown form.
  Future<List<Category>> categories() async =>
      _rows(await _api.get('categories/')).map(Category.fromJson).toList();

  // ---------------------------------------------------------------- pendaftar
  /// `GET organizer/activities/<id>/applications/`
  Future<List<Registration>> applications(int activityId) async =>
      _rows(await _api.get('organizer/activities/$activityId/applications/'))
          .map(Registration.fromJson)
          .toList();

  /// `PATCH organizer/applications/<uuid>/`.
  ///
  /// [status]: `ACCEPTED`/`REJECTED` (sebelum acara) atau `COMPLETED`/`ABSENT` (setelah acara).
  /// [note] dikirim sebagai `pesan` (maks 500 karakter) bila tidak kosong; [hours] dan
  /// [impactNote] hanya berlaku untuk `COMPLETED`.
  Future<Registration> updateApplication(
    String id,
    String status, {
    String note = '',
    int? hours,
    String impactNote = '',
  }) async {
    final body = <String, dynamic>{
      'status': status,
      if (note.trim().isNotEmpty) 'pesan': note.trim(),
      if (status == ApplicationStatus.completed) ...{
        'jam_kontribusi': hours ?? ApplicationRules.defaultHours,
        if (impactNote.trim().isNotEmpty) 'catatan_dampak': impactNote.trim(),
      },
    };
    return Registration.fromJson(await _api.patch('organizer/applications/$id/', body) as Map<String, dynamic>);
  }

  // ---------------------------------------------------------------- dampak
  /// `GET organizer/activities/<id>/impact/` - `null` bila belum ada laporan.
  Future<ImpactReport?> impact(int activityId) async {
    final res = await _api.get('organizer/activities/$activityId/impact/') as Map<String, dynamic>;
    return ImpactReport.maybe(res['dampak']);
  }

  /// `PUT organizer/activities/<id>/impact/` - hanya untuk kegiatan terbit yang waktunya sudah lewat.
  Future<ImpactReport> saveImpact(int activityId, ImpactInput input) async {
    final res = await _api.put('organizer/activities/$activityId/impact/', input.toJson()) as Map<String, dynamic>;
    return ImpactReport.fromJson(res['dampak'] as Map<String, dynamic>);
  }
}
