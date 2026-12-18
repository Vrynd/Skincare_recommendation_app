import 'package:flutter/foundation.dart';
import 'package:recommendation_app/features/skin_profile/models/skin_profile_model.dart';
import 'package:recommendation_app/features/skin_profile/services/skin_profile_storage_service.dart';

/// Provider untuk mengelola state Profil Kulit pengguna lintas fitur
/// (Akun Saya, Evaluasi Kecocokan, dan Buat Rekomendasi).
class SkinProfileProvider extends ChangeNotifier {
  final SkinProfileStorageService _storage;

  SkinProfileProvider({SkinProfileStorageService? storage})
      : _storage = storage ?? SkinProfileStorageService();

  String? _activeUserId;
  bool _hasSyncedOnce = false;
  bool _isLoading = false;
  bool _isSaving = false;
  SkinProfileModel? _profile;

  SkinProfileModel? get profile => _profile;
  bool get hasProfile => _profile != null;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;

  Future<void> syncUser(String? userId) async {
    final normalized = (userId ?? '').trim();
    if (_hasSyncedOnce && _activeUserId == normalized) return;

    _activeUserId = normalized;
    _hasSyncedOnce = true;

    if (normalized.isEmpty) {
      _profile = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _profile = await _storage.loadProfile(normalized);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveProfile(SkinProfileModel profile) async {
    _isSaving = true;
    notifyListeners();

    try {
      await _storage.saveProfile(_activeUserId, profile);
      _profile = profile;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> clearProfile() async {
    await _storage.clearProfile(_activeUserId);
    _profile = null;
    notifyListeners();
  }
}
