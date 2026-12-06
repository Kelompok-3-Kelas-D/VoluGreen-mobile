import '../../core/models.dart';

/// Model data Modul 5 (Admin Panel). Setiap kelas memetakan satu bentuk JSON
/// dari `api/views_admin.py` di backend Django.

DateTime? _date(Object? raw) {
  if (raw is! String || raw.isEmpty) return null;
  return DateTime.tryParse(raw)?.toLocal();
}

String _str(Object? raw) => raw == null ? '' : '$raw';

/// `GET admin/summary/`
class AdminSummary {
  const AdminSummary({
    required this.kategoriAktif,
    required this.organisasiMenunggu,
    required this.kegiatanMenunggu,
    required this.laporanTerbuka,
  });

  final int kategoriAktif;
  final int organisasiMenunggu;
  final int kegiatanMenunggu;
  final int laporanTerbuka;

  /// Jumlah hal yang masih butuh keputusan admin.
  int get totalTindakan => organisasiMenunggu + kegiatanMenunggu + laporanTerbuka;

  factory AdminSummary.fromJson(Map<String, dynamic> j) => AdminSummary(
        kategoriAktif: (j['kategori_aktif'] ?? 0) as int,
        organisasiMenunggu: (j['organisasi_menunggu'] ?? 0) as int,
        kegiatanMenunggu: (j['kegiatan_menunggu'] ?? 0) as int,
        laporanTerbuka: (j['laporan_terbuka'] ?? 0) as int,
      );
}

/// Status verifikasi organisasi: `pending`, `verified`, `rejected`.
class OrgStatus {
  static const pending = 'pending';
  static const verified = 'verified';
  static const rejected = 'rejected';

  static const labels = {
    pending: 'Menunggu verifikasi',
    verified: 'Terverifikasi',
    rejected: 'Ditolak',
  };
}

/// `GET admin/organizations/` (satu baris).
class Organization {
  const Organization({
    required this.id,
    required this.name,
    required this.type,
    required this.contactEmail,
    required this.city,
    required this.description,
    required this.website,
    required this.status,
    required this.statusLabel,
    this.submittedAt,
    this.verifiedAt,
    this.verifiedBy,
  });

  final int id;
  final String name;
  final String type;
  final String contactEmail;
  final String city;
  final String description;
  final String website;
  final String status;
  final String statusLabel;
  final DateTime? submittedAt;
  final DateTime? verifiedAt;
  final String? verifiedBy;

  bool get isPending => status == OrgStatus.pending;
  bool get isVerified => status == OrgStatus.verified;
  bool get isRejected => status == OrgStatus.rejected;

  factory Organization.fromJson(Map<String, dynamic> j) => Organization(
        id: j['id'] as int,
        name: _str(j['name']),
        type: _str(j['type']),
        contactEmail: _str(j['contact_email']),
        city: _str(j['city']),
        description: _str(j['description']),
        website: _str(j['website']),
        status: _str(j['status']),
        statusLabel: _str(j['status_label'] ?? OrgStatus.labels[j['status']]),
        submittedAt: _date(j['submitted_at']),
        verifiedAt: _date(j['verified_at']),
        verifiedBy: j['verified_by'] as String?,
      );
}

/// Status moderasi kegiatan yang dinormalkan server: `pending`, `approved`, `rejected`.
class ModerationStatus {
  static const pending = 'pending';
  static const approved = 'approved';
  static const rejected = 'rejected';

  static const labels = {
    pending: 'Menunggu',
    approved: 'Disetujui',
    rejected: 'Ditolak',
  };
}

/// `GET admin/activities/` (satu baris). Gabungan dua sumber:
/// `organizer` (kegiatan buatan penyelenggara) dan `moderation` (antrean moderasi).
class ModerationItem {
  const ModerationItem({
    required this.source,
    required this.id,
    required this.title,
    required this.organizerName,
    required this.location,
    required this.status,
    this.category,
    this.eventDate,
    this.moderatorNote = '',
  });

  final String source;
  final int id;
  final String title;
  final String organizerName;
  final String? category;
  final DateTime? eventDate;
  final String location;
  final String status;
  final String moderatorNote;

  bool get fromOrganizer => source == 'organizer';
  bool get isPending => status == ModerationStatus.pending;
  String get statusLabel => ModerationStatus.labels[status] ?? status;
  String get sourceLabel => fromOrganizer ? 'Kegiatan penyelenggara' : 'Antrean moderasi';

  /// Kunci unik karena id dua sumber bisa sama.
  String get key => '$source-$id';

  factory ModerationItem.fromJson(Map<String, dynamic> j) {
    final note = _str(j['moderator_note']);
    return ModerationItem(
      source: _str(j['source']),
      id: j['id'] as int,
      title: _str(j['title']),
      organizerName: _str(j['organizer_name']),
      category: j['category'] as String?,
      eventDate: _date(j['event_date']),
      location: _str(j['location']),
      status: _str(j['status']),
      moderatorNote: note,
    );
  }
}

/// Status laporan pengguna: `open`, `reviewing`, `resolved`.
class ReportStatus {
  static const open = 'open';
  static const reviewing = 'reviewing';
  static const resolved = 'resolved';

  static const labels = {open: 'Baru', reviewing: 'Ditinjau', resolved: 'Selesai'};
}

/// `GET admin/reports/` (satu baris) dan respons `POST admin/reports/`.
class UserReport {
  const UserReport({
    required this.id,
    required this.reporter,
    required this.subject,
    required this.details,
    required this.status,
    required this.statusLabel,
    this.createdAt,
  });

  final int id;
  final String reporter;
  final String subject;
  final String details;
  final String status;
  final String statusLabel;
  final DateTime? createdAt;

  bool get isOpen => status != ReportStatus.resolved;

  factory UserReport.fromJson(Map<String, dynamic> j) => UserReport(
        id: j['id'] as int,
        reporter: _str(j['reporter']),
        subject: _str(j['subject']),
        details: _str(j['details']),
        status: _str(j['status']),
        statusLabel: _str(j['status_label'] ?? ReportStatus.labels[j['status']]),
        createdAt: _date(j['created_at']),
      );
}

/// Aturan validasi kategori, sama dengan backend (`_save_category` + model `Category`).
class CategoryRules {
  static const minName = 5;
  static const maxName = 80;

  static String? validateName(String? value) {
    final name = (value ?? '').trim();
    if (name.isEmpty) return 'Nama kategori wajib diisi.';
    if (name.length < minName) return 'Nama kategori minimal $minName karakter.';
    if (name.length > maxName) return 'Nama kategori maksimal $maxName karakter.';
    return null;
  }
}

/// Aturan validasi laporan, sama dengan backend (`ReportList.post` + model `UserReport`).
class ReportRules {
  static const maxSubject = 200;
  static const minDetails = 10;

  static String? validateSubject(String? value) {
    final s = (value ?? '').trim();
    if (s.isEmpty) return 'Subjek laporan wajib diisi.';
    if (s.length > maxSubject) return 'Subjek maksimal $maxSubject karakter.';
    return null;
  }

  static String? validateDetails(String? value) {
    final s = (value ?? '').trim();
    if (s.isEmpty) return 'Detail laporan wajib diisi.';
    if (s.length < minDetails) return 'Jelaskan masalahnya minimal $minDetails karakter.';
    return null;
  }
}

/// Format tanggal pendek untuk kartu admin; `-` bila kosong.
String formatAdminDate(DateTime? d) => d == null ? '-' : formatDate(d);
