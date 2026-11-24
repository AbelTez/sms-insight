import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'features/ingestion/presentation/ingestion_drainer.dart';
import 'routing/app_router.dart';
import 'shared/theme/app_theme.dart';

class SmsInsightApp extends StatefulWidget {
  const SmsInsightApp({super.key});

  @override
  State<SmsInsightApp> createState() => _SmsInsightAppState();
}

class _SmsInsightAppState extends State<SmsInsightApp> {
  final GoRouter _router = createRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SMS Insight',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // Pinned to light until the dark palette is designed properly.
      themeMode: ThemeMode.light,
      routerConfig: _router,
      // Above every route, so staged messages are imported regardless of
      // which screen the app happens to open on.
      builder: (context, child) => IngestionDrainer(child: child ?? const SizedBox.shrink()),
    );
  }
}
