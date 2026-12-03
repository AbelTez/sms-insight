import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/state/app_providers.dart';
import 'features/ingestion/presentation/ingestion_drainer.dart';
import 'features/security/presentation/lock_gate.dart';
import 'routing/app_router.dart';
import 'shared/theme/app_theme.dart';

class SmsInsightApp extends ConsumerStatefulWidget {
  const SmsInsightApp({super.key});

  @override
  ConsumerState<SmsInsightApp> createState() => _SmsInsightAppState();
}

class _SmsInsightAppState extends ConsumerState<SmsInsightApp> {
  late final GoRouter _router = createRouter(ref);

  @override
  Widget build(BuildContext context) {
    // The profile decides whether onboarding is shown, so the router has to
    // reconsider when it arrives, and again if the user clears their data.
    ref.listen(userProfileProvider, (_, _) => _router.refresh());

    return MaterialApp.router(
      title: 'SMS Insight',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      // Follows the phone unless the user has chosen otherwise.
      themeMode: ref.watch(themeModeProvider).value ?? ThemeMode.system,
      routerConfig: _router,
      // Above every route, so staged messages are imported regardless of
      // which screen the app happens to open on.
      // The importer sits outside the lock: messages keep arriving and
      // being recorded while the screen is covered.
      builder: (context, child) => IngestionDrainer(
        child: LockGate(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
