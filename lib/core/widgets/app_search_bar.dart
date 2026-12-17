import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';

class AppSearchBar extends StatelessWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final VoidCallback? onFilterTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool showClearButton;
  final VoidCallback? onClear;
  final int activeFilterCount;
  final bool compact;

  const AppSearchBar({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.onFilterTap,
    this.onChanged,
    this.onSubmitted,
    this.showClearButton = false,
    this.onClear,
    this.activeFilterCount = 0,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasActiveFilter = activeFilterCount > 0;
    final filterBg = hasActiveFilter
        ? context.colors.onSurface
        : context.colors.primaryContainer;
    final filterFg = hasActiveFilter
        ? context.colors.surface
        : context.colors.onPrimaryContainer;

    final double filterSize = compact ? 40 : 42;
    final double searchIconSize = compact ? 18 : 20;
    final TextStyle? inputStyle = (compact
            ? context.text.bodyMedium
            : context.text.bodyLarge)
        ?.copyWith(color: context.colors.onSurface);
    final TextStyle? hintStyle = (compact
            ? context.text.bodyMedium
            : context.text.bodyLarge)
        ?.copyWith(color: context.colors.outline.withValues(alpha: 0.6));

    return AppContainer(
      opacity: compact ? 1.0 : 0.85,
      showBorder: compact,
      borderColor: compact
          ? context.colors.outline.withValues(alpha: 0.12)
          : null,
      borderWidth: 1.0,
      showShadow: false,
      width: double.infinity,
      height: compact ? 48 : null,
      borderRadius: AppRadius.br32,
      padding: compact
          ? const EdgeInsets.fromLTRB(14, 4, 4, 4)
          : const EdgeInsets.fromLTRB(16, 6, 6, 6),
      alignment: Alignment.center,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          HugeIcon(
            icon: HugeIcons.strokeRoundedSearch01,
            size: searchIconSize,
            color: context.colors.outline,
          ),
          SizedBox(width: compact ? 8 : 12),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              cursorColor: context.colors.primary,
              style: inputStyle,
              decoration: InputDecoration(
                hintText: hintText ?? context.l10n.common.searchHistoryHint,
                hintStyle: hintStyle,
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
          if (showClearButton) ...[
            SizedBox(width: compact ? 4 : 8),
            InkWell(
              onTap: onClear,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: EdgeInsets.all(compact ? 4 : 6),
                child: Icon(
                  Icons.close_rounded,
                  size: compact ? 16 : 18,
                  color: context.colors.outline,
                ),
              ),
            ),
          ],
          SizedBox(width: compact ? 4 : 8),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Material(
                color: filterBg,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onFilterTap,
                  child: SizedBox(
                    width: filterSize,
                    height: filterSize,
                    child: Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedSlidersHorizontal,
                        size: compact ? 17 : 18,
                        color: filterFg,
                      ),
                    ),
                  ),
                ),
              ),
              if (hasActiveFilter)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: context.colors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.colors.surfaceContainerLowest,
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      activeFilterCount.toString(),
                      style: context.text.labelSmall?.copyWith(
                        color: context.colors.onPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
