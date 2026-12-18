import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_bar.dart';
import 'package:recommendation_app/core/widgets/app_button.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_navigation.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_scaffold.dart';
import 'package:recommendation_app/core/widgets/app_snackbar.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';
import 'package:recommendation_app/features/rekomendasi/provider/recommendation_provider.dart';
import 'package:recommendation_app/features/rekomendasi/widgets/multiple_choice.dart';
import 'package:recommendation_app/features/rekomendasi/widgets/single_choice.dart';
import 'package:recommendation_app/features/skin_profile/models/skin_profile_model.dart';
import 'package:recommendation_app/features/skin_profile/provider/skin_profile_provider.dart';

const _profileNoneConcern = SkinConcernModel(
  skinConcernId: 'none',
  skinConcernCode: 'none',
  skinConcernName: 'Tidak Ada',
  description: 'Tidak memiliki masalah kulit tertentu',
);

/// Halaman pengaturan Profil Kulit pengguna pada menu Akun Saya.
class SkinProfileScreen extends StatefulWidget {
  const SkinProfileScreen({super.key});

  @override
  State<SkinProfileScreen> createState() => _SkinProfileScreenState();
}

class _SkinProfileScreenState extends State<SkinProfileScreen> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;

  SkinTypeModel? _selectedSkinType;
  List<SkinConcernModel> _selectedConcerns = [];
  String? _selectedActivity;
  String? _selectedTexture;
  String? _selectedFinish;
  bool _initializedFromSaved = false;

  static const List<String> _activities = [
    'Di Dalam Ruangan',
    'Di Luar Ruangan',
    'Olahraga',
    'Berenang',
  ];

  static const List<String> _textures = [
    'Gel',
    'Watery',
    'Serum',
    'Cream',
    'Lotion',
    'Milk',
    'Stick',
    'Spray',
  ];

  static const List<String> _finishes = [
    'Matte',
    'Dewy',
    'Natural',
    'Tone-Up',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RecommendationProvider>().loadFormOptions();
      _hydrateFromProvider();
    });
  }

  void _hydrateFromProvider() {
    if (_initializedFromSaved) return;
    final saved = context.read<SkinProfileProvider>().profile;
    if (saved != null) {
      setState(() {
        _selectedSkinType = saved.skinType;
        _selectedConcerns = saved.skinConcerns.isEmpty
            ? [_profileNoneConcern]
            : List<SkinConcernModel>.from(saved.skinConcerns);
        _selectedActivity = saved.activity;
        _selectedTexture = saved.texturePreference;
        _selectedFinish = saved.finishPreference;
        _initializedFromSaved = true;
      });
    } else {
      _initializedFromSaved = true;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final clamped = _scrollController.offset.clamp(0.0, 40.0);
    if (clamped != _scrollOffset) {
      setState(() => _scrollOffset = clamped);
    }
  }

  Future<void> _saveProfile() async {
    final spStrings = context.l10nRead.skinProfile;
    if (_selectedSkinType == null ||
        _selectedActivity == null ||
        _selectedTexture == null ||
        _selectedFinish == null) {
      AppSnackBar.showError(context, spStrings.incompleteError);
      return;
    }

    final profile = SkinProfileModel(
      skinType: _selectedSkinType!,
      skinConcerns: _selectedConcerns,
      activity: _selectedActivity!,
      texturePreference: _selectedTexture!,
      finishPreference: _selectedFinish!,
      updatedAt: DateTime.now(),
    );

    await context.read<SkinProfileProvider>().saveProfile(profile);
    if (!mounted) return;
    AppSnackBar.showSuccess(context, spStrings.savedToast);
    context.pop();
  }

  Future<void> _clearProfile() async {
    final spStrings = context.l10nRead.skinProfile;
    await context.read<SkinProfileProvider>().clearProfile();
    if (!mounted) return;
    setState(() {
      _selectedSkinType = null;
      _selectedConcerns = [];
      _selectedActivity = null;
      _selectedTexture = null;
      _selectedFinish = null;
    });
    AppSnackBar.showSuccess(context, spStrings.clearedToast);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spStrings = l10n.skinProfile;
    final recStrings = l10n.recommendation;
    final recProvider = context.watch<RecommendationProvider>();
    final spProvider = context.watch<SkinProfileProvider>();

    return AppScaffold(
      backgroundColor: context.colors.lightBackground,
      appBar: AppAppBar(
        title: spStrings.screenTitle,
        scrollOffset: _scrollOffset,
        leadingWidth: 66,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: NavigationCircleButton(
              size: 48,
              onTap: () => context.pop(),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedArrowLeft02,
                color: context.colors.onSurface,
                size: 24,
              ),
            ),
          ),
        ),
        actions: [
          if (spProvider.hasProfile)
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Center(
                child: NavigationCircleButton(
                  size: 48,
                  onTap: _clearProfile,
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedDelete02,
                    color: context.colors.error,
                    size: 20,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Text(
              spStrings.screenSubtitle,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            AppSpacing.v16,

            SingleChoice<SkinTypeModel>(
              indexNumber: '01',
              question: recStrings.qSkinType,
              options: recProvider.skinTypes,
              selectedOption: _selectedSkinType,
              optionLabelBuilder: (type) =>
                  type.localizedName(isEn: l10n.isEnglish),
              isLoading:
                  recProvider.isLoading && recProvider.skinTypes.isEmpty,
              onOptionSelected: (type) {
                setState(() => _selectedSkinType = type);
              },
            ),
            AppSpacing.v16,

            MultipleChoice<SkinConcernModel>(
              indexNumber: '02',
              question: recStrings.qSkinConcern,
              options: [
                _profileNoneConcern,
                ...recProvider.skinConcerns,
              ],
              selectedOptions: _selectedConcerns,
              onOptionsChanged: (concerns) {
                final noneAdded = concerns.contains(_profileNoneConcern) &&
                    !_selectedConcerns.contains(_profileNoneConcern);
                setState(() {
                  if (noneAdded) {
                    _selectedConcerns = [_profileNoneConcern];
                  } else {
                    _selectedConcerns = concerns
                        .where((c) => c != _profileNoneConcern)
                        .toList();
                  }
                });
              },
              optionLabelBuilder: (concern) =>
                  concern.skinConcernId == 'none'
                      ? recStrings.noneConcernName
                      : concern.localizedName(isEn: l10n.isEnglish),
              isLoading:
                  recProvider.isLoading && recProvider.skinConcerns.isEmpty,
            ),
            AppSpacing.v16,

            SingleChoice<String>(
              indexNumber: '03',
              question: recStrings.qRoutineActivity,
              options: _activities,
              selectedOption: _selectedActivity,
              optionLabelBuilder: recStrings.activityLabel,
              onOptionSelected: (act) {
                setState(() => _selectedActivity = act);
              },
            ),
            AppSpacing.v16,

            SingleChoice<String>(
              indexNumber: '04',
              question: recStrings.qTexture,
              options: _textures,
              selectedOption: _selectedTexture,
              optionLabelBuilder: (t) => t,
              onOptionSelected: (tex) {
                setState(() => _selectedTexture = tex);
              },
            ),
            if (_selectedTexture != null &&
                recStrings.textureDescription(_selectedTexture!).isNotEmpty) ...[
              AppSpacing.v12,
              _ProfileInfoNote(
                title: recStrings.textureInfoTitle(_selectedTexture!),
                description: recStrings.textureDescription(_selectedTexture!),
              ),
            ],
            AppSpacing.v16,

            SingleChoice<String>(
              indexNumber: '05',
              question: recStrings.qFinish,
              options: _finishes,
              selectedOption: _selectedFinish,
              optionLabelBuilder: (f) => f,
              onOptionSelected: (fin) {
                setState(() => _selectedFinish = fin);
              },
            ),
            if (_selectedFinish != null &&
                recStrings.finishDescription(_selectedFinish!).isNotEmpty) ...[
              AppSpacing.v12,
              _ProfileInfoNote(
                title: recStrings.finishInfoTitle(_selectedFinish!),
                description: recStrings.finishDescription(_selectedFinish!),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: AppContainer(
        width: double.infinity,
        borderRadius: AppRadius.only(topLeft: 32, topRight: 32),
        borderColor: context.colors.outline.withValues(alpha: 0.12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        showShadow: false,
        child: SafeArea(
          top: false,
          child: AppButton.primary(
            title: spProvider.hasProfile ? spStrings.updateBtn : spStrings.saveBtn,
            height: 52,
            borderRadius: AppRadius.br32,
            isLoading: spProvider.isSaving,
            onTap: _saveProfile,
          ),
        ),
      ),
    );
  }
}

class _ProfileInfoNote extends StatelessWidget {
  final String title;
  final String description;

  const _ProfileInfoNote({
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return AppContainer(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: AppRadius.br16,
      color: context.colors.primary,
      opacity: 0.08,
      showBorder: true,
      borderColor: context.colors.primary.withValues(alpha: 0.2),
      showShadow: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedInformationCircle,
              color: context.colors.primary,
              size: 18,
            ),
          ),
          AppSpacing.h12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: context.text.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.colors.primary,
                  ),
                ),
                AppSpacing.v4,
                Text(
                  description,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
