import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_providers.dart';

import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';

/// The five top-level destinations, held in an indexed stack so each tab keeps
/// its own scroll position and filter state.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _destinations = <({IconData icon, String label})>[
    (icon: AppIcons.home, label: 'Home'),
    (icon: AppIcons.money, label: 'Money'),
    (icon: AppIcons.packages, label: 'Packages'),
    (icon: AppIcons.alerts, label: 'Alerts'),
    (icon: AppIcons.settings, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // Counted from stored alerts, so the badge cannot disagree with the list.
    final unreadAlerts = ref.watch(unreadAlertCountProvider).value ?? 0;

    return Scaffold(
      body: SafeArea(bottom: false, child: navigationShell),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(top: BorderSide(color: theme.tokens.border)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            indicatorColor: theme.colorScheme.secondary,
            indicatorShape: const StadiumBorder(),
            height: 68,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final isSelected = states.contains(WidgetState.selected);
              return AppText.xxs.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              );
            }),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              final isSelected = states.contains(WidgetState.selected);
              return IconThemeData(
                size: 20,
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            // goBranch keeps each tab's navigation state; tapping the current
            // tab again returns it to its root.
            onDestinationSelected: (index) => navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            ),
            destinations: [
              for (final (index, destination) in _destinations.indexed)
                NavigationDestination(
                  icon: index == 3 && unreadAlerts > 0
                      ? Badge(
                          label: Text('$unreadAlerts'),
                          backgroundColor: theme.tokens.danger,
                          child: Icon(destination.icon),
                        )
                      : Icon(destination.icon),
                  label: destination.label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
