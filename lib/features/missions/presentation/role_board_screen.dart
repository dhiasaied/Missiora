import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/shell.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/luggage_label.dart';
import '../../map/presentation/map_screen.dart';
import '../domain/mission.dart';
import 'mission_screen.dart';
import 'mission_widgets.dart';

/// The second tab, made for each trade.
class RoleBoardScreen extends ConsumerWidget {
  const RoleBoardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(roleProvider)) {
        WorkerRole.driver => const MapScreen(),
        WorkerRole.picker => const PickingScreen(),
        WorkerRole.hotel => const RoomsScreen(),
      };
}

/// Lines of all accepted orders in walking order, aisle after aisle.
class PickingScreen extends ConsumerWidget {
  const PickingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final missions = [
      for (final i in ref.watch(missionsProvider).valueOrNull ?? const [])
        if (i.mission.status == MissionStatus.accepted ||
            i.mission.status == MissionStatus.inProgress)
          i.mission as Mission,
    ];
    final aisles = <String, List<(Mission, ScanTarget)>>{};
    for (final m in missions) {
      for (final t in m.targets) {
        aisles.putIfAbsent((t.location ?? '–').split('-').first, () => []).add((m, t));
      }
    }
    final names = aisles.keys.toList()..sort();
    return Scaffold(
      appBar: AppBar(titleSpacing: 20, title: Text(l.pickingTitle)),
      body: names.isEmpty
          ? MessageView(icon: MsIcons.shelves, title: l.pickingEmpty, message: l.pickingEmptyBody)
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              children: [
                for (final name in names)
                  PageWidth(
                    max: 760,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                          child: SectionTitle(l.aisle(ltr(name)), icon: MsIcons.shelves),
                        ),
                        Sheet(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            children: [
                              for (final (m, t) in aisles[name]!
                                ..sort(
                                    (a, b) => (a.$2.location ?? '').compareTo(b.$2.location ?? '')))
                                InkWell(
                                  onTap: () => context.push('/mission/${m.id}'),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      TargetTile(t, done: m.scannedIds.contains(t.id)),
                                      Padding(
                                        padding:
                                            const EdgeInsetsDirectional.only(start: 64, bottom: 14),
                                        child: Align(
                                          alignment: AlignmentDirectional.centerStart,
                                          child: CodeLabel(m.code, priority: m.priority, size: 13),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Open rooms, floor by floor, as doors along a corridor.
class RoomsScreen extends ConsumerWidget {
  const RoomsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.ms;
    final floors = <String, List<(Mission, String)>>{};
    for (final i in ref.watch(missionsProvider).valueOrNull ?? const []) {
      final m = i.mission as Mission;
      final parts = (m.targets.firstOrNull?.location ?? '').split('-');
      if (!m.status.isOpen || parts.length < 2) continue;
      floors.putIfAbsent(parts.first, () => []).add((m, parts[1]));
    }
    final names = floors.keys.toList()..sort((a, b) => b.compareTo(a));
    return Scaffold(
      appBar: AppBar(titleSpacing: 20, title: Text(l.roomsTitle)),
      body: names.isEmpty
          ? MessageView(icon: MsIcons.door, title: l.roomsEmpty, message: l.roomsEmptyBody)
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              children: [
                for (final name in names)
                  PageWidth(
                    max: 760,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
                          child: SectionTitle(l.floor(name), icon: MsIcons.door),
                        ),
                        for (final (m, room) in floors[name]!)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Material(
                              color: c.surface,
                              shape: LuggageLabelBorder(
                                  cut: 22, hole: 0, side: BorderSide(color: c.line, width: 1.5)),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => context.push('/mission/${m.id}'),
                                child: IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Container(
                                        width: 108,
                                        color: m.status == MissionStatus.inProgress
                                            ? c.accent
                                            : c.main,
                                        alignment: Alignment.center,
                                        padding: const EdgeInsets.symmetric(vertical: 22),
                                        child: Text(room,
                                            style: codeStyle(32,
                                                color: m.status == MissionStatus.inProgress
                                                    ? c.onAccent
                                                    : c.onMain)),
                                      ),
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(context.tr(m.title),
                                                  style: context.text.titleMedium),
                                              const SizedBox(height: 8),
                                              Wrap(
                                                spacing: 14,
                                                runSpacing: 6,
                                                children: [
                                                  Text(window(m),
                                                      textDirection: TextDirection.ltr,
                                                      style: timeStyle(17,
                                                          color: c.ink, weight: FontWeight.w700)),
                                                  IconTag(statusLabel(l, m.status).$1,
                                                      statusLabel(l, m.status).$2,
                                                      color: statusColor(c, m.status)),
                                                  if (m.priority == MissionPriority.urgent)
                                                    IconTag(
                                                        MsIcons.priorityUrgent, l.priorityUrgent,
                                                        color: c.dangerText),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
