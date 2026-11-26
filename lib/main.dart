import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'constants/app_constants.dart';
import 'providers/transformer_provider.dart';
import 'screens/main_shell.dart';
import 'services/fault_detection_service.dart';
import 'services/mock_transformer_data_source.dart';
import 'services/persistence_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final faultService = FaultDetectionService();
  final dataSource = MockTransformerDataSource(faultService);
  final persistence = PersistenceService();

  runApp(
    ChangeNotifierProvider(
      create: (_) => TransformerProvider(
        dataSource: dataSource,
        faultService: faultService,
        persistence: persistence,
      ),
      child: const TransformerGuardApp(),
    ),
  );
}

class TransformerGuardApp extends StatelessWidget {
  const TransformerGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode =
        context.select<TransformerProvider, bool>((p) => p.isDarkMode);

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const MainShell(),
    );
  }
}
