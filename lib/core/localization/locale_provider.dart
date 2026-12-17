import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';

/// Mengelola bahasa aktif aplikasi secara global dan menyimpannya ke SharedPreferences.
class LocaleProvider extends ChangeNotifier {
  static const String prefsKey = 'app_language_code';
  static const String indonesiaCode = 'id';
  static const String englishCode = 'en';

  static const String indonesiaOptionValue = 'Indonesia';
  static const String englishOptionValue = 'English';

  Locale _locale = const Locale(indonesiaCode);
  bool _isLoaded = false;

  LocaleProvider({Locale? initialLocale}) {
    if (initialLocale != null) {
      _locale = _normalizeLocale(initialLocale.languageCode);
      _isLoaded = true;
    }
  }

  Locale get locale => _locale;
  bool get isEnglish => _locale.languageCode == englishCode;
  bool get isIndonesian => _locale.languageCode == indonesiaCode;
  bool get isLoaded => _isLoaded;

  /// Nilai opsi tampilan untuk bottom sheet pemilihan bahasa (`Indonesia` / `English`).
  String get languageValue =>
      isEnglish ? englishOptionValue : indonesiaOptionValue;

  /// Kamus string aktif yang sesuai dengan bahasa terpilih.
  AppStrings get strings => AppStrings(isEnglish: isEnglish);

  /// Memuat preferensi bahasa tersimpan dari SharedPreferences.
  Future<void> loadLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(prefsKey);
      if (savedCode != null) {
        _locale = _normalizeLocale(savedCode);
      }
    } catch (e) {
      debugPrint('LocaleProvider loadLocale error: $e');
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  /// Mengubah bahasa berdasarkan nilai opsi sheet (`Indonesia` / `English`) atau kode (`id` / `en`).
  Future<void> setLanguage(String languageOrCode) async {
    final normalized = _normalizeLocale(languageOrCode);
    await setLocale(normalized);
  }

  /// Mengubah locale aktif dan menyimpannya secara persisten.
  Future<void> setLocale(Locale newLocale) async {
    final normalized = _normalizeLocale(newLocale.languageCode);
    final changed = _locale.languageCode != normalized.languageCode;
    _locale = normalized;
    _isLoaded = true;
    if (changed) {
      notifyListeners();
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefsKey, normalized.languageCode);
    } catch (e) {
      debugPrint('LocaleProvider setLocale error: $e');
    }
  }

  static Locale _normalizeLocale(String value) {
    final lower = value.trim().toLowerCase();
    if (lower == englishCode || lower == 'english') {
      return const Locale(englishCode);
    }
    return const Locale(indonesiaCode);
  }
}
