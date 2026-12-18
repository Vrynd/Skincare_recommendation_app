import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:recommendation_app/core/localization/locale_provider.dart';
import 'package:recommendation_app/features/history/models/history_item.dart';
import 'package:recommendation_app/features/history/presentation/widgets/history_date_group_card.dart';
import 'package:recommendation_app/features/history/provider/history_provider.dart';

void main() {
  HistoryItem makeItem({
    required String sessionId,
    required String productName,
    required String brandName,
    double matchScore = 92,
    int spf = 50,
    String paGrade = 'PA++++',
  }) {
    return HistoryItem(
      resultId: 'res-$sessionId',
      sessionId: sessionId,
      recommendationCode: 'REC-$sessionId',
      matchScore: matchScore,
      recommendationCategory: 'highly_recommended',
      rankPosition: 1,
      createdAt: DateTime(2026, 12, 18, 9, 15),
      productId: 'prod-$sessionId',
      productCode: 'MISSING_ASSET_FOR_TEST',
      brandName: brandName,
      productName: productName,
      spf: spf,
      paGrade: paGrade,
      sunscreenType: 'chemical',
      texture: 'gel',
      finish: 'natural',
    );
  }

  Widget wrapWithApp(Widget child) {
    return ChangeNotifierProvider(
      create: (_) => LocaleProvider(initialLocale: const Locale('id')),
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }

  testWidgets(
    'HistoryDateGroupCard renders date header and two-line product rows',
    (tester) async {
      HistoryItem? tapped;
      final group = HistoryDateGroup(
        title: 'Hari Ini',
        dateLabel: '18 Des 2026',
        items: [
          makeItem(
            sessionId: 's1',
            brandName: 'SOMETHINC',
            productName: 'Holyshield UV Watery Gel SPF50+ PA++++',
            matchScore: 92,
            spf: 50,
            paGrade: 'PA++++',
          ),
          makeItem(
            sessionId: 's2',
            brandName: 'AZARINE',
            productName: 'Hydrasoothe Sunscreen Gel SPF45 PA++++',
            matchScore: 88,
            spf: 45,
            paGrade: 'PA++++',
          ),
        ],
      );

      await tester.pumpWidget(
        wrapWithApp(
          HistoryDateGroupCard(
            group: group,
            onItemTap: (item) => tapped = item,
            onConfirmDelete: (_) async => false,
            onDismissedDelete: (_) {},
          ),
        ),
      );

      expect(find.text('Hari Ini'), findsOneWidget);
      expect(find.text('18 Des 2026'), findsOneWidget);
      expect(find.text('Holyshield UV Watery Gel'), findsOneWidget);
      expect(find.text('SOMETHINC • 09:15'), findsOneWidget);
      expect(find.text('92%'), findsOneWidget);
      expect(find.text('SPF 50 · PA++++'), findsOneWidget);
      expect(find.text('88%'), findsOneWidget);

      await tester.tap(find.text('Holyshield UV Watery Gel'));
      await tester.pump();
      expect(tapped?.sessionId, 's1');
    },
  );

  testWidgets(
    'HistoryDateGroupCard supports swipe-right confirmation before deleting',
    (tester) async {
      final deleted = <String>[];
      var confirmResult = false;
      final group = HistoryDateGroup(
        title: 'Kemarin',
        dateLabel: '17 Des 2026',
        items: [
          makeItem(
            sessionId: 's1',
            brandName: 'SOMETHINC',
            productName: 'Holyshield UV Watery Gel',
          ),
        ],
      );

      await tester.pumpWidget(
        wrapWithApp(
          HistoryDateGroupCard(
            group: group,
            onItemTap: (_) {},
            onConfirmDelete: (_) async => confirmResult,
            onDismissedDelete: (item) => deleted.add(item.sessionId),
          ),
        ),
      );

      // Swipe right while cancelled -> item remains and is not deleted
      await tester.drag(
        find.text('Holyshield UV Watery Gel'),
        const Offset(500, 0),
      );
      await tester.pumpAndSettle();
      expect(deleted, isEmpty);
      expect(find.text('Holyshield UV Watery Gel'), findsOneWidget);

      // Swipe right when confirmed -> item dismisses and callback fires
      confirmResult = true;
      await tester.drag(
        find.text('Holyshield UV Watery Gel'),
        const Offset(500, 0),
      );
      await tester.pumpAndSettle();
      expect(deleted, ['s1']);
    },
  );
}
