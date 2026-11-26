import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:transformer_guard/main.dart';
import 'package:transformer_guard/providers/transformer_provider.dart';
import 'package:transformer_guard/services/fault_detection_service.dart';
import 'package:transformer_guard/services/mock_transformer_data_source.dart';
import 'package:transformer_guard/services/persistence_service.dart';
import 'package:transformer_guard/widgets/radial_gauge_dial.dart';

void main() {
  testWidgets('TransformerGuard minimalist UI renders and navigates cleanly',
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

    // Dismiss automatic Low Oil popup via Acknowledge Alert
    if (find.text('Acknowledge Alert').evaluate().isNotEmpty) {
      await tester.tap(find.text('Acknowledge Alert'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('System Health Overview'), findsOneWidget);

    final verticalScrollable = find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first;

    for (final name in [
      'Main Block Transformer',
      'Laboratory Transformer',
      'Workshop Transformer',
      'Administrative Block Transformer',
    ]) {
      await tester.scrollUntilVisible(
        find.text(name),
        200,
        scrollable: verticalScrollable,
      );
      expect(find.text(name), findsWidgets);
    }

    // Open TR-003 detail screen and verify radial gauge dial + Statistics tab
    await tester.scrollUntilVisible(
      find.text('Workshop Transformer'),
      -200,
      scrollable: verticalScrollable,
    );
    await tester.tap(find.text('Workshop Transformer'));
    await tester.pumpAndSettle();
    expect(find.byType(RadialGaugeDial), findsOneWidget);
    await tester.tap(find.text('Statistics'));
    await tester.pumpAndSettle();
    expect(find.text('Winding / Oil Temperature'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.chevronLeft));
    await tester.pumpAndSettle();

    // Navigate across bottom tabs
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

    // Pause simulation -> LoRA/Network connection error + zeroed state, then Resume
    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();
    expect(find.text('Connection Error'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('LORA OFFLINE'), findsOneWidget);

    await tester.tap(find.text('Resume'));
    await tester.pumpAndSettle();
    expect(find.text('DEMO MODE'), findsOneWidget);

    provider.dispose();
  });
}
