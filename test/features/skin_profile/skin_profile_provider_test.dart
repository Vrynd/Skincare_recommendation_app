import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';
import 'package:recommendation_app/features/rekomendasi/provider/recommendation_form_provider.dart';
import 'package:recommendation_app/features/skin_profile/models/skin_profile_model.dart';
import 'package:recommendation_app/features/skin_profile/provider/skin_profile_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const oilySkin = SkinTypeModel(
    skinTypeId: 'st-oily',
    skinTypeCode: 'oily',
    skinTypeName: 'oily',
    description: '',
  );

  const acneConcern = SkinConcernModel(
    skinConcernId: 'sc-acne',
    skinConcernCode: 'acne',
    skinConcernName: 'acne',
    description: '',
  );

  group('SkinProfileProvider & RecommendationFormProvider integration', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('persists and isolates skin profile per user', () async {
      final provider = SkinProfileProvider();
      await provider.syncUser('user-1');
      expect(provider.hasProfile, isFalse);

      final profile = SkinProfileModel(
        skinType: oilySkin,
        skinConcerns: const [acneConcern],
        activity: 'Di Luar Ruangan',
        texturePreference: 'Gel',
        finishPreference: 'Matte',
        updatedAt: DateTime(2026, 12, 19),
      );

      await provider.saveProfile(profile);
      expect(provider.hasProfile, isTrue);
      expect(provider.profile?.skinType.skinTypeCode, 'oily');

      // Different user should not see user-1's profile
      await provider.syncUser('user-2');
      expect(provider.hasProfile, isFalse);

      // Switching back to user-1 reloads saved profile
      await provider.syncUser('user-1');
      expect(provider.hasProfile, isTrue);
      expect(provider.profile?.texturePreference, 'Gel');
      expect(provider.profile?.finishPreference, 'Matte');

      await provider.clearProfile();
      expect(provider.hasProfile, isFalse);
    });

    test('applySkinProfile populates RecommendationFormProvider fields', () {
      final formProvider = RecommendationFormProvider();
      final profile = SkinProfileModel(
        skinType: oilySkin,
        skinConcerns: const [acneConcern],
        activity: 'Olahraga',
        texturePreference: 'Gel',
        finishPreference: 'Matte',
        updatedAt: DateTime(2026, 12, 19),
      );

      formProvider.applySkinProfile(profile);

      expect(formProvider.selectedSkinType, oilySkin);
      expect(formProvider.selectedSkinProblems, [acneConcern]);
      expect(formProvider.selectedActivity, 'Olahraga');
      expect(formProvider.selectedTexture, 'Gel');
      expect(formProvider.selectedFinish, 'Matte');
      expect(formProvider.isFormValid, isTrue);
    });

    test(
      'applySkinProfile preserves non-default texture (e.g. Spray/Cream) for oily skin',
      () {
        final formProvider = RecommendationFormProvider();
        final profile = SkinProfileModel(
          skinType: oilySkin,
          skinConcerns: const [acneConcern],
          activity: 'Di Luar Ruangan',
          texturePreference: 'Spray',
          finishPreference: 'Natural',
          updatedAt: DateTime(2026, 12, 20),
        );

        formProvider.applySkinProfile(profile);

        expect(formProvider.selectedTexture, 'Spray');
        expect(formProvider.dynamicTextures, contains('Spray'));
        expect(formProvider.isFormValid, isTrue);
      },
    );
  });
}
