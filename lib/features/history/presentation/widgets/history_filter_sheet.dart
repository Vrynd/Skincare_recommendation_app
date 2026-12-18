import 'package:flutter/material.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_bottom_sheet.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/features/history/models/history_filter.dart';
import 'package:recommendation_app/features/history/models/history_item.dart';

/// Bottom sheet filter opsional untuk menyaring dan mengurutkan daftar riwayat.
class HistoryFilterSheet extends StatefulWidget {
  final HistoryFilter initialFilter;
  final List<HistoryItem> allHistory;
  final String searchQuery;
  final ValueChanged<HistoryFilter> onApply;

  const HistoryFilterSheet({
    super.key,
    required this.initialFilter,
    required this.allHistory,
    required this.searchQuery,
    required this.onApply,
  });

  static Future<void> show({
    required BuildContext context,
    required HistoryFilter initialFilter,
    required List<HistoryItem> allHistory,
    required String searchQuery,
    required ValueChanged<HistoryFilter> onApply,
  }) {
    final screenHeight = MediaQuery.of(context).size.height;
    return AppBottomSheet.show(
      context: context,
      showHandle: true,
      wrapInScrollView: false,
      height: screenHeight * 0.72,
      padding: EdgeInsets.zero,
      child: HistoryFilterSheet(
        initialFilter: initialFilter,
        allHistory: allHistory,
        searchQuery: searchQuery,
        onApply: onApply,
      ),
    );
  }

  @override
  State<HistoryFilterSheet> createState() => _HistoryFilterSheetState();
}

class _HistoryFilterSheetState extends State<HistoryFilterSheet> {
  late HistoryFilter _draft;
  late final List<String> _availableTypes;

  static const _scoreOptions = <({int? value, String label})>[
    (value: null, label: ''),
    (value: 70, label: '≥ 70%'),
    (value: 80, label: '≥ 80%'),
    (value: 90, label: '≥ 90%'),
  ];

  @override
  void initState() {
    super.initState();
    _draft = widget.initialFilter;
    _availableTypes = _extractSunscreenTypes();
  }

  List<String> _extractSunscreenTypes() {
    final types = <String>{};
    for (final item in widget.allHistory) {
      final t = item.sunscreenType.trim().toLowerCase();
      if (t.isNotEmpty) {
        types.add(t);
      }
    }
    final list = types.toList()..sort();
    return list;
  }

  String _formatTypeLabel(String raw) {
    if (raw.isEmpty) return raw;
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final historyStrings = l10n.history;
    final commonStrings = l10n.common;

    final matchingCount = _draft
        .apply(widget.allHistory, searchQuery: widget.searchQuery)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                historyStrings.filterSheetTitle,
                style: context.text.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.colors.onSurface,
                ),
              ),
              if (_draft.hasActiveFilters)
                TextButton(
                  onPressed: () {
                    setState(() => _draft = _draft.clear());
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    commonStrings.reset,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Divider(
          height: 1,
          thickness: 1,
          color: context.colors.outline.withValues(alpha: 0.1),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FilterSection(
                  title: historyStrings.filterSortBy,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: HistorySortOption.values.map((option) {
                      return _FilterChipButton(
                        label: historyStrings.sortOptionLabel(option),
                        isSelected: _draft.sortBy == option,
                        onTap: () {
                          setState(() {
                            _draft = _draft.copyWith(sortBy: option);
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                AppSpacing.v20,
                _FilterSection(
                  title: historyStrings.filterPeriod,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: HistoryPeriodFilter.values.map((period) {
                      return _FilterChipButton(
                        label: historyStrings.periodFilterLabel(period),
                        isSelected: _draft.period == period,
                        onTap: () {
                          setState(() {
                            _draft = _draft.copyWith(period: period);
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                AppSpacing.v20,
                _FilterSection(
                  title: historyStrings.filterMinScore,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _scoreOptions.map((option) {
                      return _FilterChipButton(
                        label: option.value == null
                            ? commonStrings.allCategory
                            : option.label,
                        isSelected: _draft.minMatchScore == option.value,
                        onTap: () {
                          setState(() {
                            _draft = option.value == null
                                ? _draft.copyWith(clearMinMatchScore: true)
                                : _draft.copyWith(minMatchScore: option.value);
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                if (_availableTypes.isNotEmpty) ...[
                  AppSpacing.v20,
                  _FilterSection(
                    title: historyStrings.filterSunscreenType,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _FilterChipButton(
                          label: commonStrings.allCategory,
                          isSelected: _draft.sunscreenType == null,
                          onTap: () {
                            setState(() {
                              _draft = _draft.copyWith(clearSunscreenType: true);
                            });
                          },
                        ),
                        ..._availableTypes.map((type) {
                          return _FilterChipButton(
                            label: _formatTypeLabel(type),
                            isSelected: _draft.sunscreenType == type,
                            onTap: () {
                              setState(() {
                                _draft = _draft.copyWith(sunscreenType: type);
                              });
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.of(context).padding.bottom + 20,
          ),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerLowest,
            border: Border(
              top: BorderSide(
                color: context.colors.outline.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
          ),
          child: Material(
            color: context.colors.onSurface,
            borderRadius: AppRadius.br16,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                widget.onApply(_draft);
                Navigator.of(context).pop();
              },
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: Center(
                  child: Text(
                    historyStrings.showMatchingHistory(matchingCount),
                    style: context.text.titleMedium?.copyWith(
                      color: context.colors.surface,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _FilterSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.text.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: context.colors.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected
        ? context.colors.onSurface
        : context.colors.surfaceContainerLow.withValues(alpha: 0.6);
    final textColor =
        isSelected ? context.colors.surface : context.colors.onSurface;
    final borderColor = isSelected
        ? context.colors.onSurface
        : context.colors.outline.withValues(alpha: 0.16);

    return Material(
      color: bgColor,
      borderRadius: AppRadius.br24,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.br24,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: AppRadius.br24,
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Text(
            label,
            style: context.text.bodyMedium?.copyWith(
              color: textColor,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
