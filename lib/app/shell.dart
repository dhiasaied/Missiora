import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/ms_icons.dart';
import '../core/utils/labels.dart';
import '../features/auth/data/session_controller.dart';
import '../features/auth/domain/session.dart';
import '../features/missions/domain/mission.dart';
import '../features/sync/presentation/sync_strip.dart';

final roleProvider = Provider<WorkerRole>((ref) => switch (ref.watch(sessionProvider)) {
      SignedIn(:final worker) => worker.role,
      _ => WorkerRole.driver,
    });

/// The four areas. The second one depends on the role: a map for drivers, a
/// picking list for the warehouse, rooms by floor for the hotel.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final (boardIcon, boardLabel) = switch (ref.watch(roleProvider)) {
      WorkerRole.driver => (MsIcons.map, l.tabMap),
      WorkerRole.picker => (MsIcons.shelves, l.tabPicking),
      WorkerRole.hotel => (MsIcons.door, l.tabRooms),
    };
    final tabs = [
      (MsIcons.missions, l.tabMissions),
      (boardIcon, boardLabel),
      (MsIcons.scan, l.tabScan),
      (MsIcons.more, l.tabMore),
    ];
    void go(int i) => shell.goBranch(i, initialLocation: i == shell.currentIndex);
    final body = Column(
      children: [
        const SafeArea(bottom: false, child: SyncStrip()),
        Expanded(child: MediaQuery.removePadding(context: context, removeTop: true, child: shell)),
      ],
    );

    if (MediaQuery.sizeOf(context).width >= 720) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              child: NavigationRail(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: go,
                labelType: NavigationRailLabelType.all,
                minWidth: 96,
                destinations: [
                  for (final (icon, label) in tabs)
                    NavigationRailDestination(
                        icon: Icon(icon),
                        label: Text(label),
                        padding: const EdgeInsets.symmetric(vertical: 8)),
                ],
              ),
            ),
            VerticalDivider(width: 1, color: context.ms.line),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: go,
        destinations: [
          for (final (icon, label) in tabs) NavigationDestination(icon: Icon(icon), label: label),
        ],
      ),
    );
  }
}
