import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/themes/app_colors.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/utils/product_asset_util.dart';
import 'package:recommendation_app/core/widgets/app_container.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/features/history/models/history_item.dart';
import 'package:recommendation_app/features/history/provider/history_provider.dart';

/// Kartu terkelompok per tanggal untuk daftar riwayat rekomendasi.
/// Menampilkan header tanggal di bagian atas dan baris item ringkas di dalamnya.
class HistoryDateGroupCard extends StatelessWidget {
  final HistoryDateGroup group;
  final ValueChanged<HistoryItem> onItemTap;
  final Future<bool> Function(HistoryItem item) onConfirmDelete;
  final ValueChanged<HistoryItem> onDismissedDelete;

  const HistoryDateGroupCard({
    super.key,
    required this.group,
    required this.onItemTap,
    required this.onConfirmDelete,
    required this.onDismissedDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dividerColor = context.colors.outline.withValues(alpha: 0.08);

    return AppContainer(
      padding: EdgeInsets.zero,
      color: context.colors.surfaceContainerLowest,
      opacity: 1.0,
      showShadow: false,
      showBorder: false,
      borderRadius: AppRadius.br24,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  group.title,
                  style: context.text.titleSmall?.copyWith(
                    color: context.colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  group.dateLabel,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.outline,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: dividerColor),
          for (int i = 0; i < group.items.length; i++) ...[
            _HistoryGroupRow(
              item: group.items[i],
              onTap: () => onItemTap(group.items[i]),
              onConfirmDelete: () => onConfirmDelete(group.items[i]),
              onDismissed: () => onDismissedDelete(group.items[i]),
            ),
            if (i < group.items.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                indent: 70,
                endIndent: 16,
                color: dividerColor,
              ),
          ],
        ],
      ),
    );
  }
}

class _HistoryGroupRow extends StatelessWidget {
  final HistoryItem item;
  final VoidCallback onTap;
  final Future<bool> Function() onConfirmDelete;
  final VoidCallback onDismissed;

  const _HistoryGroupRow({
    required this.item,
    required this.onTap,
    required this.onConfirmDelete,
    required this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    final commonStrings = context.l10n.common;
    final matchPct = item.matchScore.round();
    final hasSpf = item.spf > 0;
    final specText = hasSpf
        ? (item.paGrade.isNotEmpty
              ? 'SPF ${item.spf} · ${item.paGrade}'
              : 'SPF ${item.spf}')
        : '--';

    return Dismissible(
      key: ValueKey('history-row-${item.sessionId}'),
      direction: DismissDirection.startToEnd,
      confirmDismiss: (_) => onConfirmDelete(),
      onDismissed: (_) => onDismissed(),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        color: context.colors.error.withValues(alpha: 0.12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HugeIcon(
              icon: HugeIcons.strokeRoundedDelete02,
              color: context.colors.error,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              commonStrings.delete,
              style: context.text.labelLarge?.copyWith(
                color: context.colors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: context.colors.outline.withValues(alpha: 0.10),
                      width: 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ProductAssetHelper.buildImage(
                    productCode: item.productCode,
                    productName: item.cleanProductName,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedClock01,
                        size: 18,
                        color: context.colors.outline,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.cleanProductName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall?.copyWith(
                          color: context.colors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${item.brandName} • ${item.formattedTime}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$matchPct%',
                      style: context.text.titleSmall?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      specText,
                      style: context.text.labelSmall?.copyWith(
                        color: context.colors.outline,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
