import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'api_client.dart';

/// Client ID OAuth tipe "Web application" dari Google Cloud. Diisi saat build:
/// `--dart-define=GOOGLE_SERVER_CLIENT_ID=<id>.apps.googleusercontent.com`.
/// Nilai yang sama didaftarkan di server lewat env `GOOGLE_CLIENT_IDS`.
const googleServerClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

/// Masuk dengan Google di Android/iOS. Aplikasi hanya meminta ID token
/// (nama dan email); tidak ada akses ke data Google lain.
class GoogleAuth {
  GoogleAuth._();

  static bool _initialized = false;

  /// Tombol Google hanya tampil di Android dan bila build membawa client ID.
  static bool get available =>
      googleServerClientId.isNotEmpty && !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Membuka pemilih akun Google. Mengembalikan ID token, atau `null` bila dibatalkan.
  static Future<String?> idToken() async {
    final google = GoogleSignIn.instance;
    try {
      if (!_initialized) {
        await google.initialize(serverClientId: googleServerClientId);
        _initialized = true;
      }
      final account = await google.authenticate(scopeHint: const ['email']);
      final token = account.authentication.idToken;
      if (token == null) throw ApiException('Google tidak mengirim token masuk.');
      return token;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw ApiException('Masuk dengan Google gagal. Coba lagi.');
    }
  }

  /// Melepas akun Google dari aplikasi saat pengguna keluar.
  static Future<void> signOut() async {
    if (!_initialized) return;
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }
}
