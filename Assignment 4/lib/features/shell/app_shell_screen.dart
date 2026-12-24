import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/veritas_theme.dart';
import '../../core/widgets/academic_crest.dart';
import '../../providers/registrar_providers.dart';
import '../dashboard/main_dashboard_screen.dart';
import '../search/search_filter_screen.dart';
import '../settings/settings_screen.dart';
import '../students/student_management_screen.dart';
import '../sync/sync_dashboard_screen.dart';

/// Responsive adaptive navigation shell:
/// - NavigationRail on wide/tablet screens (>= 840px)
/// - Forest-Ivory NavigationBar on mobile screens (< 840px)
class AppShellScreen extends ConsumerWidget {
  const AppShellScreen({super.key});

  static const List<Widget> _pages = <Widget>[
    MainDashboardScreen(),
    StudentManagementScreen(),
    SearchFilterScreen(),
    SyncDashboardScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registrarControllerProvider);
    final controller = ref.read(registrarControllerProvider.notifier);
    final selectedIndex = state.selectedTabIndex.clamp(0, _pages.length - 1);
    final unsyncedCount = state.stats.unsyncedTotal;

    Widget buildSyncIcon(IconData icon) {
      if (unsyncedCount == 0) return Icon(icon);
      return Badge(
        label: Text(
          unsyncedCount > 99 ? '99+' : '$unsyncedCount',
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
        ),
        backgroundColor: state.stats.failedSyncs > 0
            ? VeritasPalette.statusFailed
            : VeritasPalette.goldBurnished,
        textColor: Colors.white,
        child: Icon(icon),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 840;

        if (isWide) {
          return Scaffold(
            body: Row(
              children: <Widget>[
                NavigationRail(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: controller.setSelectedTab,
                  extended: constraints.maxWidth >= 1120,
                  labelType: constraints.maxWidth >= 1120
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  leading: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: AcademicCrest(size: 44, darkBackground: true),
                  ),
                  destinations: <NavigationRailDestination>[
                    const NavigationRailDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard_rounded),
                      label: Text('Dashboard'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.groups_outlined),
                      selectedIcon: Icon(Icons.groups_rounded),
                      label: Text('Students'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.manage_search_outlined),
                      selectedIcon: Icon(Icons.manage_search_rounded),
                      label: Text('Search'),
                    ),
                    NavigationRailDestination(
                      icon: buildSyncIcon(Icons.cloud_sync_outlined),
                      selectedIcon: buildSyncIcon(Icons.cloud_sync_rounded),
                      label: const Text('Sync Center'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.settings_outlined),
                      selectedIcon: Icon(Icons.settings_rounded),
                      label: Text('Settings'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: IndexedStack(
                    index: selectedIndex,
                    children: _pages,
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: IndexedStack(
            index: selectedIndex,
            children: _pages,
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: VeritasPalette.parchmentBorder),
              ),
            ),
            child: NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: controller.setSelectedTab,
              destinations: <NavigationDestination>[
                const NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: 'Dashboard',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.groups_outlined),
                  selectedIcon: Icon(Icons.groups_rounded),
                  label: 'Students',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.manage_search_outlined),
                  selectedIcon: Icon(Icons.manage_search_rounded),
                  label: 'Search',
                ),
                NavigationDestination(
                  icon: buildSyncIcon(Icons.cloud_sync_outlined),
                  selectedIcon: buildSyncIcon(Icons.cloud_sync_rounded),
                  label: 'Sync Center',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings_rounded),
                  label: 'Settings',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
