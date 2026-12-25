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
import '../../missions/data/mission_store.dart';
import '../../missions/domain/mission_action.dart';
import '../../missions/presentation/mission_widgets.dart';
import 'sync_screen.dart';

/// Shows both sides and lets the worker choose. Nothing is decided silently.
class ConflictScreen extends ConsumerStatefulWidget {
  const ConflictScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<ConflictScreen> createState() => _ConflictScreenState();
}

class _ConflictScreenState extends ConsumerState<ConflictScreen> {
  bool _busy = false;

  Future<void> _choose({required bool keepMine}) async {
    setState(() => _busy = true);
    final workspace = await ref.read(workspaceProvider.future);
    await workspace.resolve(widget.id, keepMine: keepMine);
    if (mounted) context.canPop() ? context.pop() : context.go('/missions');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.ms;
    final item = ref.watch(missionProvider(widget.id)).valueOrNull;
    final open = [
      for (final r in (ref.watch(outboxProvider).valueOrNull ?? const <OutboxRow>[]).reversed)
        if (r.missionId == widget.id && r.state.isOpen) r,
    ];
    final blocked = open
        .where((r) => r.state == OutboxState.conflict || r.state == OutboxState.rejected)
        .firstOrNull;
    if (item == null || blocked == null) {
      return Scaffold(
        appBar: AppBar(),
        body: MessageView(
          icon: MsIcons.synced,
          title: l.syncUpToDate,
          message: '',
          actionLabel: l.doneNext,
          onAction: () => context.go('/missions'),
        ),
      );
    }
    final theirs = MissionStore.conflictOf(blocked);
    final rejected = blocked.state == OutboxState.rejected;
    final canKeep = rejected || blocked.canOverride;

    return Scaffold(
      appBar: AppBar(title: Text(l.conflictTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: PageWidth(
          max: 860,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconChip(rejected ? MsIcons.blocked : MsIcons.conflict,
                      size: 56, color: c.danger, onColor: c.onDanger),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                        rejected
                            ? l.rejectedBody(ltr(item.mission.code))
                            : l.conflictBody(ltr(item.mission.code)),
                        style: context.text.bodyLarge),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              LayoutBuilder(builder: (context, box) {
                final mine = _Version(
                  title: l.conflictYours,
                  icon: MsIcons.person,
                  color: c.main,
                  onColor: c.onMain,
                  children: [
                    for (final r in open)
                      Row(
                        children: [
                          const Icon(MsIcons.check, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Text(actionLabel(l, ActionType.parse(r.type)),
                                  style: context.text.titleMedium)),
                          const SizedBox(width: 10),
                          Text(clock(r.occurredAt), style: timeStyle(16, color: c.ink)),
                        ],
                      ),
                  ],
                );
                final other = theirs == null
                    ? null
                    : _Version(
                        title: l.conflictTheirs,
                        icon: MsIcons.send,
                        color: c.accent,
                        onColor: c.onAccent,
                        children: [
                          IconTag(
                              statusLabel(l, theirs.status).$1, statusLabel(l, theirs.status).$2,
                              color: c.dangerText),
                        ],
                      );
                if (other == null) return mine;
                if (box.maxWidth < 620) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [mine, const SizedBox(height: 14), other],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: mine),
                    const SizedBox(width: 14),
                    Expanded(child: other),
                  ],
                );
              }),
              const SizedBox(height: 16),
              if (!canKeep) ...[
                IconLine(MsIcons.info, l.conflictNoKeep),
                const SizedBox(height: 12),
              ],
              IconLine(MsIcons.archive, l.conflictTakeNote),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ActionBar(
          child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (canKeep) ...[
            BusyButton(
              key: const Key('keep-mine'),
              label: rejected ? l.sendAgain : l.conflictKeep,
              busy: _busy,
              onPressed: () => _choose(keepMine: true),
            ),
            const SizedBox(height: 10),
          ],
          OutlinedButton(
            key: const Key('take-theirs'),
            onPressed: _busy ? null : () => _choose(keepMine: false),
            child: Text(l.conflictTake, textAlign: TextAlign.center),
          ),
        ],
      )),
    );
  }
}

/// One side of the disagreement, as a label with a coloured head.
class _Version extends StatelessWidget {
  const _Version({
    required this.title,
    required this.icon,
    required this.color,
    required this.onColor,
    required this.children,
  });

  final String title;
  final IconData icon;
  final Color color;
  final Color onColor;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
        color: context.ms.surface,
        shape: LuggageLabelBorder(
            cut: 22, hole: 0, side: BorderSide(color: context.ms.inkSoft, width: 1.5)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: color,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(22, 14, 18, 14),
                child: Row(
                  children: [
                    Icon(icon, size: 26, color: onColor),
                    const SizedBox(width: 12),
                    Expanded(
                        child:
                            Text(title, style: context.text.titleLarge!.copyWith(color: onColor))),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final child in children)
                    Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: child),
                ],
              ),
            ),
          ],
        ),
      );
}
