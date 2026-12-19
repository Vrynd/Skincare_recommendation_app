import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:recommendation_app/features/auth/models/user_model.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Mengambil data profil dari pengguna yang saat ini sedang aktif (masuk)
  Future<UserModel?> fetchCurrentUserProfile() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final data = await _supabase
          .from('users')
          .select()
          .eq('user_id', user.id)
          .single();

      return UserModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  /// Web Client ID Google yang terdaftar di Google Cloud Console & Supabase Auth.
  static const String _googleWebClientId = '485791371661-pqf04o71emmbq3jo936ovatmfsncpvpv.apps.googleusercontent.com';

  /// Melakukan proses masuk menggunakan Google Sign-In
  Future<UserModel?> signInWithGoogle() async {
    final GoogleSignIn googleSignIn = GoogleSignIn(
      serverClientId: _googleWebClientId,
    );
    
    // Memaksa Google untuk memunculkan dialog pilihan akun setiap kali tombol ditekan
    try {
      await googleSignIn.signOut();
    } catch (_) {
      // Abaikan jika tidak ada sesi aktif sebelumnya
    }

    final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
    if (googleUser == null) return null; // Dibatalkan oleh pengguna

    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    final String? idToken = googleAuth.idToken;
    final String? accessToken = googleAuth.accessToken;

    if (idToken == null) {
      throw const AuthException('Gagal memperoleh Google ID Token.');
    }

    final AuthResponse response = await _supabase.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );

    if (response.user == null) {
      throw const AuthException('Gagal melakukan autentikasi dengan Supabase.');
    }
    return await fetchCurrentUserProfile();
  }

  /// Melakukan proses masuk (sign in) menggunakan kredensial Email dan Password
  Future<UserModel?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    if (response.user == null) {
      throw const AuthException('Gagal masuk: Pengguna tidak ditemukan');
    }
    return await fetchCurrentUserProfile();
  }

  /// Melakukan pendaftaran akun baru (sign up) dengan Email, Password
  Future<UserModel?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String namaLengkap,
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': namaLengkap,
      },
    );

    if (response.user == null) {
      throw const AuthException('Gagal mendaftar: Terjadi kesalahan pembuatan akun');
    }

    // Mengambil profil pengguna yang dibuat
    return await _fetchUserProfileById(response.user!.id);
  }

  /// Mengirimkan surel (email) tautan pemulihan kata sandi kepada pengguna
  Future<void> sendResetPasswordEmail({required String email}) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  /// Mengakhiri sesi aktif pengguna saat ini (sign out)
  Future<void> signOutCurrentUser() async {
    await _supabase.auth.signOut();
  }

  static const String _avatarBucket = 'avatars';
  static const int maxAvatarBytes = 4 * 1024 * 1024;

  /// Mengunggah foto profil (JPEG, maksimal 4 MB) ke bucket `avatars`
  /// pada folder `<user_id>/...` sesuai kebijakan RLS Supabase Storage.
  Future<String> uploadAvatar({
    required Uint8List bytes,
    String? previousAvatarUrl,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const AuthException('Sesi pengguna tidak ditemukan.');
    }
    if (bytes.lengthInBytes > maxAvatarBytes) {
      throw const AuthException('Ukuran foto melebihi batas maksimal 4 MB.');
    }

    final objectPath =
        '${user.id}/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';

    await _supabase.storage.from(_avatarBucket).uploadBinary(
          objectPath,
          bytes,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: true,
          ),
        );

    await _deleteStorageAvatarIfOwned(
      avatarUrl: previousAvatarUrl,
      userId: user.id,
      skipPath: objectPath,
    );

    return _supabase.storage.from(_avatarBucket).getPublicUrl(objectPath);
  }

  /// Menghapus foto profil milik pengguna di bucket `avatars` bila ada.
  Future<void> deleteAvatarFileIfOwned(String? avatarUrl) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;
    await _deleteStorageAvatarIfOwned(
      avatarUrl: avatarUrl,
      userId: user.id,
    );
  }

  Future<void> _deleteStorageAvatarIfOwned({
    required String? avatarUrl,
    required String userId,
    String? skipPath,
  }) async {
    if (avatarUrl == null || avatarUrl.isEmpty) return;
    const marker = '/storage/v1/object/public/$_avatarBucket/';
    final markerIndex = avatarUrl.indexOf(marker);
    if (markerIndex == -1) return;

    var objectPath = avatarUrl.substring(markerIndex + marker.length);
    final queryIdx = objectPath.indexOf('?');
    if (queryIdx != -1) {
      objectPath = objectPath.substring(0, queryIdx);
    }
    if (!objectPath.startsWith('$userId/') || objectPath == skipPath) return;

    try {
      await _supabase.storage.from(_avatarBucket).remove([objectPath]);
    } catch (_) {
      // Abaikan jika file lama sudah terhapus
    }
  }

  /// Memperbarui data profil akun (`full_name` dan/atau `avatar_url`) di tabel `users`.
  Future<UserModel> updateUserProfile({
    required String fullName,
    String? avatarUrl,
    bool clearAvatar = false,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const AuthException('Sesi pengguna tidak ditemukan.');
    }

    final trimmedName = fullName.trim();
    final payload = <String, dynamic>{
      'full_name': trimmedName,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    if (clearAvatar) {
      payload['avatar_url'] = null;
    } else if (avatarUrl != null) {
      payload['avatar_url'] = avatarUrl;
    }

    final data = await _supabase
        .from('users')
        .update(payload)
        .eq('user_id', user.id)
        .select()
        .single();

    try {
      await _supabase.auth.updateUser(
        UserAttributes(data: {'full_name': trimmedName}),
      );
    } catch (_) {
      // Metadata Auth opsional; tabel `users` adalah sumber utama profil
    }

    return UserModel.fromJson(data);
  }

  /// Mengambil data profil pengguna secara spesifik berdasarkan ID
  Future<UserModel?> _fetchUserProfileById(String idUser) async {
    try {
      final data = await _supabase
          .from('users')
          .select()
          .eq('user_id', idUser)
          .single();
      return UserModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }
}
