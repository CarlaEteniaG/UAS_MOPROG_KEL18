import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'database.dart';
import 'konfigurasi.dart';

bool googleReady = false;
String googleStartupError = '';
DateTime? lastGoogleSync;
// Google Sign-In SDK melakukan komunikasi dengan layanan autentikasi Google.
// Rujukan API: https://pub.dev/packages/google_sign_in
Future<void> initializeGoogle() async {
  if (googleReady) {
    return;
  }
  await GoogleSignIn.instance.initialize(
    clientId: kIsWeb ? googleWebClientId : null,
    serverClientId: kIsWeb ? null : googleWebClientId,
  );
  googleReady = true;
}

Future<void> acceptGoogleAccount(GoogleSignInAccount account) async {
  // Key email mempertahankan akun SQLite yang sudah ada di versi repository.
  await app.signIn(
    account.email,
    account.displayName ?? account.email,
    account.email,
    account.photoUrl ?? '',
  );
  lastGoogleSync = DateTime.now();
}

Future<void> logoutGoogle() async {
  // Keluar dari SDK dan sesi lokal. Data akun, poin, dan keranjang tetap disimpan.
  if (googleReady) {
    await GoogleSignIn.instance.signOut();
  }
  await app.signOut();
  lastGoogleSync = null;
}

String googleLoginError(Object error) {
  if (error is GoogleSignInException &&
      error.code == GoogleSignInExceptionCode.canceled) {
    return 'Login dibatalkan. Jika terjadi setelah memilih akun, periksa konfigurasi OAuth dan SHA-1.';
  }
  return 'Login belum berhasil. Periksa koneksi dan konfigurasi Google Cloud. $error';
}
