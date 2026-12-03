import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/state/app_providers.dart';

import '../features/alerts/presentation/alerts_screen.dart';
import '../features/dashboard/presentation/home_screen.dart';
import '../features/ingestion/presentation/import_screen.dart';
import '../features/insights/presentation/insights_screen.dart';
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

  /// Shown only while the stored profile is being read.
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const transactions = '/transactions';
  static const transactionDetail = '/transactions/detail';
  static const packages = '/packages';
  static const resourceDetail = '/packages/detail';
  static const alerts = '/alerts';
  static const settings = '/settings';
  static const insights = '/insights';
  static const messages = '/messages';
  static const messageSources = '/settings/sources';
  static const import = '/import';
}

/// Builds the app's routes.
///
/// Screens read their own data from providers; the router only wires
/// navigation, so a screen can be tested without a router and the router has
/// no knowledge of the database.
///
/// Onboarding is gated on the stored profile rather than on a flag, so it
/// appears once on a fresh install and never again, and reappears only if the
/// user clears their data.
GoRouter createRouter(WidgetRef ref) {
  return GoRouter(
    initialLocation: Routes.splash,
    redirect: (context, state) {
      final profile = ref.read(userProfileProvider);

      // Still reading: hold on the splash rather than flashing onboarding at
      // someone who completed it long ago.
      if (profile.isLoading) {
        return state.matchedLocation == Routes.splash ? null : Routes.splash;
      }

      final isOnboarded = profile.value != null;
      final atOnboarding = state.matchedLocation == Routes.onboarding;
      final atSplash = state.matchedLocation == Routes.splash;

      if (!isOnboarded) return atOnboarding ? null : Routes.onboarding;
      if (atOnboarding || atSplash) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const Scaffold(
          body: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => const Scaffold(
          body: SafeArea(child: OnboardingScreen()),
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
                  onOpenInsights: () => context.push(Routes.insights),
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
        path: Routes.insights,
        builder: (context, state) => Scaffold(
          body: SafeArea(child: InsightsScreen(onBack: () => context.pop())),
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
