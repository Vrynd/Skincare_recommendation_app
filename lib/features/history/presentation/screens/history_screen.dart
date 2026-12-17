import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/app_strings.dart';
import 'package:recommendation_app/core/routes/app_router.dart';
import 'package:recommendation_app/core/themes/app_theme.dart';
import 'package:recommendation_app/core/widgets/app_bar.dart';
import 'package:recommendation_app/core/widgets/app_search_bar.dart';
import 'package:recommendation_app/core/widgets/app_scaffold.dart';
import 'package:recommendation_app/core/widgets/app_spacing.dart';
import 'package:recommendation_app/core/widgets/app_empty_state.dart';
import 'package:recommendation_app/features/auth/provider/auth_provider.dart';
import 'package:recommendation_app/features/history/models/history_item.dart';
import 'package:recommendation_app/features/history/provider/history_provider.dart';
import 'package:recommendation_app/features/history/presentation/widgets/delete_sheet.dart';
import 'package:recommendation_app/features/history/presentation/widgets/history_stats.dart';
import 'package:recommendation_app/features/history/presentation/widgets/history_tile.dart';
import 'package:recommendation_app/features/history/presentation/widgets/title_date.dart';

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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(historyStrings.deleteSuccess)),
          );
        }
      },
    );
  }

  List<Widget> _buildHistoryList(
    BuildContext context,
    HistoryProvider provider,
  ) {
    final l10n = context.l10n;
    final historyStrings = l10n.history;
    final children = <Widget>[];
    // Stats
    children.add(
      HistoryStats(
        totalHistory: provider.totalHistory,
        averageMatch: provider.averageMatch,
      ),
    );
    children.add(AppSpacing.v24);

    if (provider.isLoading && provider.historyItems.isEmpty) {
      children.add(
        const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    } else if (provider.historyItems.isEmpty) {
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: AppEmptyState(
            icon: HugeIcons.strokeRoundedClock01,
            title: historyStrings.emptyTitle,
            description: provider.searchQuery.isNotEmpty
                ? historyStrings.searchEmptyDescription
                : historyStrings.emptyDescription,
          ),
        ),
      );
    } else {
      provider.getGroupedHistory(isEn: l10n.isEnglish).forEach((
        monthYear,
        items,
      ) {
        // Month group header
        children.add(
          TitleDate(
            title: monthYear,
            padding: const EdgeInsets.only(top: 12, bottom: 12),
          ),
        );

        // Group items
        for (final item in items) {
          children.add(
            HistoryTile(
              time: item.formattedTime,
              label: item.brandName,
              title: item.cleanProductName,
              productCode: item.productCode,
              onTap: () {
                context.push(
                  '${AppRouter.recommendationResultPath}/${item.sessionId}',
                );
              },
              onTapMore: () => _tapToDelete(item),
            ),
          );
          children.add(AppSpacing.v8);
        }
        children.add(AppSpacing.v8);
      });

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
              onChanged: (val) {
                historyProvider.setSearchQuery(val);
              },
              onFilterTap: () {
                debugPrint('Filter diketuk: ${_searchController.text}');
              },
            ),
            AppSpacing.v12,
            ..._buildHistoryList(context, historyProvider),
          ],
        ),
      ),
    );
  }
}
