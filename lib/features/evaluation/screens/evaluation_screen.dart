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
import 'package:recommendation_app/core/widgets/app_button.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_scaffold.dart';
import 'package:recommendation_app/core/widgets/app_snackbar.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/core/widgets/app_tile.dart';
import 'package:recommendation_app/features/evaluation/models/evaluation_models.dart';
import 'package:recommendation_app/features/evaluation/provider/evaluation_provider.dart';
import 'package:recommendation_app/features/evaluation/services/evaluation_scoring_engine.dart';
import 'package:recommendation_app/features/evaluation/widgets/evaluation_location_selector_sheet.dart';
import 'package:recommendation_app/features/evaluation/widgets/evaluation_product_picker_sheet.dart';
import 'package:recommendation_app/features/home/models/uv_risk_level.dart';
import 'package:recommendation_app/features/home/provider/home_location_provider.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_concern_model.dart';
import 'package:recommendation_app/features/rekomendasi/models/skin_type_model.dart';
import 'package:recommendation_app/features/rekomendasi/provider/recommendation_provider.dart';
import 'package:recommendation_app/features/rekomendasi/widgets/multiple_choice.dart';
import 'package:recommendation_app/features/rekomendasi/widgets/single_choice.dart';

const _evalNoneConcern = SkinConcernModel(
  skinConcernId: 'none',
  skinConcernCode: 'none',
  skinConcernName: 'Tidak Ada',
  description: 'Tidak memiliki masalah kulit tertentu',
);

/// Halaman utama untuk mengevaluasi kecocokan produk sunscreen yang dimiliki pengguna.
/// Urutan struktur: Lokasi -> Kategori Risiko -> Pilih Produk -> Formulir -> Tombol Evaluasi.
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

  static const List<String> _usageTimes = [
    'Pagi Hari',
    'Siang Hari',
    'Malam Hari',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RecommendationProvider>().loadFormOptions();
      context.read<EvaluationProvider>().loadProducts();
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

  Future<void> _submitEvaluation() async {
    final l10n = context.l10nRead;
    final evalStrings = l10n.evaluation;
    final recStrings = l10n.recommendation;
    final evalProvider = context.read<EvaluationProvider>();
    final locationProvider = context.read<HomeLocationProvider>();

    if (evalProvider.selectedProduct == null) {
      AppSnackBar.showError(context, evalStrings.missingProduct);
      return;
    }

    if (!evalProvider.isProfileValid) {
      AppSnackBar.showError(
        context,
        evalProvider.isNight && evalProvider.selectedUsageTime == null
            ? evalStrings.selectUsageTimeFirst
            : evalStrings.incompleteForm,
      );
      return;
    }

    if (evalProvider.isCustomLocation && evalProvider.isLoadingCustomLocation) {
      AppSnackBar.showError(context, recStrings.loadingCustomWeather);
      return;
    }

    if (!evalProvider.isCustomLocation && locationProvider.isLoading) {
      AppSnackBar.showError(context, recStrings.waitingGps);
      return;
    }

    if (!evalProvider.isCustomLocation &&
        (locationProvider.currentPosition == null ||
            !locationProvider.hasPermissions)) {
      AppSnackBar.showError(context, recStrings.locationPermissionBlocked);
      EvaluationLocationSelectorSheet.show(context);
      return;
    }

    final isUvFailed = evalProvider.isCustomLocation
        ? evalProvider.isCustomUvError
        : locationProvider.isUvError;

    if (isUvFailed) {
      AppSnackBar.showError(context, recStrings.uvServiceUnavailable);
      return;
    }

    final result = await evalProvider.runEvaluation(locationProvider);
    if (!mounted) return;

    if (result != null) {
      context.push(AppRouter.evaluationResultPath);
    } else {
      AppSnackBar.showError(context, evalStrings.evaluationFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final evalStrings = l10n.evaluation;
    final recStrings = l10n.recommendation;
    final evalProvider = context.watch<EvaluationProvider>();
    final recProvider = context.watch<RecommendationProvider>();
    final locationProvider = context.watch<HomeLocationProvider>();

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

            // ── 3. Pilih Produk (Gaya Upload File + Kartu Terpilih di Bawah) ──
            _ProductUploadSection(
              product: evalProvider.selectedProduct,
              isLoading: evalProvider.isLoadingProducts,
              hasError: evalProvider.productsError != null,
              onPickTap: () => _openProductPicker(evalProvider),
              onRemoveTap: () => evalProvider.setSelectedProduct(null),
              onRetry: () => evalProvider.loadProducts(force: true),
            ),
            AppSpacing.v16,

            // ── 4. Formulir Profil, Aktivitas & Preferensi ──
            SingleChoice<SkinTypeModel>(
              indexNumber: '01',
              question: recStrings.qSkinType,
              options: recProvider.skinTypes,
              selectedOption: evalProvider.selectedSkinType,
              optionLabelBuilder: (type) =>
                  type.localizedName(isEn: l10n.isEnglish),
              isLoading:
                  recProvider.isLoading && recProvider.skinTypes.isEmpty,
              onOptionSelected: evalProvider.setSelectedSkinType,
            ),
            AppSpacing.v16,

            MultipleChoice<SkinConcernModel>(
              indexNumber: '02',
              question: recStrings.qSkinConcern,
              options: [
                _evalNoneConcern,
                ...recProvider.skinConcerns,
              ],
              selectedOptions: evalProvider.selectedSkinConcerns,
              onOptionsChanged: (concerns) {
                final noneAdded = concerns.contains(_evalNoneConcern) &&
                    !evalProvider.selectedSkinConcerns
                        .contains(_evalNoneConcern);
                if (noneAdded) {
                  evalProvider.setSelectedSkinConcerns([_evalNoneConcern]);
                } else {
                  final real = concerns
                      .where((c) => c != _evalNoneConcern)
                      .toList();
                  evalProvider.setSelectedSkinConcerns(real);
                }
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
              question: evalStrings.qActivity,
              options: _activities,
              selectedOption: evalProvider.selectedActivity,
              optionLabelBuilder: recStrings.activityLabel,
              onOptionSelected: evalProvider.setSelectedActivity,
            ),
            AppSpacing.v16,

            SingleChoice<String>(
              indexNumber: '04',
              question: evalStrings.qTexture,
              options: _textures,
              selectedOption: evalProvider.selectedTexture,
              optionLabelBuilder: (t) => t,
              onOptionSelected: evalProvider.setSelectedTexture,
            ),
            if (evalProvider.selectedTexture != null &&
                recStrings
                    .textureDescription(evalProvider.selectedTexture!)
                    .isNotEmpty) ...[
              AppSpacing.v12,
              _FormInfoNote(
                title: recStrings.textureInfoTitle(
                  evalProvider.selectedTexture!,
                ),
                description: recStrings.textureDescription(
                  evalProvider.selectedTexture!,
                ),
              ),
            ],
            AppSpacing.v16,

            SingleChoice<String>(
              indexNumber: '05',
              question: evalStrings.qFinish,
              options: _finishes,
              selectedOption: evalProvider.selectedFinish,
              optionLabelBuilder: (f) => f,
              onOptionSelected: evalProvider.setSelectedFinish,
            ),
            if (evalProvider.selectedFinish != null &&
                recStrings
                    .finishDescription(evalProvider.selectedFinish!)
                    .isNotEmpty) ...[
              AppSpacing.v12,
              _FormInfoNote(
                title: recStrings.finishInfoTitle(
                  evalProvider.selectedFinish!,
                ),
                description: recStrings.finishDescription(
                  evalProvider.selectedFinish!,
                ),
              ),
            ],

            if (evalProvider.isNight) ...[
              AppSpacing.v16,
              SingleChoice<String>(
                indexNumber: '06',
                question: evalStrings.qUsageTime,
                options: _usageTimes,
                selectedOption: evalProvider.selectedUsageTime,
                optionLabelBuilder: recStrings.usageTimeLabel,
                onOptionSelected: evalProvider.setSelectedUsageTime,
              ),
            ],

            AppSpacing.v24,

            // ── 5. Tombol Evaluasi ──
            AppButton.primary(
              title: evalStrings.ctaEvaluate,
              icon: HugeIcons.strokeRoundedSecurityCheck,
              height: 54,
              borderRadius: AppRadius.br24,
              isLoading: evalProvider.isEvaluating,
              onTap: _submitEvaluation,
            ),
          ],
        ),
      ),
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
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colors.primary,
                ),
              ),
              AppSpacing.h12,
              Expanded(
                child: Text(
                  evalStrings.sectionProductTitle,
                  style: context.text.titleMedium?.copyWith(
                    color: context.colors.onSurface,
                  ),
                ),
              ),
            ],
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tileColor = isDark
        ? AppColors.seed.withValues(alpha: 0.18)
        : AppColors.seed.withValues(alpha: 0.36);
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
                          color: context.colors.onSurface,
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
                                color: context.colors.onSurface
                                    .withValues(alpha: 0.78),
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

    final isUvFailed = isCustom
        ? evalProvider.isCustomUvError
        : locationProvider.isUvError;

    final uvVal = isCustom
        ? evalProvider.customUvIndex
        : (locationProvider.isUvError ? null : locationProvider.uvIndex);

    final riskLevel =
        (uvVal != null && !isUvFailed) ? UVRiskLevel.fromIndex(uvVal) : null;
    final target =
        uvVal != null ? EvaluationScoringEngine.getUvTarget(uvVal) : null;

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
                value: evalProvider.isLoadingCustomLocation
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
                trailing: evalProvider.isLoadingCustomLocation
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        isUvFailed
                            ? recStrings.unavailableText
                            : (uvVal != null
                                ? '${uvVal.toStringAsFixed(1)} · Min SPF ${target?.spf ?? 30} ${target?.pa ?? 'PA+++'}'
                                : '-'),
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
