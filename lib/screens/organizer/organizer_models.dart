import '../../core/models.dart';

/// Model data Modul 4 (Dashboard Penyelenggara). Setiap kelas memetakan satu
/// bentuk JSON dari `api/views_organizer.py` di backend Django, dan aturan
/// validasinya sengaja sama dengan `organizer/forms.py` + `organizer/models.py`
/// supaya galat bisa ditampilkan di perangkat sebelum permintaan dikirim.

String _str(Object? raw) => raw == null ? '' : '$raw';

/// Mengubah teks angka dari kolom form menjadi bentuk yang diterima Django
/// (`"12,5"` -> `"12.5"`), karena pengguna Indonesia sering memakai koma.
String normalizeNumber(String raw) => raw.trim().replaceAll(',', '.');

/// Angka tanpa nol yang tidak perlu: `12.0` -> `12`, `12.5` -> `12.5`.
String formatNumber(num v) {
  if (v == v.roundToDouble()) return v.round().toString();
  var s = v.toStringAsFixed(2);
  if (s.endsWith('0')) s = s.substring(0, s.length - 1);
  return s;
}

// ------------------------------------------------------------------ status

/// `status_publikasi` kegiatan milik penyelenggara.
class ActivityStatus {
  static const draft = 'draft';
  static const published = 'published';
  static const archived = 'archived';

  static const labels = {
    draft: 'Menunggu tinjauan admin',
    published: 'Terbit',
    archived: 'Diarsipkan',
  };
}

/// `status` pendaftaran relawan pada sebuah kegiatan.
class ApplicationStatus {
  static const pending = 'PENDING';
  static const accepted = 'ACCEPTED';
  static const rejected = 'REJECTED';
  static const completed = 'COMPLETED';
  static const absent = 'ABSENT';
  static const cancelled = 'CANCELLED';

  /// Label pendek untuk chip filter.
  static const labels = {
    pending: 'Menunggu',
    accepted: 'Diterima',
    rejected: 'Ditolak',
    completed: 'Hadir',
    absent: 'Tidak hadir',
    cancelled: 'Dibatalkan',
  };
}

// ------------------------------------------------------------------ ringkasan

/// `GET organizer/summary/`
class OrganizerSummary {
  const OrganizerSummary({
    required this.totalKegiatan,
    required this.draft,
    required this.terbit,
    required this.perluLaporanDampak,
    required this.pendaftarMenunggu,
    this.organizationStatus,
  });

  static const verified = 'verified';
  static const rejected = 'rejected';

  /// `pending`, `verified`, `rejected`, atau `null` bila organisasi belum mengajukan.
  final String? organizationStatus;
  final int totalKegiatan;
  final int draft;
  final int terbit;
  final int perluLaporanDampak;
  final int pendaftarMenunggu;

  bool get isVerified => organizationStatus == verified;
  bool get isRejected => organizationStatus == rejected;

  /// Kegiatan yang tidak draft maupun terbit (diarsipkan).
  int get diarsipkan {
    final n = totalKegiatan - draft - terbit;
    return n < 0 ? 0 : n;
  }

  /// Jumlah hal yang masih butuh tindakan penyelenggara.
  int get totalTindakan => pendaftarMenunggu + perluLaporanDampak;

  factory OrganizerSummary.fromJson(Map<String, dynamic> j) => OrganizerSummary(
        organizationStatus: j['organization_status'] as String?,
        totalKegiatan: (j['total_kegiatan'] ?? 0) as int,
        draft: (j['draft'] ?? 0) as int,
        terbit: (j['terbit'] ?? 0) as int,
        perluLaporanDampak: (j['perlu_laporan_dampak'] ?? 0) as int,
        pendaftarMenunggu: (j['pendaftar_menunggu'] ?? 0) as int,
      );
}

// ------------------------------------------------------------------ dampak

/// Laporan dampak (`dampak` pada kegiatan, `GET/PUT organizer/activities/<id>/impact/`).
class ImpactReport {
  const ImpactReport({
    this.sampahKg = 0,
    this.pohonDitanam = 0,
    this.areaDibersihkanM2 = 0,
    this.catatan = '',
  });

  final double sampahKg;
  final int pohonDitanam;
  final int areaDibersihkanM2;
  final String catatan;

  factory ImpactReport.fromJson(Map<String, dynamic> j) => ImpactReport(
        sampahKg: ((j['sampah_terkumpul_kg'] ?? 0) as num).toDouble(),
        pohonDitanam: ((j['pohon_ditanam'] ?? 0) as num).toInt(),
        areaDibersihkanM2: ((j['area_dibersihkan_m2'] ?? 0) as num).toInt(),
        catatan: _str(j['catatan']),
      );

  /// `null` bila server belum punya laporan (`"dampak": null`).
  static ImpactReport? maybe(Object? raw) =>
      raw is Map<String, dynamic> ? ImpactReport.fromJson(raw) : null;

  /// Ringkasan satu baris untuk kartu kegiatan.
  String get summaryLine => '${formatNumber(sampahKg)} kg sampah · '
      '$pohonDitanam pohon · ${formatNumber(areaDibersihkanM2)} m²';
}

/// Jumlah dampak dari semua kegiatan yang sudah punya laporan.
class ImpactTotals {
  const ImpactTotals(this.sampahKg, this.pohonDitanam, this.areaDibersihkanM2);

  final double sampahKg;
  final int pohonDitanam;
  final int areaDibersihkanM2;

  static ImpactTotals of(Iterable<Activity> activities) {
    var kg = 0.0, trees = 0, area = 0;
    for (final a in activities) {
      final r = a.impact;
      if (r == null) continue;
      kg += r.sampahKg;
      trees += r.pohonDitanam;
      area += r.areaDibersihkanM2;
    }
    return ImpactTotals(kg, trees, area);
  }
}

/// Isian form laporan dampak (semua berupa teks mentah dari kolom).
class ImpactInput {
  const ImpactInput({this.sampahKg = '', this.pohonDitanam = '', this.areaDibersihkanM2 = '', this.catatan = ''});

  final String sampahKg;
  final String pohonDitanam;
  final String areaDibersihkanM2;
  final String catatan;

  Map<String, dynamic> toJson() => {
        'sampah_terkumpul_kg': normalizeNumber(sampahKg),
        'pohon_ditanam': pohonDitanam.trim(),
        'area_dibersihkan_m2': areaDibersihkanM2.trim(),
        'catatan': catatan.trim(),
      };
}

/// Aturan validasi laporan dampak, sama dengan `DampakKegiatan` di backend.
class ImpactRules {
  static const maxKg = 999999.99; // DecimalField(max_digits=8, decimal_places=2)
  static const maxCount = 2147483647; // PositiveIntegerField

  static String? validateKg(String? raw) {
    final s = normalizeNumber(raw ?? '');
    if (s.isEmpty) return 'Wajib diisi (isi 0 bila tidak ada).';
    final v = double.tryParse(s);
    if (v == null || !v.isFinite) return 'Harus berupa angka.';
    if (v < 0) return 'Tidak boleh negatif.';
    if (v > maxKg) return 'Maksimal 999999,99 kg.';
    final dot = s.indexOf('.');
    if (dot >= 0 && s.length - dot - 1 > 2) return 'Maksimal 2 angka di belakang koma.';
    return null;
  }

  static String? validateCount(String? raw) {
    final s = (raw ?? '').trim();
    if (s.isEmpty) return 'Wajib diisi (isi 0 bila tidak ada).';
    final v = int.tryParse(s);
    if (v == null) return 'Harus berupa bilangan bulat.';
    if (v < 0) return 'Tidak boleh negatif.';
    if (v > maxCount) return 'Angka terlalu besar.';
    return null;
  }

  /// Galat per kolom, kunci sama dengan nama field di server. Kosong = valid.
  static Map<String, String> validate(ImpactInput i) {
    final errors = <String, String>{};
    void put(String key, String? msg) {
      if (msg != null) errors[key] = msg;
    }

    put('sampah_terkumpul_kg', validateKg(i.sampahKg));
    put('pohon_ditanam', validateCount(i.pohonDitanam));
    put('area_dibersihkan_m2', validateCount(i.areaDibersihkanM2));
    return errors;
  }
}

// ------------------------------------------------------------------ kegiatan

/// Isian form ajukan/ubah kegiatan (teks mentah dari kolom + pilihan kategori/waktu).
class ActivityInput {
  const ActivityInput({
    this.nama = '',
    this.deskripsi = '',
    this.kategoriId,
    this.tanggalMulai,
    this.namaLokasi = '',
    this.alamat = '',
    this.kota = '',
    this.kuota = '',
    this.latitude = '',
    this.longitude = '',
  });

  final String nama;
  final String deskripsi;
  final int? kategoriId;
  final DateTime? tanggalMulai;
  final String namaLokasi;
  final String alamat;
  final String kota;
  final String kuota;
  final String latitude;
  final String longitude;

  /// Isian awal dari kegiatan yang sudah ada. [Activity] hanya membawa nama
  /// kategori, jadi id-nya diberikan pemanggil setelah daftar kategori dimuat.
  factory ActivityInput.fromActivity(Activity a, {int? kategoriId}) => ActivityInput(
        nama: a.nama,
        deskripsi: a.deskripsi,
        kategoriId: kategoriId,
        tanggalMulai: a.tanggalMulai,
        namaLokasi: a.namaLokasi,
        alamat: a.alamat,
        kota: a.kota,
        kuota: '${a.kuota}',
        latitude: a.latitude?.toString() ?? '',
        longitude: a.longitude?.toString() ?? '',
      );

  Map<String, dynamic> toJson() {
    final lat = normalizeNumber(latitude);
    final lng = normalizeNumber(longitude);
    return {
      'nama': nama.trim(),
      'deskripsi': deskripsi.trim(),
      'kategori': kategoriId,
      'tanggal_mulai': tanggalMulai?.toUtc().toIso8601String() ?? '',
      'nama_lokasi': namaLokasi.trim(),
      'alamat': alamat.trim(),
      'kota': kota.trim(),
      'kuota': kuota.trim(),
      'latitude': lat.isEmpty ? null : lat,
      'longitude': lng.isEmpty ? null : lng,
    };
  }
}

/// Aturan validasi kegiatan, sama dengan `KegiatanForm` + model `Kegiatan` di backend.
class ActivityRules {
  static const maxNama = 200;
  static const maxLokasi = 255;
  static const maxAlamat = 255;
  static const maxKota = 100;
  static const minKuota = 1;
  static const maxKuota = 2147483647;

  /// Kunci galat untuk aturan lintas-kolom (sama dengan Django `non-field errors`).
  static const formKey = '__all__';
  static const pairMessage = 'Isi latitude dan longitude bersama-sama, atau kosongkan keduanya.';

  static String? _required(String? raw, String label, {int? max}) {
    final s = (raw ?? '').trim();
    if (s.isEmpty) return '$label wajib diisi.';
    if (max != null && s.length > max) return '$label maksimal $max karakter.';
    return null;
  }

  static String? validateNama(String? v) => _required(v, 'Nama kegiatan', max: maxNama);
  static String? validateDeskripsi(String? v) => _required(v, 'Deskripsi');
  static String? validateLokasi(String? v) => _required(v, 'Nama lokasi', max: maxLokasi);

  static String? validateAlamat(String? v) =>
      (v ?? '').trim().length > maxAlamat ? 'Alamat maksimal $maxAlamat karakter.' : null;

  static String? validateKota(String? v) =>
      (v ?? '').trim().length > maxKota ? 'Kota maksimal $maxKota karakter.' : null;

  static String? validateKuota(String? raw) {
    final s = (raw ?? '').trim();
    if (s.isEmpty) return 'Kuota wajib diisi.';
    final n = int.tryParse(s);
    if (n == null) return 'Kuota harus berupa bilangan bulat.';
    if (n < minKuota) return 'Kuota minimal $minKuota relawan.';
    if (n > maxKuota) return 'Kuota terlalu besar.';
    return null;
  }

  /// Kosong dianggap valid (koordinat opsional). Rentang -90..90 / -180..180, maks 6 desimal.
  static String? validateCoordinate(String? raw, {required bool latitude}) {
    final s = normalizeNumber(raw ?? '');
    if (s.isEmpty) return null;
    final label = latitude ? 'Latitude' : 'Longitude';
    final v = double.tryParse(s);
    if (v == null || !v.isFinite) return '$label harus berupa angka.';
    final limit = latitude ? 90 : 180;
    if (v < -limit || v > limit) return '$label harus antara -$limit dan $limit.';
    final dot = s.indexOf('.');
    if (dot >= 0 && s.length - dot - 1 > 6) return 'Maksimal 6 angka di belakang koma.';
    return null;
  }

  /// Galat per kolom (kunci = nama field di server). Kosong = valid.
  static Map<String, String> validate(ActivityInput i) {
    final errors = <String, String>{};
    void put(String key, String? msg) {
      if (msg != null) errors[key] = msg;
    }

    put('nama', validateNama(i.nama));
    put('deskripsi', validateDeskripsi(i.deskripsi));
    put('kategori', i.kategoriId == null ? 'Pilih kategori kegiatan.' : null);
    put('tanggal_mulai', i.tanggalMulai == null ? 'Pilih tanggal dan jam mulai.' : null);
    put('nama_lokasi', validateLokasi(i.namaLokasi));
    put('alamat', validateAlamat(i.alamat));
    put('kota', validateKota(i.kota));
    put('latitude', validateCoordinate(i.latitude, latitude: true));
    put('longitude', validateCoordinate(i.longitude, latitude: false));
    put('kuota', validateKuota(i.kuota));
    if (normalizeNumber(i.latitude).isEmpty != normalizeNumber(i.longitude).isEmpty) {
      errors[formKey] = pairMessage;
    }
    return errors;
  }
}

/// Bantuan tampilan/aksi untuk [Activity] milik penyelenggara.
extension OrganizerActivity on Activity {
  bool get isDraft => status == ActivityStatus.draft;
  bool get isPublished => status == ActivityStatus.published;
  String get statusLabel => ActivityStatus.labels[status] ?? status;

  /// Laporan dampak yang sudah dicatat, atau `null`.
  ImpactReport? get impact => ImpactReport.maybe(dampak);

  bool get hasPendingApplicants => pendaftarMenunggu > 0;

  /// Sudah boleh dicatat dampaknya tetapi belum ada laporan.
  bool get needsImpactReport => bisaCatatDampak && dampak == null;
}

// ------------------------------------------------------------------ pendaftar

/// Aturan pendaftar, sama dengan `ApplicationUpdate.patch` di backend.
class ApplicationRules {
  static const maxNote = 500;
  static const defaultHours = 3;

  /// Server memakai `tanggal_mulai <= sekarang` sebagai "acara sudah berlangsung".
  static bool hasStarted(DateTime start, {DateTime? now}) => !start.isAfter(now ?? DateTime.now());

  /// Status tujuan yang boleh dipilih penyelenggara dari [status].
  /// Sebelum acara: terima/tolak. Setelah acara: hadir/tidak hadir (hanya yang sudah diterima).
  static List<String> allowedTargets(String status, {required bool started}) {
    if (started) {
      return status == ApplicationStatus.accepted
          ? const [ApplicationStatus.completed, ApplicationStatus.absent]
          : const [];
    }
    return switch (status) {
      ApplicationStatus.pending => const [ApplicationStatus.accepted, ApplicationStatus.rejected],
      ApplicationStatus.accepted => const [ApplicationStatus.rejected],
      _ => const [],
    };
  }

  static String? validateNote(String? raw) =>
      (raw ?? '').trim().length > maxNote ? 'Catatan maksimal $maxNote karakter.' : null;

  /// Kosong dipakai sebagai [defaultHours]; selain itu bilangan bulat >= 0.
  static String? validateHours(String? raw) {
    final s = (raw ?? '').trim();
    if (s.isEmpty) return null;
    final n = int.tryParse(s);
    if (n == null) return 'Jam kontribusi harus berupa bilangan bulat.';
    if (n < 0) return 'Jam kontribusi tidak boleh negatif.';
    return null;
  }

  static int parseHours(String? raw) {
    final s = (raw ?? '').trim();
    return s.isEmpty ? defaultHours : int.parse(s);
  }

  /// Jumlah pendaftar per status.
  static Map<String, int> countByStatus(Iterable<Registration> rows) {
    final counts = <String, int>{};
    for (final r in rows) {
      counts[r.status] = (counts[r.status] ?? 0) + 1;
    }
    return counts;
  }
}
