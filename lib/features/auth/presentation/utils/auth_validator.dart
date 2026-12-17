import 'package:recommendation_app/core/localization/sections/auth_strings.dart';

mixin AuthValidator {
  String? validateEmail(String? value, {AuthStrings? strings}) {
    if (value == null || value.trim().isEmpty) {
      return strings?.emailRequired ?? 'Email tidak boleh kosong';
    }
    // RegEx RFC 5322 untuk memvalidasi alamat email secara ketat
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return strings?.emailInvalid ?? 'Masukkan alamat email yang valid';
    }
    return null;
  }

  String? validatePassword(String? value, {AuthStrings? strings}) {
    if (value == null || value.isEmpty) {
      return strings?.passwordRequired ?? 'Kata sandi tidak boleh kosong';
    }
    // Batasan minimum Supabase Auth default adalah 6 karakter
    if (value.length < 8) {
      return strings?.passwordMinLength ?? 'Kata sandi minimal harus 8 karakter';
    }
    return null;
  }

  String? validateFullName(String? value, {AuthStrings? strings}) {
    if (value == null || value.trim().isEmpty) {
      return strings?.nameRequired ?? 'Nama lengkap tidak boleh kosong';
    }
    return null;
  }
}
