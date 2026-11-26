import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:transformer_guard/main.dart';
import 'package:transformer_guard/providers/transformer_provider.dart';
import 'package:transformer_guard/services/fault_detection_service.dart';
import 'package:transformer_guard/services/mock_transformer_data_source.dart';
import 'package:transformer_guard/services/persistence_service.dart';

void main() {
  testWidgets('TransformerGuard renders Home dashboard and 4 transformers',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final faultService = FaultDetectionService();
    final dataSource = MockTransformerDataSource(faultService);
    final persistence = PersistenceService();
    final provider = TransformerProvider(
      dataSource: dataSource,
      faultService: faultService,
      persistence: persistence,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const TransformerGuardApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Dismiss the automatic Low Oil popup via Acknowledge Alert
    if (find.text('Acknowledge Alert').evaluate().isNotEmpty) {
      await tester.tap(find.text('Acknowledge Alert'));
      await tester.pumpAndSettle();
    }

    expect(find.text('TransformerGuard'), findsOneWidget);
    expect(find.text('System Overview'), findsOneWidget);

    for (final id in ['TR-001', 'TR-002', 'TR-003', 'TR-004']) {
      await tester.scrollUntilVisible(
        find.text(id),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(id), findsWidgets);
    }

    // Navigate to Analytics, Alerts, Maintenance, Profile tabs
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('Fleet Analytics'), findsOneWidget);

    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Alerts & Faults'), findsOneWidget);

    await tester.tap(find.text('Maintenance'));
    await tester.pumpAndSettle();
    expect(find.text('Maintenance'), findsWidgets);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Settings'), findsOneWidget);

    provider.dispose();
  });
}
