import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/routes/app_router.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_bar.dart';
import 'package:recommendation_app/core/widgets/app_radius.dart';
import 'package:recommendation_app/core/widgets/app_search_bar.dart';
import 'package:recommendation_app/core/widgets/app_scaffold.dart';
import 'package:recommendation_app/core/widgets/app_snackbar.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/core/widgets/app_empty_state.dart';
import 'package:recommendation_app/features/auth/provider/auth_provider.dart';
import 'package:recommendation_app/features/history/models/history_item.dart';
import 'package:recommendation_app/features/history/provider/history_provider.dart';
import 'package:recommendation_app/features/history/presentation/widgets/delete_sheet.dart';
import 'package:recommendation_app/features/history/presentation/widgets/history_date_group_card.dart';
import 'package:recommendation_app/features/history/presentation/widgets/history_filter_sheet.dart';
import 'package:recommendation_app/features/rekomendasi/widgets/session_summary_sheet.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  double _scrollOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.currentUser != null) {
        context.read<HistoryProvider>().loadHistory(auth.currentUser!.idUser);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      final offset = _scrollController.offset;
      if (offset <= 40.0) {
        setState(() {
          _scrollOffset = offset;
        });
      } else if (_scrollOffset < 40.0) {
        setState(() {
          _scrollOffset = 40.0;
        });
      }

      // Deteksi lazy loading saat scroll mendekati bagian bawah list
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;
      if (currentScroll >= maxScroll - 200) {
        final provider = context.read<HistoryProvider>();
        if (provider.hasMore && !provider.isLoadingMore) {
          provider.loadMoreHistory();
        }
      }
    }
  }

  String _formatSessionSubtitle(HistoryItem item) {
    final months = context.l10nRead.history.shortMonths;
    final dt = item.createdAt;
    final month = months[dt.month - 1];
    return '${dt.day} $month ${dt.year} · ${item.formattedTime}';
  }

  void _openSessionSummary(HistoryItem item) {
    SessionSummarySheet.show(
      context: context,
      sessionId: item.sessionId,
      subtitle: _formatSessionSubtitle(item),
      onViewFullResults: () {
        if (!mounted) return;
        context.push('${AppRouter.recommendationResultPath}/${item.sessionId}');
      },
      onDeleteTap: () => _tapToDelete(item),
    );
  }

  Future<bool> _confirmSwipeDelete(HistoryItem item) async {
    final historyStrings = context.l10nRead.history;
    bool confirmed = false;
    await DeleteSheet.show(
      context: context,
      title: historyStrings.deleteSheetTitle,
      description:
          historyStrings.deleteNamedConfirmDesc(item.cleanProductName),
      confirmText: historyStrings.deleteConfirm,
      isDanger: true,
      icon: HugeIcons.strokeRoundedDelete02,
      onConfirm: () {
        confirmed = true;
      },
    );
    return confirmed;
  }

  Future<void> _executeSwipeDelete(HistoryItem item) async {
    final historyStrings = context.l10nRead.history;
    final provider = context.read<HistoryProvider>();
    final success = await provider.deleteSession(item.sessionId);
    if (!mounted) return;
    if (success) {
      AppSnackBar.showInfo(context, historyStrings.deleteSuccess);
    } else {
      AppSnackBar.showError(context, historyStrings.deleteError);
      final userId = context.read<AuthProvider>().currentUser?.idUser;
      if (userId != null) {
        provider.loadHistory(userId);
      }
    }
  }

  void _tapToDelete(HistoryItem item) {
    final historyStrings = context.l10nRead.history;
    DeleteSheet.show(
      context: context,
      title: historyStrings.deleteSheetTitle,
      description:
          historyStrings.deleteNamedConfirmDesc(item.cleanProductName),
      confirmText: historyStrings.deleteConfirm,
      isDanger: true,
      icon: HugeIcons.strokeRoundedDelete02,
      onConfirm: () async {
        final success = await context.read<HistoryProvider>().deleteSession(
          item.sessionId,
        );
        if (mounted && success) {
          AppSnackBar.showInfo(context, historyStrings.deleteSuccess);
        } else if (mounted) {
          AppSnackBar.showError(context, historyStrings.deleteError);
        }
      },
    );
  }

  void _openFilterSheet(HistoryProvider provider) {
    HistoryFilterSheet.show(
      context: context,
      initialFilter: provider.filter,
      allHistory: provider.rawHistoryItems,
      searchQuery: provider.searchQuery,
      onApply: (nextFilter) {
        provider.setFilter(nextFilter);
        if (_scrollController.hasClients && _scrollController.offset > 0) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
          );
        }
      },
    );
  }

  void _resetAllFilters(HistoryProvider provider) {
    _searchController.clear();
    provider.resetFilters();
  }

  List<Widget> _buildHistoryList(
    BuildContext context,
    HistoryProvider provider,
  ) {
    final l10n = context.l10n;
    final historyStrings = l10n.history;
    final children = <Widget>[];

    if (provider.isLoading && provider.rawHistoryItems.isEmpty) {
      children.add(
        const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    } else if (provider.rawHistoryItems.isEmpty) {
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: AppEmptyState(
            icon: HugeIcons.strokeRoundedClock01,
            title: historyStrings.emptyTitle,
            description: historyStrings.emptyDescription,
          ),
        ),
      );
    } else if (provider.historyItems.isEmpty) {
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppEmptyState(
                icon: HugeIcons.strokeRoundedSearch01,
                title: historyStrings.notFoundTitle,
                description: historyStrings.searchEmptyDescription,
                height: 200,
              ),
              AppSpacing.v16,
              Material(
                color: context.colors.onSurface,
                borderRadius: AppRadius.br24,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _resetAllFilters(provider),
                  borderRadius: AppRadius.br24,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Text(
                      historyStrings.resetAllFilters,
                      style: context.text.labelLarge?.copyWith(
                        color: context.colors.surface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      if (provider.hasAnyFilter) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  historyStrings.showingHistoryCount(
                    provider.historyItems.length,
                  ),
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.outline,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                GestureDetector(
                  onTap: () => _resetAllFilters(provider),
                  child: Text(
                    historyStrings.resetFilter,
                    style: context.text.labelMedium?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      final groups = provider.getGroupedHistorySections(isEn: l10n.isEnglish);
      for (final group in groups) {
        children.add(
          HistoryDateGroupCard(
            group: group,
            onItemTap: _openSessionSummary,
            onConfirmDelete: _confirmSwipeDelete,
            onDismissedDelete: _executeSwipeDelete,
          ),
        );
        children.add(AppSpacing.v16);
      }

      // Indikator loading saat memuat batch lazy loading berikutnya
      if (provider.isLoadingMore) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: context.colors.primary,
                ),
              ),
            ),
          ),
        );
      }
    }
    return children;
  }

  @override
  Widget build(BuildContext context) {
    final historyProvider = context.watch<HistoryProvider>();

    return AppScaffold(
      backgroundColor: context.colors.lightBackground,
      appBar: AppAppBar(
        title: context.l10n.history.screenTitle,
        scrollOffset: _scrollOffset,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final auth = context.read<AuthProvider>();
          if (auth.currentUser != null) {
            await context.read<HistoryProvider>().loadHistory(
              auth.currentUser!.idUser,
            );
          }
        },
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            AppSearchBar(
              controller: _searchController,
              showClearButton: historyProvider.searchQuery.isNotEmpty,
              activeFilterCount: historyProvider.filter.activeFilterCount,
              onClear: () {
                _searchController.clear();
                historyProvider.setSearchQuery('');
              },
              onChanged: (val) {
                historyProvider.setSearchQuery(val);
              },
              onFilterTap: () => _openFilterSheet(historyProvider),
            ),
            AppSpacing.v16,
            ..._buildHistoryList(context, historyProvider),
          ],
        ),
      ),
    );
  }
}
