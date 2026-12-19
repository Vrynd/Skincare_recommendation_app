import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/routes/app_router.dart';
import 'package:recommendation_app/core/themes/app_colors.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/utils/product_asset_util.dart';
import 'package:recommendation_app/core/widgets/app_bar.dart';
import 'package:recommendation_app/core/widgets/app_bottom_sheet.dart';
import 'package:recommendation_app/core/widgets/app_button.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_divider.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_scaffold.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/core/widgets/app_tile.dart';
import 'package:recommendation_app/features/evaluation/models/evaluation_models.dart';
import 'package:recommendation_app/features/evaluation/provider/evaluation_provider.dart';
import 'package:recommendation_app/features/evaluation/widgets/evaluation_location_selector_sheet.dart';
import 'package:recommendation_app/features/evaluation/widgets/evaluation_product_picker_sheet.dart';
import 'package:recommendation_app/features/home/provider/home_location_provider.dart';
import 'package:recommendation_app/features/skin_profile/models/skin_profile_model.dart';
import 'package:recommendation_app/features/skin_profile/provider/skin_profile_provider.dart';

/// Halaman utama untuk mengevaluasi kecocokan produk sunscreen yang dimiliki pengguna.
/// Urutan struktur: Lokasi -> Kategori Risiko -> Profil Kulit (collapse) -> Pilih Produk -> Hasil Ringkas Live.
class EvaluationScreen extends StatefulWidget {
  const EvaluationScreen({super.key});

  @override
  State<EvaluationScreen> createState() => _EvaluationScreenState();
}

class _EvaluationScreenState extends State<EvaluationScreen> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;

  static const List<String> _activities = [
    'Di Dalam Ruangan',
    'Di Luar Ruangan',
    'Olahraga',
    'Berenang',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final evalProvider = context.read<EvaluationProvider>();
      final locationProvider = context.read<HomeLocationProvider>();
      evalProvider.loadProducts();
      evalProvider.syncGpsDaytimePeakUv(locationProvider);
    });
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

  void _openProductPicker(EvaluationProvider evalProvider) {
    if (evalProvider.products.isEmpty && !evalProvider.isLoadingProducts) {
      evalProvider.loadProducts(force: true);
    }
    EvaluationProductPickerSheet.show(
      context: context,
      products: evalProvider.products,
      selectedProduct: evalProvider.selectedProduct,
      onProductSelected: (product) {
        evalProvider.setSelectedProduct(product);
      },
    );
  }

  void _openActivityQuickPicker(
    EvaluationProvider evalProvider,
    SkinProfileModel profile,
  ) {
    final recStrings = context.l10nRead.recommendation;
    final current = evalProvider.selectedActivity ?? profile.activity;

    final bottomPad = MediaQuery.of(context).padding.bottom + 20;
    AppBottomSheet.show(
      context: context,
      showHandle: true,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppBottomSheetHeader(title: recStrings.activityLabelTitle),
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
                  for (int i = 0; i < _activities.length; i++) ...[
                    AppTile.modern(
                      icon: HugeIcons.strokeRoundedActivity01,
                      iconColor: _activities[i] == current
                          ? context.colors.primary
                          : context.colors.outline,
                      title: recStrings.activityLabel(_activities[i]),
                      trailing: _activities[i] == current
                          ? Icon(
                              Icons.check_circle_rounded,
                              color: context.colors.primary,
                              size: 20,
                            )
                          : null,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      showDivider: i < _activities.length - 1,
                      onTap: () {
                        evalProvider.setSelectedActivity(_activities[i]);
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final evalStrings = l10n.evaluation;
    final evalProvider = context.watch<EvaluationProvider>();
    final spProvider = context.watch<SkinProfileProvider>();
    final locationProvider = context.watch<HomeLocationProvider>();

    final liveResult = evalProvider.computeLiveEvaluation(
      locationProvider: locationProvider,
      skinProfile: spProvider.profile,
    );

    return AppScaffold(
      backgroundColor: context.colors.lightBackground,
      appBar: AppAppBar(
        title: evalStrings.screenTitle,
        scrollOffset: _scrollOffset,
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 136),
          children: [
            // ── 1 & 2. Lokasi -> Kategori Risiko & Nilai Indeks UV ──
            _EvaluationLocationCard(
              evalProvider: evalProvider,
              locationProvider: locationProvider,
            ),
            AppSpacing.v16,

            // ── 3. Segmen Profil Kulit (Collapse by default) ──
            _SkinProfileSummarySection(
              profile: spProvider.profile,
              activityOverride: evalProvider.selectedActivity,
              onSetupOrEditTap: () => context.push(AppRouter.skinProfilePath),
              onActivityTap: spProvider.profile == null
                  ? null
                  : () => _openActivityQuickPicker(
                        evalProvider,
                        spProvider.profile!,
                      ),
            ),
            AppSpacing.v16,

            // ── 4. Pilih Produk (Gaya Upload File + Kartu Terpilih) ──
            _ProductUploadSection(
              product: evalProvider.selectedProduct,
              isLoading: evalProvider.isLoadingProducts,
              hasError: evalProvider.productsError != null,
              onPickTap: () => _openProductPicker(evalProvider),
              onRemoveTap: () => evalProvider.setSelectedProduct(null),
              onRetry: () => evalProvider.loadProducts(force: true),
            ),

            // ── 5. Kartu Hasil Ringkas Otomatis (Live) ──
            AnimatedSize(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              child: evalProvider.selectedProduct == null
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: _LiveEvaluationSummaryCard(
                        skinProfile: spProvider.profile,
                        result: liveResult,
                        onSetupProfileTap: () =>
                            context.push(AppRouter.skinProfilePath),
                        onViewDetailTap: () =>
                            context.push(AppRouter.evaluationResultPath),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveEvaluationSummaryCard extends StatelessWidget {
  final SkinProfileModel? skinProfile;
  final EvaluationResult? result;
  final VoidCallback onSetupProfileTap;
  final VoidCallback onViewDetailTap;

  const _LiveEvaluationSummaryCard({
    required this.skinProfile,
    required this.result,
    required this.onSetupProfileTap,
    required this.onViewDetailTap,
  });

  Color _verdictColor(EvaluationVerdict verdict) {
    return switch (verdict) {
      EvaluationVerdict.highlySuitable => AppColors.success,
      EvaluationVerdict.suitable => AppColors.accentBlue,
      EvaluationVerdict.fairlySuitable => AppColors.accentOrange,
      EvaluationVerdict.reconsider => AppColors.accentRed,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final evalStrings = l10n.evaluation;
    final spStrings = l10n.skinProfile;

    if (skinProfile == null) {
      return AppContainer.bordered(
        borderRadius: AppRadius.br24,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              spStrings.summaryEmptyTitle,
              style: context.text.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: context.colors.onSurface,
              ),
            ),
            AppSpacing.v4,
            Text(
              evalStrings.liveProfileMissingNote,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.outline,
                height: 1.4,
              ),
            ),
            AppSpacing.v16,
            AppButton.outline(
              title: spStrings.setupProfileBtn,
              height: 46,
              borderRadius: AppRadius.br16,
              onTap: onSetupProfileTap,
            ),
          ],
        ),
      );
    }

    final activeResult = result;
    if (activeResult == null) {
      return const SizedBox.shrink();
    }

    final verdictColor = _verdictColor(activeResult.verdict);
    final matchedCount =
        activeResult.criteria.where((c) => c.isFullyMet).length;
    final totalCount = activeResult.criteria.length;

    return AppContainer.bordered(
      borderRadius: AppRadius.br24,
      borderColor: verdictColor.withValues(alpha: 0.35),
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onViewDetailTap,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Skor besar + Kategori + 1 kalimat ringkasan
              Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          evalStrings.matchScoreLabel,
                          style: context.text.labelSmall?.copyWith(
                            color: context.colors.outline,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${activeResult.matchScore}%',
                          style: context.text.displaySmall?.copyWith(
                            color: verdictColor,
                            fontWeight: FontWeight.bold,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.h16,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: verdictColor.withValues(alpha: 0.12),
                              borderRadius: AppRadius.br24,
                            ),
                            child: Text(
                              evalStrings.verdictLabel(activeResult.verdict),
                              style: context.text.labelMedium?.copyWith(
                                color: verdictColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          AppSpacing.v8,
                          Text(
                            evalStrings.verdictHeadlineSummary(activeResult),
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const AppDivider.dashed(indent: 0, endIndent: 0),

              // 2. Sorotan kriteria
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      evalStrings.criteriaMatchedCount(
                        matchedCount,
                        totalCount,
                      ),
                      style: context.text.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.colors.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      evalStrings.liveFocusNote(activeResult),
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.outline,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const AppDivider.dashed(indent: 0, endIndent: 0),

              // 3. Footer: disclaimer singkat + aksi lihat rincian
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        evalStrings.shortDisclaimer,
                        style: context.text.labelSmall?.copyWith(
                          color: context.colors.outline,
                        ),
                      ),
                    ),
                    AppSpacing.h12,
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          evalStrings.viewDetailsLink,
                          style: context.text.labelMedium?.copyWith(
                            color: context.colors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedArrowRight01,
                          size: 16,
                          color: context.colors.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkinProfileSummarySection extends StatefulWidget {
  final SkinProfileModel? profile;
  final String? activityOverride;
  final VoidCallback onSetupOrEditTap;
  final VoidCallback? onActivityTap;

  const _SkinProfileSummarySection({
    required this.profile,
    this.activityOverride,
    required this.onSetupOrEditTap,
    this.onActivityTap,
  });

  @override
  State<_SkinProfileSummarySection> createState() =>
      _SkinProfileSummarySectionState();
}

class _SkinProfileSummarySectionState
    extends State<_SkinProfileSummarySection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spStrings = l10n.skinProfile;
    final current = widget.profile;

    final headerTitle =
        current == null ? spStrings.summaryEmptyTitle : spStrings.summaryTitle;

    return AppContainer.bordered(
      borderRadius: AppRadius.br24,
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
              focusColor: Colors.transparent,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        headerTitle,
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.colors.onSurface,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: _isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: context.colors.onSurfaceVariant,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: !_isExpanded
                ? const SizedBox.shrink()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppDivider.dashed(indent: 0, endIndent: 0),
                      if (current == null)
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                spStrings.summaryEmptyDesc,
                                style: context.text.bodySmall?.copyWith(
                                  color: context.colors.outline,
                                  height: 1.45,
                                ),
                              ),
                              AppSpacing.v16,
                              AppButton.outline(
                                title: spStrings.setupProfileBtn,
                                height: 48,
                                borderRadius: AppRadius.br20,
                                onTap: widget.onSetupOrEditTap,
                              ),
                            ],
                          ),
                        )
                      else
                        _buildProfileRows(
                          context,
                          current: current,
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileRows(
    BuildContext context, {
    required SkinProfileModel current,
  }) {
    final l10n = context.l10n;
    final spStrings = l10n.skinProfile;
    final recStrings = l10n.recommendation;
    final activeConcerns = current.activeConcerns;
    final concernText = activeConcerns.isEmpty
        ? recStrings.noneConcernName
        : activeConcerns
            .map((c) => c.localizedName(isEn: l10n.isEnglish))
            .join(', ');
    final effectiveActivity = widget.activityOverride ?? current.activity;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppTile.modern(
          icon: HugeIcons.strokeRoundedDroplet,
          iconColor: AppColors.accentPurple,
          title: recStrings.skinTypeLabel,
          value: current.skinType.localizedName(isEn: l10n.isEnglish),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          showDivider: true,
        ),
        AppTile.modern(
          icon: HugeIcons.strokeRoundedAlert01,
          iconColor: AppColors.accentOrange,
          title: recStrings.skinConcernsLabel,
          trailing: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 170),
            child: Text(
              concernText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.outline,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          showDivider: true,
        ),
        AppTile.modern(
          icon: HugeIcons.strokeRoundedActivity01,
          iconColor: AppColors.accentBlue,
          title: recStrings.activityLabelTitle,
          subtitle: spStrings.quickActivityOverride,
          value: recStrings.activityLabel(effectiveActivity),
          onTap: widget.onActivityTap,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          showDivider: true,
        ),
        AppTile.modern(
          icon: HugeIcons.strokeRoundedSparkles,
          iconColor: AppColors.accentTeal,
          title: recStrings.textureLabel,
          value: current.texturePreference,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          showDivider: true,
        ),
        AppTile.modern(
          icon: HugeIcons.strokeRoundedCircle,
          iconColor: AppColors.accentPink,
          title: recStrings.finishLabel,
          value: current.finishPreference,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          showDivider: true,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: SizedBox(
            width: double.infinity,
            child: AppButton.outline(
              title: spStrings.editProfileAction,
              height: 44,
              borderRadius: AppRadius.br16,
              onTap: widget.onSetupOrEditTap,
            ),
          ),
        ),
      ],
    );
  }
}

/// Area pilih produk bergaya unggah berkas (dashed dropzone) + item produk terpilih di bawahnya.
class _ProductUploadSection extends StatelessWidget {
  final EvaluationProduct? product;
  final bool isLoading;
  final bool hasError;
  final VoidCallback onPickTap;
  final VoidCallback onRemoveTap;
  final VoidCallback onRetry;

  const _ProductUploadSection({
    required this.product,
    required this.isLoading,
    required this.hasError,
    required this.onPickTap,
    required this.onRemoveTap,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final evalStrings = context.l10n.evaluation;
    final selected = product;

    return AppContainer.bordered(
      borderRadius: AppRadius.br24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            evalStrings.sectionProductTitle,
            style: context.text.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: context.colors.onSurface,
            ),
          ),
          AppSpacing.v16,

          // ── Dropzone bergaya unggah file ──
          CustomPaint(
            painter: _DashedBorderPainter(
              color: selected != null
                  ? context.colors.primary.withValues(alpha: 0.45)
                  : context.colors.outline.withValues(alpha: 0.35),
              radius: 20,
              strokeWidth: 1.4,
            ),
            child: Material(
              color: context.colors.onSurfaceVariant.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: isLoading ? null : onPickTap,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 22,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.colors.primary.withValues(alpha: 0.1),
                        ),
                        alignment: Alignment.center,
                        child: isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Icon(
                                selected == null
                                    ? Icons.file_upload_outlined
                                    : Icons.swap_horiz_rounded,
                                color: context.colors.primary,
                                size: 22,
                              ),
                      ),
                      AppSpacing.v12,
                      Text(
                        selected == null
                            ? evalStrings.uploadBoxTitle
                            : evalStrings.uploadBoxReplaceTitle,
                        textAlign: TextAlign.center,
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.colors.onSurface,
                        ),
                      ),
                      AppSpacing.v4,
                      Text(
                        hasError
                            ? evalStrings.pickerLoadError
                            : evalStrings.uploadBoxSubtitle,
                        textAlign: TextAlign.center,
                        style: context.text.bodySmall?.copyWith(
                          color: hasError
                              ? context.colors.error
                              : context.colors.outline,
                          height: 1.35,
                        ),
                      ),
                      if (hasError) ...[
                        AppSpacing.v8,
                        TextButton(
                          onPressed: onRetry,
                          child: Text(context.l10n.common.retry),
                        ),
                      ] else ...[
                        AppSpacing.v8,
                        Text(
                          evalStrings.uploadBoxHint,
                          textAlign: TextAlign.center,
                          style: context.text.labelSmall?.copyWith(
                            color:
                                context.colors.outline.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Item produk terpilih muncul di bawah dropzone ──
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: selected == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _SelectedUploadedProductTile(
                      product: selected,
                      statusLabel: evalStrings.selectedStatusLabel,
                      removeTooltip: evalStrings.removeProductTooltip,
                      onTap: isLoading ? null : onPickTap,
                      onRemove: onRemoveTap,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SelectedUploadedProductTile extends StatelessWidget {
  final EvaluationProduct product;
  final String statusLabel;
  final String removeTooltip;
  final VoidCallback? onTap;
  final VoidCallback onRemove;

  const _SelectedUploadedProductTile({
    required this.product,
    required this.statusLabel,
    required this.removeTooltip,
    this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final tileColor = context.colors.primaryContainer;
    final accentBorderColor = context.colors.primary.withValues(alpha: 0.15);

    return AppContainer.bordered(
      borderRadius: AppRadius.br20,
      color: tileColor,
      borderColor: accentBorderColor,
      borderWidth: 1.2,
      padding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 58,
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerLowest,
                    borderRadius: AppRadius.br12,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ProductAssetHelper.buildImage(
                    productCode: product.productCode,
                    productName: product.productName,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedSecurityCheck,
                        color: context.colors.primary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                AppSpacing.h12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.brandName.toUpperCase(),
                        style: context.text.labelSmall?.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.7,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        product.cleanName,
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.colors.onPrimaryContainer,
                          height: 1.25,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 13,
                            color: context.colors.primary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${product.spfLabel} · ${product.paGrade} · $statusLabel',
                              style: context.text.labelSmall?.copyWith(
                                color: context.colors.onPrimaryContainer
                                    .withValues(alpha: 0.8),
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: removeTooltip,
                  onPressed: onRemove,
                  style: IconButton.styleFrom(
                    backgroundColor:
                        context.colors.primary.withValues(alpha: 0.14),
                    minimumSize: const Size(34, 34),
                    padding: EdgeInsets.zero,
                  ),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: context.colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;

  const _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dashWidth = 6.0;
    const dashSpace = 4.0;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class _EvaluationLocationCard extends StatelessWidget {
  final EvaluationProvider evalProvider;
  final HomeLocationProvider locationProvider;

  const _EvaluationLocationCard({
    required this.evalProvider,
    required this.locationProvider,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final recStrings = l10n.recommendation;
    final homeStrings = l10n.home;
    final evalStrings = l10n.evaluation;

    final isCustom = evalProvider.isCustomLocation;
    final hasNoGps = !isCustom &&
        (!locationProvider.hasPermissions ||
            locationProvider.currentPosition == null);

    final readableAddress =
        homeStrings.localizeLocation(locationProvider.readableAddress);
    final locationName = isCustom
        ? (evalProvider.customLocationName ?? recStrings.selectedLocationLabel)
        : (hasNoGps
            ? '$readableAddress • ${recStrings.tapToSelectCity}'
            : readableAddress);

    final resolved = evalProvider.resolveDisplayUv(locationProvider);
    final isUvFailed = resolved.isError;
    final isUvLoading = resolved.isLoading;
    final uvVal = resolved.uvIndex;
    final riskLevel = resolved.riskLevel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Lokasi
        AppContainer.bordered(
          borderRadius: AppRadius.br24,
          padding: EdgeInsets.zero,
          child: AppTile.modern(
            icon: isCustom
                ? HugeIcons.strokeRoundedLocation01
                : (hasNoGps
                    ? HugeIcons.strokeRoundedAlertCircle
                    : HugeIcons.strokeRoundedGps01),
            iconColor:
                hasNoGps ? AppColors.accentOrange : context.colors.primary,
            title: isCustom
                ? recStrings.selectedLocationLabel
                : recStrings.currentLocationLabel,
            subtitle: locationName,
            onTap: () => EvaluationLocationSelectorSheet.show(context),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          ),
        ),
        AppSpacing.v12,

        // 2. Kategori Risiko & Nilai Indeks UV
        AppContainer.bordered(
          borderRadius: AppRadius.br24,
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTile.modern(
                icon: HugeIcons.strokeRoundedAlertCircle,
                iconColor: isUvFailed
                    ? context.colors.error
                    : (riskLevel?.color ?? AppColors.accentOrange),
                title: recStrings.riskCategoryLabel,
                value: isUvLoading && uvVal == null
                    ? recStrings.loadingText
                    : (isUvFailed
                        ? recStrings.serviceFailedText
                        : (riskLevel != null
                            ? homeStrings.uvRiskName(riskLevel)
                            : '-')),
                valueColor:
                    isUvFailed ? context.colors.error : riskLevel?.color,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                showDivider: true,
              ),
              AppTile.modern(
                icon: HugeIcons.strokeRoundedSun02,
                iconColor:
                    isUvFailed ? context.colors.error : AppColors.accentAmber,
                title: recStrings.uvIndexValueLabel,
                subtitle: resolved.isForecast && !isUvFailed
                    ? evalStrings.daytimeForecastTag
                    : null,
                trailing: isUvLoading
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        isUvFailed
                            ? recStrings.unavailableText
                            : (uvVal != null ? uvVal.toStringAsFixed(1) : '-'),
                        style: context.text.bodyMedium?.copyWith(
                          color: isUvFailed
                              ? context.colors.error
                              : context.colors.onSurface,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                showDivider: false,
              ),
            ],
          ),
        ),
        if (isUvFailed) ...[
          AppSpacing.v12,
          _FormInfoNote(
            title: recStrings.uvErrorBannerTitle,
            description: recStrings.uvErrorBannerDesc,
          ),
        ],
      ],
    );
  }
}

class _FormInfoNote extends StatelessWidget {
  final String title;
  final String description;

  const _FormInfoNote({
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
