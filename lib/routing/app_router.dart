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
import '../features/settings/presentation/message_sources_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/shell/presentation/app_shell.dart';
import '../features/transactions/presentation/models/transaction_view.dart';
import '../features/transactions/presentation/transaction_detail_screen.dart';
import '../features/transactions/presentation/transactions_screen.dart';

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
  static const messageSources = '/settings/sources';
  static const import = '/import';
}

/// Builds the app's routes.
///
/// Screens read their own data from providers; the router only wires
/// navigation, so a screen can be tested without a router and the router has
/// no knowledge of the database.
GoRouter createRouter() {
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
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => HomeScreen(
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
                builder: (context, state) => const AlertsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings,
                builder: (context, state) => SettingsScreen(
                  onOpenMessages: () => context.push(Routes.messages),
                  onOpenSources: () => context.push(Routes.messageSources),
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
          body: SafeArea(child: MessagesScreen(onBack: () => context.pop())),
        ),
      ),
      GoRoute(
        path: Routes.messageSources,
        builder: (context, state) => Scaffold(
          body: SafeArea(
            child: MessageSourcesScreen(onBack: () => context.pop()),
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
