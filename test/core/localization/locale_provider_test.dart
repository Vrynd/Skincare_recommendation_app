import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/localization/locale_provider.dart';
import 'package:recommendation_app/features/home/models/product_filter.dart';
import 'package:recommendation_app/features/home/models/uv_risk_level.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocaleProvider', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('defaults to Indonesian locale', () async {
      final provider = LocaleProvider();
      await provider.loadLocale();

      expect(provider.locale, const Locale('id'));
      expect(provider.isIndonesian, isTrue);
      expect(provider.isEnglish, isFalse);
      expect(provider.languageValue, 'Indonesia');
      expect(provider.strings.isEnglish, isFalse);
    });

    test('loads saved English locale from SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({
        LocaleProvider.prefsKey: 'en',
      });

      final provider = LocaleProvider();
      await provider.loadLocale();

      expect(provider.locale, const Locale('en'));
      expect(provider.isEnglish, isTrue);
      expect(provider.isIndonesian, isFalse);
      expect(provider.languageValue, 'English');
      expect(provider.strings.isEnglish, isTrue);
    });

    test('switches language immediately, notifies listeners, and persists choice', () async {
      final provider = LocaleProvider();
      var notifyCount = 0;
      provider.addListener(() => notifyCount++);

      await provider.setLanguage('English');
      expect(provider.locale, const Locale('en'));
      expect(provider.isEnglish, isTrue);
      expect(provider.languageValue, 'English');
      expect(notifyCount, 1);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(LocaleProvider.prefsKey), 'en');

      // Setting the same language again should not emit redundant notifications
      await provider.setLanguage('English');
      expect(notifyCount, 1);

      await provider.setLanguage('Indonesia');
      expect(provider.locale, const Locale('id'));
      expect(provider.isIndonesian, isTrue);
      expect(provider.languageValue, 'Indonesia');
      expect(notifyCount, 2);
      expect(prefs.getString(LocaleProvider.prefsKey), 'id');
    });
  });

  group('AppStrings translations', () {
    test('provides accurate Indonesian and English translations across modules', () {
      final id = AppStrings(isEnglish: false);
      final en = AppStrings(isEnglish: true);

      // Common & Nav
      expect(id.common.navHistory, 'Riwayat');
      expect(en.common.navHistory, 'History');
      expect(id.common.navAccount, 'Akun Saya');
      expect(en.common.navAccount, 'Account');

      // Account
      expect(id.account.myAccount, 'Akun Saya');
      expect(en.account.myAccount, 'My Account');
      expect(id.account.language, 'Bahasa');
      expect(en.account.language, 'Language');

      // Auth
      expect(id.auth.rememberMe, 'Ingat Saya');
      expect(en.auth.rememberMe, 'Remember Me');

      // Home & Catalog & Detail & Favorites
      expect(id.home.viewAllProducts, 'Lihat Semua Produk');
      expect(en.home.viewAllProducts, 'View All Products');
      expect(id.home.uvRiskName(UVRiskLevel.high), 'Tinggi');
      expect(en.home.uvRiskName(UVRiskLevel.high), 'High');
      expect(
        id.home.sunscreenTypeFilterLabel(ProductCategoryTab.all),
        'Semua',
      );
      expect(
        en.home.sunscreenTypeFilterLabel(ProductCategoryTab.all),
        'All',
      );
      expect(id.home.favoritesTitle, 'Favorit');
      expect(en.home.favoritesTitle, 'Favorites');

      // History
      expect(id.history.today, 'Hari Ini');
      expect(en.history.today, 'Today');
      expect(id.history.matchPercent(92), '92% Cocok');
      expect(en.history.matchPercent(92), '92% Match');

      // Recommendation & Models
      expect(id.recommendation.tabToday, 'Hari Ini');
      expect(en.recommendation.tabToday, 'Today');
      expect(id.recommendation.viewFullResults, 'Lihat Hasil Lengkap');
      expect(en.recommendation.viewFullResults, 'View Full Results');
      expect(SkinTypeModel.getDisplay('oily'), 'Kulit Berminyak');
      expect(SkinTypeModel.getDisplay('oily', isEn: true), 'Oily Skin');
      expect(SkinConcernModel.getDisplay('acne'), 'Kulit Berjerawat');
      expect(
        SkinConcernModel.getDisplay('acne', isEn: true),
        'Acne-Prone Skin',
      );
    });
  });
}
