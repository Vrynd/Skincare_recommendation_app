import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/locale_provider.dart';
import 'package:recommendation_app/core/localization/sections/account_strings.dart';
import 'package:recommendation_app/core/localization/sections/auth_strings.dart';
import 'package:recommendation_app/core/localization/sections/common_strings.dart';
import 'package:recommendation_app/core/localization/sections/evaluation_strings.dart';
import 'package:recommendation_app/core/localization/sections/history_strings.dart';
import 'package:recommendation_app/core/localization/sections/home_strings.dart';
import 'package:recommendation_app/core/localization/sections/recommendation_strings.dart';
import 'package:recommendation_app/core/localization/sections/skin_profile_strings.dart';

/// Kamus terpusat seluruh teks UI aplikasi dalam Bahasa Indonesia (`id`) dan English (`en`).
class AppStrings {
  final bool isEnglish;
  final CommonStrings common;
  final AccountStrings account;
  final AuthStrings auth;
  final HomeStrings home;
  final HistoryStrings history;
  final RecommendationStrings recommendation;
  final EvaluationStrings evaluation;
  final SkinProfileStrings skinProfile;

  factory AppStrings({required bool isEnglish}) {
    if (isEnglish) {
      return const AppStrings._en();
    }
    return const AppStrings._id();
  }

  const AppStrings._en()
      : isEnglish = true,
        common = const CommonStrings(isEn: true),
        account = const AccountStrings(isEn: true),
        auth = const AuthStrings(isEn: true),
        home = const HomeStrings(isEn: true),
        history = const HistoryStrings(isEn: true),
        recommendation = const RecommendationStrings(isEn: true),
        evaluation = const EvaluationStrings(isEn: true),
        skinProfile = const SkinProfileStrings(isEn: true);

  const AppStrings._id()
      : isEnglish = false,
        common = const CommonStrings(isEn: false),
        account = const AccountStrings(isEn: false),
        auth = const AuthStrings(isEn: false),
        home = const HomeStrings(isEn: false),
        history = const HistoryStrings(isEn: false),
        recommendation = const RecommendationStrings(isEn: false),
        evaluation = const EvaluationStrings(isEn: false),
        skinProfile = const SkinProfileStrings(isEn: false);
}

extension AppLocalizationContext on BuildContext {
  /// Mengakses string lokal secara reaktif di dalam method `build`.
  AppStrings get l10n => watch<LocaleProvider>().strings;

  /// Mengakses string lokal tanpa subscribe (aman dipakai di callback/handler).
  AppStrings get l10nRead => read<LocaleProvider>().strings;
}
