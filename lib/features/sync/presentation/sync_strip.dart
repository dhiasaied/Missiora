import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/common.dart';
import '../domain/sync_status.dart';

/// A line under the status bar, only when the worker should know something.
class SyncStrip extends ConsumerWidget {
  const SyncStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.ms;
    final link = ref.watch(syncStatusProvider).valueOrNull?.link;
    final unsent = ref.watch(unsentCountProvider);
    final decisions = ref
            .watch(missionsProvider)
            .valueOrNull
            ?.where((i) => i.needsDecision)
            .map((i) => i.mission.id)
            .toList() ??
        const [];

    final (IconData, String, Color, Color)? content = decisions.isNotEmpty
        ? (MsIcons.conflict, l.decisionStrip, c.danger, c.onDanger)
        : switch (link) {
            ServerLink.offline => (
                MsIcons.offline,
                unsent == 0 ? l.offlineStrip : '${l.offlineStrip} ${l.unsent(unsent)}.',
                c.ink,
                c.ground
              ),
            ServerLink.busy => (MsIcons.busy, l.busyStrip, c.ink, c.ground),
            _ => null,
          };

    return AnimatedSize(
      duration: quick(context),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: content == null
          ? const SizedBox(width: double.infinity)
          : Material(
              color: content.$3,
              child: InkWell(
                onTap: () => context
                    .push(decisions.length == 1 ? '/mission/${decisions.single}/decide' : '/sync'),
                child: Semantics(
                  liveRegion: true,
                  button: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    child: Row(
                      children: [
                        Icon(content.$1, color: content.$4, size: 28),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(content.$2,
                              style: context.text.labelMedium!
                                  .copyWith(color: content.$4, height: 1.35)),
                        ),
                        Icon(MsIcons.forward, color: content.$4),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// How the exchange with the server stands, for the top of the mission list.
class SyncButton extends ConsumerWidget {
  const SyncButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final status = ref.watch(syncStatusProvider).valueOrNull;
    final unsent = ref.watch(unsentCountProvider);
    final (icon, label) = switch (status) {
      SyncStatus(busy: true) => (MsIcons.sync, l.syncWorking),
      SyncStatus(link: ServerLink.offline) => (MsIcons.offline, l.unsent(unsent)),
      _ when unsent > 0 => (MsIcons.toSend, l.unsent(unsent)),
      _ => (MsIcons.synced, l.syncUpToDate),
    };
    return IconButton(
      key: const Key('sync-button'),
      tooltip: label,
      onPressed: () => context.push('/sync'),
      icon: Badge(
        isLabelVisible: unsent > 0,
        label: Text('$unsent'),
        backgroundColor: context.ms.danger,
        textColor: context.ms.onDanger,
        child: TurningIcon(icon, turning: status?.busy ?? false, size: 30),
      ),
    );
  }
}
