import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/workspace.dart';
import '../../../core/database/app_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/luggage_label.dart';
import '../../missions/domain/mission.dart';
import '../../missions/domain/mission_action.dart';
import '../domain/sync_status.dart';

final outboxProvider = StreamProvider<List<OutboxRow>>((ref) async* {
  final workspace = await ref.watch(workspaceProvider.future);
  yield* workspace.store.watchOutbox();
});

/// Every action of the last days and what became of it.
class SyncScreen extends ConsumerWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.ms;
    final status = ref.watch(syncStatusProvider).valueOrNull ?? const SyncStatus();
    final unsent = ref.watch(unsentCountProvider);
    final rows = ref.watch(outboxProvider).valueOrNull ?? const [];
    final missions = {
      for (final i in ref.watch(missionsProvider).valueOrNull ?? const [])
        i.mission.id: i.mission as Mission,
    };
    return Scaffold(
      appBar: AppBar(title: Text(l.syncTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          PageWidth(
            child: LuggageLabel(
              color: c.main,
              bandWidth: 56,
              cut: 30,
              hole: 9,
              ring: c.accent,
              cord: c.ink,
              padding: const EdgeInsetsDirectional.fromSTEB(6, 24, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(status.busy ? l.syncWorking : l.unsent(unsent),
                            style: context.text.headlineMedium!.copyWith(color: c.onMain)),
                      ),
                      const SizedBox(width: 12),
                      TurningIcon(
                        switch (status) {
                          SyncStatus(busy: true) => MsIcons.sync,
                          SyncStatus(link: ServerLink.offline) => MsIcons.offline,
                          SyncStatus(link: ServerLink.busy) => MsIcons.busy,
                          _ when unsent > 0 => MsIcons.toSend,
                          _ => MsIcons.synced,
                        },
                        turning: status.busy,
                        size: 44,
                        color: c.onMain,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    switch (status.link) {
                      ServerLink.offline => l.offlineStrip,
                      ServerLink.busy => l.busyStrip,
                      _ => status.lastSuccess == null
                          ? l.syncNever
                          : l.syncLast(ltr(clock(status.lastSuccess!))),
                    },
                    style: context.text.bodyLarge!.copyWith(color: c.onMain),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  const HangingLabel(MsIcons.synced),
                  const SizedBox(height: 22),
                  Text(l.syncEmpty,
                      textAlign: TextAlign.center,
                      style: context.text.bodyLarge!.copyWith(color: c.inkSoft)),
                ],
              ),
            )
          else
            PageWidth(
              child: Sheet(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    for (final (i, row) in rows.indexed) ...[
                      if (i > 0)
                        const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 18), child: Perforation()),
                      _ActionTile(row, missions[row.missionId]),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: ActionBar(
        child: BusyButton(
          key: const Key('sync-now'),
          label: l.syncNow,
          icon: MsIcons.sync,
          busy: status.busy,
          onPressed: () async =>
              (await ref.read(workspaceProvider.future)).engine.networkReturned(),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile(this.row, this.mission);

  final OutboxRow row;
  final Mission? mission;

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.ms;
    final (icon, label) = outboxLabel(l, row.state);
    final needsDecision = row.state == OutboxState.conflict || row.state == OutboxState.rejected;
    final color = needsDecision
        ? c.dangerText
        : row.state == OutboxState.done
            ? c.success
            : c.inkSoft;
    return InkWell(
      onTap: mission == null
          ? null
          : () => context.push(
              needsDecision ? '/mission/${row.missionId}/decide' : '/mission/${row.missionId}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        child: Row(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(actionLabel(l, ActionType.parse(row.type)), style: context.text.titleMedium),
                  Text(label, style: context.text.bodySmall!.copyWith(color: color)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(mission?.code ?? '',
                    textDirection: TextDirection.ltr, style: codeStyle(14, color: c.ink)),
                const SizedBox(height: 4),
                Text(clock(row.occurredAt),
                    style: timeStyle(13, color: c.inkSoft, weight: FontWeight.w400)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
