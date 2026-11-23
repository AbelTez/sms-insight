import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/alerts/presentation/alerts_screen.dart';
import '../features/dashboard/presentation/home_screen.dart';
import '../features/ingestion/presentation/import_screen.dart';
import '../features/messages/presentation/messages_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/packages/presentation/models/resource_view.dart';
import '../features/packages/presentation/packages_screen.dart';
import '../features/packages/presentation/resource_detail_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/shell/presentation/app_shell.dart';
import '../features/transactions/presentation/models/transaction_view.dart';
import '../features/transactions/presentation/transaction_detail_screen.dart';
import '../features/transactions/presentation/transactions_screen.dart';
import '../sample/sample_data.dart';

abstract final class Routes {
  const Routes._();

  static const onboarding = '/onboarding';
  static const home = '/home';
  static const transactions = '/transactions';
  static const transactionDetail = '/transactions/detail';
  static const packages = '/packages';
  static const resourceDetail = '/packages/detail';
  static const alerts = '/alerts';
  static const settings = '/settings';
  static const messages = '/messages';
  static const import = '/import';
}

/// Builds the app's routes.
///
/// Phase 1 reads from [SampleData]; the lists are created once here so that
/// filtering and read-state changes behave consistently while navigating.
/// From Phase 4 these become Riverpod providers over the database.
GoRouter createRouter() {
  final transactions = SampleData.transactions();
  final resources = SampleData.resources();
  final alerts = SampleData.alerts();
  final messages = SampleData.messages();
  final unreadAlerts = alerts.where((alert) => !alert.isRead).length;

  return GoRouter(
    initialLocation: Routes.onboarding,
    routes: [
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => Scaffold(
          body: SafeArea(
            child: OnboardingScreen(onDone: () => context.go(Routes.home)),
          ),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell, unreadAlerts: unreadAlerts),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => HomeScreen(
                  transactions: transactions,
                  resources: resources,
                  onOpenTransaction: (tx) =>
                      context.push(Routes.transactionDetail, extra: tx),
                  onOpenResource: (resource) =>
                      context.push(Routes.resourceDetail, extra: resource),
                  onSeeAllTransactions: () => context.go(Routes.transactions),
                  onSeeAllPackages: () => context.go(Routes.packages),
                  onSeeAlerts: () => context.go(Routes.alerts),
                  onImport: () => context.push(Routes.import),
                  onOpenMessages: () => context.push(Routes.messages),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.transactions,
                builder: (context, state) => TransactionsScreen(
                  transactions: transactions,
                  onOpen: (tx) => context.push(Routes.transactionDetail, extra: tx),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.packages,
                builder: (context, state) => PackagesScreen(
                  resources: resources,
                  onOpen: (resource) =>
                      context.push(Routes.resourceDetail, extra: resource),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.alerts,
                builder: (context, state) => AlertsScreen(alerts: alerts),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings,
                builder: (context, state) => SettingsScreen(
                  onOpenMessages: () => context.push(Routes.messages),
                  // Mirrors the design's reset: clearing local data leaves
                  // nothing to show, so the app returns to onboarding. The
                  // real deletion lands with the database.
                  onClearData: () => context.go(Routes.onboarding),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.transactionDetail,
        builder: (context, state) => Scaffold(
          body: SafeArea(
            child: TransactionDetailScreen(
              transaction: state.extra! as TransactionView,
              onBack: () => context.pop(),
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.resourceDetail,
        builder: (context, state) => Scaffold(
          body: SafeArea(
            child: ResourceDetailScreen(
              resource: state.extra! as ResourceView,
              onBack: () => context.pop(),
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.messages,
        builder: (context, state) => Scaffold(
          body: SafeArea(
            child: MessagesScreen(messages: messages, onBack: () => context.pop()),
          ),
        ),
      ),
      GoRoute(
        path: Routes.import,
        builder: (context, state) => Scaffold(
          body: SafeArea(child: ImportScreen(onBack: () => context.pop())),
        ),
      ),
    ],
  );
}
