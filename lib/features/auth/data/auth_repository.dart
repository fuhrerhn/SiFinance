import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/auth_state.dart';

/// Alamat kembali ke aplikasi Android setelah login di browser. Harus sama
/// dengan intent-filter di AndroidManifest.xml dan Redirect URLs di Supabase.
const mobileLoginRedirect = 'com.example.tekber://login-callback/';

class AuthRepository {
  const AuthRepository(this.client);

  final SupabaseClient client;

  AppAuthState get currentState =>
      AppAuthState(client.auth.currentSession?.user.id);

  Stream<AppAuthState> get changes => client.auth.onAuthStateChange.map(
    (event) => AppAuthState(event.session?.user.id),
  );

  Future<void> signIn(String email, String password) async {
    await client.auth.signInWithPassword(email: email, password: password);
  }

  /// Membuka halaman login Google. Sesi baru diterima lewat [changes] setelah
  /// pengguna kembali ke aplikasi. Dipakai untuk masuk maupun daftar.
  Future<void> signInWithGoogle() async {
    final opened = await client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? Uri.base.origin : mobileLoginRedirect,
    );
    if (!opened) throw const AuthException('Gagal membuka halaman Google');
  }

  Future<bool> signUp(String name, String email, String password) async {
    final result = await client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': name},
    );
    // Hosted Auth may return an obfuscated user for an existing email.
    if (result.user?.identities?.isEmpty ?? false) {
      throw const AuthException(
        'User already registered',
        code: 'user_already_exists',
      );
    }
    return result.session != null;
  }

  Future<void> signOut() => client.auth.signOut(scope: SignOutScope.local);
}

String authErrorMessage(Object error) {
  if (error is AuthException) {
    // The API gateway rejects a wrong or revoked publishable key with a 401
    // that has no Auth error code.
    if (error.code == null && error.statusCode == '401') {
      return 'Kunci API Supabase tidak valid. Periksa SUPABASE_PUBLISHABLE_KEY '
          'di konfigurasi aplikasi.';
    }
    return switch (error.code) {
      'user_already_exists' ||
      'email_exists' => 'Email sudah terdaftar. Silakan masuk.',
      'weak_password' =>
        'Kata sandi terlalu lemah. Gunakan kata sandi yang lebih kuat.',
      'invalid_credentials' => 'Email atau kata sandi salah.',
      'email_not_confirmed' => 'Konfirmasi email sebelum masuk.',
      'email_address_invalid' ||
      'validation_failed' => 'Periksa kembali alamat email.',
      'over_email_send_rate_limit' || 'over_request_rate_limit' =>
        'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.',
      _ => 'Autentikasi gagal. Coba lagi.',
    };
  }
  return 'Autentikasi gagal. Periksa koneksi lalu coba lagi.';
}
