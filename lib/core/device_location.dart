import 'package:geolocator/geolocator.dart';

import 'api_client.dart';

/// Lokasi perangkat (GPS) untuk fitur "Terdekat" di Jelajah. Lokasi hanya
/// dibaca saat diminta pengguna dan tidak pernah dikirim ke server.
class DeviceLocation {
  DeviceLocation._();

  static Future<Position> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw ApiException('Aktifkan layanan lokasi (GPS) di HP terlebih dahulu');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw ApiException('Izin lokasi ditolak');
    }
    if (permission == LocationPermission.deniedForever) {
      throw ApiException('Izin lokasi diblokir. Aktifkan dari pengaturan aplikasi');
    }
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } on Exception {
      throw ApiException('Lokasi belum bisa dibaca. Coba lagi di tempat terbuka');
    }
  }

  /// Jarak garis lurus dalam kilometer.
  static double km(Position from, double lat, double lng) =>
      Geolocator.distanceBetween(from.latitude, from.longitude, lat, lng) / 1000;
}
