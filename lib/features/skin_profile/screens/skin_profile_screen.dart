import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/localization/sections/recommendation_strings.dart';
import 'package:recommendation_app/core/localization/sections/skin_profile_strings.dart';
import 'package:recommendation_app/core/themes/app_colors.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_bar.dart';
import 'package:recommendation_app/core/widgets/app_bottom_sheet.dart';
import 'package:recommendation_app/core/widgets/app_button.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_divider.dart';
import 'package:recommendation_app/core/widgets/app_navigation.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_scaffold.dart';
import 'package:recommendation_app/core/widgets/app_snackbar.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/core/widgets/app_tile.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';
import 'package:recommendation_app/features/rekomendasi/provider/recommendation_provider.dart';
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

  Future<bool> _saveProfile() async {
    final spStrings = context.l10nRead.skinProfile;
    if (_selectedSkinType == null ||
        _selectedActivity == null ||
        _selectedTexture == null ||
        _selectedFinish == null) {
      AppSnackBar.showError(context, spStrings.incompleteError);
      return false;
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
    if (!mounted) return true;
    AppSnackBar.showSuccess(context, spStrings.savedToast);
    context.pop();
    return true;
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

  void _openSingleOptionSheet<T>({
    required String title,
    required List<T> options,
    required T? selected,
    required String Function(T option) labelBuilder,
    String? Function(T option)? subtitleBuilder,
    required ValueChanged<T> onSelected,
  }) {
    final bottomPad = MediaQuery.of(context).padding.bottom + 20;
    AppBottomSheet.show(
      context: context,
      showHandle: true,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppBottomSheetHeader(title: title),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, bottomPad),
            child: AppContainer.bordered(
              borderRadius: AppRadius.br24,
              borderColor: context.colors.outline.withValues(alpha: 0.12),
              padding: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < options.length; i++) ...[
                    _SheetSingleOptionRow(
                      label: labelBuilder(options[i]),
                      subtitle: subtitleBuilder?.call(options[i]),
                      isSelected: options[i] == selected,
                      onTap: () {
                        onSelected(options[i]);
                        Navigator.pop(context);
                      },
                    ),
                    if (i < options.length - 1)
                      const AppDivider.dashed(indent: 0, endIndent: 0),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openSkinTypePicker(RecommendationProvider recProvider) {
    final l10n = context.l10nRead;
    final bottomPad = MediaQuery.of(context).padding.bottom + 20;
    if (recProvider.skinTypes.isEmpty && !recProvider.isLoading) {
      recProvider.loadFormOptions();
    }
    AppBottomSheet.show(
      context: context,
      showHandle: true,
      padding: EdgeInsets.zero,
      child: Consumer<RecommendationProvider>(
        builder: (sheetContext, liveRec, _) {
          final types = liveRec.skinTypes;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBottomSheetHeader(
                title: l10n.recommendation.skinTypeLabel,
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, bottomPad),
                child: liveRec.isLoading && types.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : AppContainer.bordered(
                        borderRadius: AppRadius.br24,
                        borderColor:
                            context.colors.outline.withValues(alpha: 0.12),
                        padding: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (int i = 0; i < types.length; i++) ...[
                              _SheetSingleOptionRow(
                                label:
                                    types[i].localizedName(isEn: l10n.isEnglish),
                                isSelected: types[i] == _selectedSkinType,
                                onTap: () {
                                  setState(() => _selectedSkinType = types[i]);
                                  Navigator.pop(sheetContext);
                                },
                              ),
                              if (i < types.length - 1)
                                const AppDivider.dashed(
                                  indent: 0,
                                  endIndent: 0,
                                ),
                            ],
                          ],
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openSkinConcernsPicker(RecommendationProvider recProvider) {
    final l10n = context.l10nRead;
    final recStrings = l10n.recommendation;
    final spStrings = l10n.skinProfile;
    if (recProvider.skinConcerns.isEmpty && !recProvider.isLoading) {
      recProvider.loadFormOptions();
    }

    final draft = List<SkinConcernModel>.from(_selectedConcerns);

    AppBottomSheet.show(
      context: context,
      showHandle: true,
      padding: EdgeInsets.zero,
      child: StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final liveRec = sheetContext.watch<RecommendationProvider>();
          final options = <SkinConcernModel>[
            _profileNoneConcern,
            ...liveRec.skinConcerns,
          ];
          final realCount = draft.where((c) => c.skinConcernId != 'none').length;

          void toggleConcern(SkinConcernModel concern) {
            setSheetState(() {
              if (concern.skinConcernId == 'none') {
                if (draft.contains(_profileNoneConcern)) {
                  draft.clear();
                } else {
                  draft
                    ..clear()
                    ..add(_profileNoneConcern);
                }
                return;
              }

              draft.removeWhere((c) => c.skinConcernId == 'none');
              if (draft.contains(concern)) {
                draft.remove(concern);
              } else if (draft.length < 2) {
                draft.add(concern);
              }
            });
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBottomSheetHeader(
                title: recStrings.skinConcernsLabel,
                subtitle: spStrings.concernMaxHint,
                trailing: Text(
                  '$realCount / 2',
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.outline,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                child: liveRec.isLoading && liveRec.skinConcerns.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : AppContainer.bordered(
                        borderRadius: AppRadius.br24,
                        borderColor:
                            context.colors.outline.withValues(alpha: 0.12),
                        padding: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (int i = 0; i < options.length; i++) ...[
                              _SheetMultiOptionRow(
                                label: options[i].skinConcernId == 'none'
                                    ? recStrings.noneConcernName
                                    : options[i]
                                        .localizedName(isEn: l10n.isEnglish),
                                isSelected: draft.contains(options[i]),
                                onTap: () => toggleConcern(options[i]),
                              ),
                              if (i < options.length - 1)
                                const AppDivider.dashed(
                                  indent: 0,
                                  endIndent: 0,
                                ),
                            ],
                          ],
                        ),
                      ),
              ),
              AppBottomSheetFooter(
                child: AppButton.primary(
                  title: spStrings.applySelectionBtn,
                  height: 50,
                  borderRadius: AppRadius.br16,
                  onTap: () {
                    setState(() => _selectedConcerns = List.from(draft));
                    Navigator.pop(sheetContext);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openActivityPicker() {
    final recStrings = context.l10nRead.recommendation;
    _openSingleOptionSheet<String>(
      title: recStrings.activityLabelTitle,
      options: _activities,
      selected: _selectedActivity,
      labelBuilder: recStrings.activityLabel,
      onSelected: (act) => setState(() => _selectedActivity = act),
    );
  }

  void _openTexturePicker() {
    final recStrings = context.l10nRead.recommendation;
    _openSingleOptionSheet<String>(
      title: recStrings.textureLabel,
      options: _textures,
      selected: _selectedTexture,
      labelBuilder: (t) => t,
      subtitleBuilder: (t) {
        final desc = recStrings.textureDescription(t);
        return desc.isNotEmpty ? desc : null;
      },
      onSelected: (tex) => setState(() => _selectedTexture = tex),
    );
  }

  void _openFinishPicker() {
    final recStrings = context.l10nRead.recommendation;
    _openSingleOptionSheet<String>(
      title: recStrings.finishLabel,
      options: _finishes,
      selected: _selectedFinish,
      labelBuilder: (f) => f,
      subtitleBuilder: (f) {
        final desc = recStrings.finishDescription(f);
        return desc.isNotEmpty ? desc : null;
      },
      onSelected: (fin) => setState(() => _selectedFinish = fin),
    );
  }

  String _resolveConcernsSummary(
    RecommendationStrings recStrings,
    SkinProfileStrings spStrings,
    bool isEn,
  ) {
    if (_selectedConcerns.isEmpty) return spStrings.notSelectedLabel;
    if (_selectedConcerns.every((c) => c.skinConcernId == 'none')) {
      return recStrings.noneConcernName;
    }
    return _selectedConcerns
        .where((c) => c.skinConcernId != 'none')
        .map((c) => c.localizedName(isEn: isEn))
        .join(', ');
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
            _ProfileStatusCard(profile: spProvider.profile),
            AppSpacing.v20,

            // ── Grup 1: Kondisi Kulit ──
            _ProfileSectionLabel(spStrings.sectionSkinCondition),
            AppSpacing.v8,
            AppContainer.bordered(
              borderRadius: AppRadius.br24,
              padding: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTile.modern(
                    icon: HugeIcons.strokeRoundedDroplet,
                    iconColor: AppColors.accentPurple,
                    title: recStrings.skinTypeLabel,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    showDivider: true,
                    onTap: () => _openSkinTypePicker(recProvider),
                    trailing: _SettingValueTrailing(
                      text: _selectedSkinType?.localizedName(
                            isEn: l10n.isEnglish,
                          ) ??
                          spStrings.notSelectedLabel,
                      isPlaceholder: _selectedSkinType == null,
                    ),
                  ),
                  AppTile.modern(
                    icon: HugeIcons.strokeRoundedAlert01,
                    iconColor: AppColors.accentOrange,
                    title: recStrings.skinConcernsLabel,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    onTap: () => _openSkinConcernsPicker(recProvider),
                    trailing: _SettingValueTrailing(
                      text: _resolveConcernsSummary(
                        recStrings,
                        spStrings,
                        l10n.isEnglish,
                      ),
                      isPlaceholder: _selectedConcerns.isEmpty,
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.v20,

            // ── Grup 2: Kebiasaan & Preferensi ──
            _ProfileSectionLabel(spStrings.sectionPreferences),
            AppSpacing.v8,
            AppContainer.bordered(
              borderRadius: AppRadius.br24,
              padding: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTile.modern(
                    icon: HugeIcons.strokeRoundedActivity01,
                    iconColor: AppColors.accentBlue,
                    title: recStrings.activityLabelTitle,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    showDivider: true,
                    onTap: _openActivityPicker,
                    trailing: _SettingValueTrailing(
                      text: _selectedActivity != null
                          ? recStrings.activityLabel(_selectedActivity!)
                          : spStrings.notSelectedLabel,
                      isPlaceholder: _selectedActivity == null,
                    ),
                  ),
                  AppTile.modern(
                    icon: HugeIcons.strokeRoundedSparkles,
                    iconColor: AppColors.accentTeal,
                    title: recStrings.textureLabel,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    showDivider: true,
                    onTap: _openTexturePicker,
                    trailing: _SettingValueTrailing(
                      text: _selectedTexture ?? spStrings.notSelectedLabel,
                      isPlaceholder: _selectedTexture == null,
                    ),
                  ),
                  AppTile.modern(
                    icon: HugeIcons.strokeRoundedCircle,
                    iconColor: AppColors.accentPink,
                    title: recStrings.finishLabel,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    onTap: _openFinishPicker,
                    trailing: _SettingValueTrailing(
                      text: _selectedFinish ?? spStrings.notSelectedLabel,
                      isPlaceholder: _selectedFinish == null,
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.v20,

            // ── Zona Peringatan / Pengingat Pembaruan ──
            _ProfileActionWarning(profile: spProvider.profile),
          ],
        ),
      ),
      bottomNavigationBar: AppContainer(
        width: double.infinity,
        borderRadius: AppRadius.only(topLeft: 32, topRight: 32),
        borderColor: context.colors.outline.withValues(alpha: 0.12),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        showShadow: false,
        child: SafeArea(
          top: false,
          child: _SlideActionButton(
            label: spProvider.hasProfile
                ? spStrings.slideToUpdateBtn
                : spStrings.slideToSaveBtn,
            isLoading: spProvider.isSaving,
            onConfirmed: _saveProfile,
          ),
        ),
      ),
    );
  }
}

/// Tombol geser (Slide-to-Confirm) untuk menyimpan atau memperbarui profil kulit.
class _SlideActionButton extends StatefulWidget {
  final String label;
  final bool isLoading;
  final Future<bool> Function() onConfirmed;

  const _SlideActionButton({
    required this.label,
    required this.isLoading,
    required this.onConfirmed,
  });

  @override
  State<_SlideActionButton> createState() => _SlideActionButtonState();
}

class _SlideActionButtonState extends State<_SlideActionButton>
    with SingleTickerProviderStateMixin {
  static const double _trackHeight = 56.0;
  static const double _thumbSize = 48.0;
  static const double _trackPadding = 4.0;
  static const double _confirmThreshold = 0.85;

  late final AnimationController _snapController;
  Animation<double>? _snapAnimation;

  double _dragOffset = 0.0;
  double _maxDrag = 0.0;
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() {
        final anim = _snapAnimation;
        if (anim != null && mounted) {
          setState(() => _dragOffset = anim.value);
        }
      });
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  void _animateTo(double target) {
    _snapAnimation = Tween<double>(begin: _dragOffset, end: target).animate(
      CurvedAnimation(parent: _snapController, curve: Curves.easeOutCubic),
    );
    _snapController.forward(from: 0.0);
  }

  void _onDragStart(DragStartDetails details) {
    if (_isConfirming || widget.isLoading) return;
    _snapController.stop();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_isConfirming || widget.isLoading || _maxDrag <= 0) return;
    setState(() {
      _dragOffset = (_dragOffset + details.delta.dx).clamp(0.0, _maxDrag);
    });
  }

  Future<void> _onDragEnd() async {
    if (_isConfirming || widget.isLoading || _maxDrag <= 0) return;
    final progress = (_dragOffset / _maxDrag).clamp(0.0, 1.0);

    if (progress >= _confirmThreshold) {
      HapticFeedback.mediumImpact();
      setState(() => _isConfirming = true);
      _animateTo(_maxDrag);

      bool succeeded = false;
      try {
        succeeded = await widget.onConfirmed();
      } finally {
        if (mounted && !succeeded) {
          setState(() => _isConfirming = false);
          _animateTo(0.0);
        }
      }
    } else {
      _animateTo(0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _isConfirming || widget.isLoading;

    return Semantics(
      button: true,
      label: widget.label,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _maxDrag = (constraints.maxWidth - _thumbSize - _trackPadding * 2)
              .clamp(0.0, double.infinity);
          final clampedOffset = _dragOffset.clamp(0.0, _maxDrag);
          final progress =
              _maxDrag > 0 ? (clampedOffset / _maxDrag).clamp(0.0, 1.0) : 0.0;
          final labelOpacity = (1.0 - progress * 1.4).clamp(0.0, 1.0);
          final fillWidth =
              (_thumbSize + _trackPadding * 2 + clampedOffset).clamp(
            _thumbSize + _trackPadding * 2,
            constraints.maxWidth,
          );

          return GestureDetector(
            onHorizontalDragStart: _onDragStart,
            onHorizontalDragUpdate: _onDragUpdate,
            onHorizontalDragEnd: (_) => _onDragEnd(),
            onHorizontalDragCancel: () {
              if (!busy) _animateTo(0.0);
            },
            child: Container(
              width: double.infinity,
              height: _trackHeight,
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHighest
                    .withValues(alpha: 0.55),
                borderRadius: AppRadius.br32,
                border: Border.all(
                  color: context.colors.outline.withValues(alpha: 0.16),
                  width: 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  // Pengisian progres lime cerah saat digeser (Alternatif 1)
                  if (clampedOffset > 0.5)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: fillWidth,
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.colors.primaryContainer,
                          borderRadius: AppRadius.br32,
                        ),
                      ),
                    ),

                  // Label aksi di tengah track
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 60),
                      child: Opacity(
                        opacity: busy ? 0.0 : labelOpacity,
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: context.colors.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Thumb pegangan geser
                  Positioned(
                    left: _trackPadding + clampedOffset,
                    top: _trackPadding,
                    child: Container(
                      width: _thumbSize,
                      height: _thumbSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.colors.primary,
                      ),
                      child: Center(
                        child: busy
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: context.colors.surface,
                                ),
                              )
                            : HugeIcon(
                                icon: HugeIcons.strokeRoundedArrowRight02,
                                color: context.colors.surface,
                                size: 20,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

int _profileDaysSince(DateTime updatedAt) {
  final now = DateTime.now();
  final local = updatedAt.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  final updatedDay = DateTime(local.year, local.month, local.day);
  return today.difference(updatedDay).inDays.clamp(0, 99999);
}

class _ProfileStatusCard extends StatelessWidget {
  final SkinProfileModel? profile;

  const _ProfileStatusCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final spStrings = context.l10n.skinProfile;
    final current = profile;

    if (current == null) {
      return AppContainer.bordered(
        borderRadius: AppRadius.br24,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  spStrings.statusSectionLabel,
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.outline,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                _StatusDotLabel(
                  color: context.colors.outline,
                  label: spStrings.statusNotSetBadge,
                ),
              ],
            ),
            AppSpacing.v8,
            Text(
              spStrings.statusNotSetTitle,
              style: context.text.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: context.colors.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              spStrings.statusNotSetDesc,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.outline,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }

    final daysSince = _profileDaysSince(current.updatedAt);
    final isStale = daysSince >= 30;
    final statusColor = isStale ? AppColors.accentOrange : AppColors.success;
    final statusLabel =
        isStale ? spStrings.statusReviewBadge : spStrings.statusFreshBadge;

    return AppContainer.bordered(
      borderRadius: AppRadius.br24,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                spStrings.statusSectionLabel,
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.outline,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              _StatusDotLabel(
                color: statusColor,
                label: statusLabel,
              ),
            ],
          ),
          AppSpacing.v8,
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  spStrings.formattedUpdatedAt(current.updatedAt),
                  style: context.text.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.colors.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              AppSpacing.h8,
              Text(
                spStrings.relativeUpdatedLabel(daysSince),
                style: context.text.labelMedium?.copyWith(
                  color: isStale
                      ? AppColors.accentOrange
                      : context.colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusDotLabel extends StatelessWidget {
  final Color color;
  final String label;

  const _StatusDotLabel({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: context.text.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _ProfileActionWarning extends StatelessWidget {
  final SkinProfileModel? profile;

  const _ProfileActionWarning({required this.profile});

  @override
  Widget build(BuildContext context) {
    final spStrings = context.l10n.skinProfile;
    final current = profile;
    final daysSince = current != null ? _profileDaysSince(current.updatedAt) : 0;
    final isStale = current != null && daysSince >= 30;
    final title =
        isStale ? spStrings.warningTitleStale : spStrings.warningTitleDefault;
    final message = isStale
        ? spStrings.bottomWarningStale(daysSince)
        : spStrings.bottomWarningDefault;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedAlert01,
              color: AppColors.accentOrange,
              size: 16,
            ),
          ),
          AppSpacing.h8,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: context.text.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isStale
                        ? AppColors.accentOrange
                        : context.colors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    height: 1.38,
                    fontFeatures: const [FontFeature.tabularFigures()],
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

class _ProfileSectionLabel extends StatelessWidget {
  final String text;
  const _ProfileSectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.text.labelSmall?.copyWith(
        color: context.colors.outline,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.9,
      ),
    );
  }
}

class _SettingValueTrailing extends StatelessWidget {
  final String text;
  final bool isPlaceholder;

  const _SettingValueTrailing({
    required this.text,
    required this.isPlaceholder,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 155),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: context.text.bodyMedium?.copyWith(
              color: isPlaceholder
                  ? context.colors.primary
                  : context.colors.outline,
              fontWeight: isPlaceholder ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 6),
        HugeIcon(
          icon: HugeIcons.strokeRoundedArrowRight01,
          size: 16,
          color: context.colors.outline.withValues(alpha: 0.7),
        ),
      ],
    );
  }
}

class _SheetSingleOptionRow extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _SheetSingleOptionRow({
    required this.label,
    this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: context.text.bodyLarge?.copyWith(
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: context.colors.onSurface,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.outline,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (isSelected) ...[
                AppSpacing.h12,
                Icon(
                  Icons.check_circle_rounded,
                  color: context.colors.primary,
                  size: 20,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetMultiOptionRow extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SheetMultiOptionRow({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color:
                      isSelected ? context.colors.primary : Colors.transparent,
                  borderRadius: AppRadius.br8,
                  border: Border.all(
                    color: isSelected
                        ? context.colors.primary
                        : context.colors.outline.withValues(alpha: 0.35),
                    width: 1.3,
                  ),
                ),
                child: isSelected
                    ? Icon(
                        Icons.check,
                        color: context.colors.surface,
                        size: 14,
                      )
                    : null,
              ),
              AppSpacing.h12,
              Expanded(
                child: Text(
                  label,
                  style: context.text.bodyLarge?.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: context.colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
