import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/providers.dart';
import '../../../app/workspace.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/luggage_label.dart';
import '../../../mock/mock_missions.dart';
import '../../tracking/data/tracking_controller.dart';
import '../../tracking/presentation/consent_sheet.dart';
import '../data/mission_store.dart';
import '../domain/mission.dart';
import '../domain/mission_action.dart';
import 'mission_widgets.dart';
import 'missions_screen.dart' show MissionsLoading;

class MissionScreen extends ConsumerStatefulWidget {
  const MissionScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends ConsumerState<MissionScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(ref.read(workspaceProvider.future).then((w) => w.store.markSeen(widget.id)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final item = ref.watch(missionProvider(widget.id));
    return item.when(
      loading: () => Scaffold(appBar: AppBar(), body: const MissionsLoading()),
      error: (_, __) => Scaffold(
        appBar: AppBar(),
        body: MessageView(
          icon: MsIcons.lock,
          title: l.loadErrorTitle,
          message: l.loadErrorBody,
          actionLabel: l.tryAgain,
          onAction: () => ref.invalidate(workspaceProvider),
        ),
      ),
      data: (item) => item == null
          ? Scaffold(
              appBar: AppBar(),
              body: MessageView(
                icon: MsIcons.missions,
                title: l.missionGone,
                message: '',
                actionLabel: l.doneNext,
                onAction: () => context.go('/missions'),
              ),
            )
          : _MissionView(item),
    );
  }
}

class _MissionView extends ConsumerWidget {
  const _MissionView(this.item);

  final MissionItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.ms, m = item.mission;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: c.main,
            foregroundColor: c.onMain,
            iconTheme: IconThemeData(color: c.onMain),
            leading: BackButton(
                style: IconButton.styleFrom(foregroundColor: c.onMain),
                onPressed: () => context.canPop() ? context.pop() : context.go('/missions')),
            title: Text(m.code,
                textDirection: TextDirection.ltr, style: codeStyle(20, color: c.onMain)),
          ),
          SliverToBoxAdapter(child: _Header(item)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              child: LayoutBuilder(
                builder: (context, box) {
                  final where = _where(context);
                  final what = _what(context, isMock: ref.watch(configProvider).isMock);
                  // On a tablet: where to go on one side, what to do on the other.
                  if (box.maxWidth < 760) {
                    return PageWidth(child: _Stacked([...where, ...what]));
                  }
                  return PageWidth(
                    max: 1080,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _Stacked(where)),
                        const SizedBox(width: 16),
                        Expanded(child: _Stacked(what)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _NextStep(item),
    );
  }

  List<Widget> _where(BuildContext context) {
    final l = context.l, m = item.mission;
    final instructions = context.tr(m.instructions);
    return [
      if (item.needsDecision) _DecisionCard(m),
      Sheet(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IconLine(MsIcons.place, context.tr(m.address),
                size: 26, style: context.text.titleMedium),
            if (m.contactName != null) ...[
              const SizedBox(height: 14),
              IconLine(MsIcons.person, m.contactName!, size: 26, style: context.text.titleMedium),
            ],
            if (m.hasPosition || m.contactPhone != null) ...[
              const SizedBox(height: 20),
              _SideBySide([
                if (m.hasPosition)
                  OutlinedButton.icon(
                    onPressed: () => _navigate(context, m),
                    icon: const Icon(MsIcons.directions),
                    label: Text(l.navigate),
                  ),
                if (m.contactPhone != null)
                  OutlinedButton.icon(
                    onPressed: () => _open(
                        context, [Uri(scheme: 'tel', path: m.contactPhone!.replaceAll(' ', ''))]),
                    icon: const Icon(MsIcons.call),
                    label: Text(l.call),
                  ),
              ]),
            ],
          ],
        ),
      ),
      if (instructions.isNotEmpty)
        Sheet(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(l.instructions, icon: MsIcons.info),
              const SizedBox(height: 10),
              Text(instructions, style: context.text.bodyLarge),
            ],
          ),
        ),
    ];
  }

  List<Widget> _what(BuildContext context, {required bool isMock}) {
    final l = context.l, c = context.ms, m = item.mission;
    return [
      if (m.status == MissionStatus.issue)
        Sheet(
          child: IconLine(
            MsIcons.issue,
            [
              issueLabel(l, m.issueReason),
              if ((m.issueNote ?? '').isNotEmpty) m.issueNote!,
            ].join('\n'),
            color: c.dangerText,
            size: 28,
            style: context.text.titleMedium,
          ),
        ),
      if (m.targets.isNotEmpty) _Targets(m),
      if (MissionRules.allows(m, ActionType.reportIssue))
        TextButton.icon(
          key: const Key('report'),
          style: TextButton.styleFrom(
              foregroundColor: c.dangerText, iconColor: c.dangerText, iconSize: 26),
          onPressed: () => context.push('/mission/${m.id}/issue'),
          icon: const Icon(MsIcons.issue),
          label: Text(l.reportProblem),
        ),
      if (isMock && m.status == MissionStatus.inProgress)
        Text('${l.mockCodes}: ${mockCodesFor(m).map(ltr).join(', ')}',
            style: context.text.bodySmall),
    ];
  }

  Future<void> _navigate(BuildContext context, Mission m) {
    final at = '${m.latitude},${m.longitude}';
    return _open(context, [
      if (Theme.of(context).platform == TargetPlatform.iOS)
        Uri.parse('maps://?daddr=$at')
      else
        Uri.parse('geo:$at?q=$at'),
      Uri.parse('https://www.openstreetmap.org/directions?to=$at'),
    ]);
  }

  Future<void> _open(BuildContext context, List<Uri> choices) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l.cannotOpen;
    for (final uri in choices) {
      try {
        if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      } on PlatformException {
        // Try the next one.
      }
    }
    messenger.showSnackBar(SnackBar(content: Text(failed)));
  }
}

class _Header extends ConsumerWidget {
  const _Header(this.item);

  final MissionItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.ms, m = item.mission;
    final (icon, status) = statusLabel(l, m.status);
    final step = switch (m.status) {
      MissionStatus.assigned => 1,
      MissionStatus.accepted => 2,
      MissionStatus.inProgress || MissionStatus.issue => 3,
      MissionStatus.completed => 4,
      _ => 0,
    };
    return Material(
      color: c.main,
      shape: const BeveledRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(28))),
      child: PageWidth(
        max: 1112,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Takes the whole width, so that a short title is not centred.
              const SizedBox(width: double.infinity),
              Text(context.tr(m.title),
                  textScaler: context.titleScaler,
                  style: context.text.headlineMedium!.copyWith(color: c.onMain)),
              const SizedBox(height: 4),
              Text(context.tr(m.place), style: context.text.titleMedium!.copyWith(color: c.onMain)),
              const SizedBox(height: 18),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(window(m),
                    textDirection: TextDirection.ltr,
                    style: timeStyle(36, color: c.onMain, weight: FontWeight.w700)),
              ),
              if (step > 0) ...[
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: EyeletTrack(done: step, total: 4, color: c.accent, rest: c.onMain),
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 18,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  IconTag(icon, status, color: c.onMain),
                  if (m.priority.index >= MissionPriority.high.index)
                    PriorityFlag(m.priority)
                  else
                    IconTag(priorityIcon(m.priority), priorityLabel(l, m.priority),
                        color: c.onMain),
                  if (m.isLate(ref.read(clockProvider)()))
                    IconTag(MsIcons.late, l.late, color: c.onMain),
                  if (item.unsent > 0)
                    IconTag(MsIcons.toSend, l.unsent(item.unsent), color: c.onMain),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Two buttons in a row, or one above the other when words would not fit.
class _SideBySide extends StatelessWidget {
  const _SideBySide(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final roomy = box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 290;
        return Flex(
          direction: roomy ? Axis.horizontal : Axis.vertical,
          mainAxisSize: roomy ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: roomy ? CrossAxisAlignment.center : CrossAxisAlignment.stretch,
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0) const SizedBox.square(dimension: 12),
              roomy ? Expanded(child: child) : child,
            ],
          ],
        );
      });
}

/// Cards one under the other, with the same distance between them.
class _Stacked extends StatelessWidget {
  const _Stacked(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const SizedBox(height: 16),
            child,
          ],
        ],
      );
}

class _DecisionCard extends StatelessWidget {
  const _DecisionCard(this.mission);

  final Mission mission;

  @override
  Widget build(BuildContext context) => Sheet(
        child: IconLine(MsIcons.conflict, context.l.decisionStrip,
            size: 30, color: context.ms.dangerText, style: context.text.titleMedium),
      );
}

class _Targets extends StatelessWidget {
  const _Targets(this.mission);

  final Mission mission;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Sheet(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(l.itemsToScan, icon: MsIcons.scan, done: mission.allScanned),
                const SizedBox(height: 4),
                Text(l.scannedOf('${mission.scannedCount}', '${mission.targets.length}'),
                    style: context.text.bodySmall),
                if (mission.targets.length > 1) ...[
                  const SizedBox(height: 10),
                  EyeletTrack(
                      done: mission.scannedCount,
                      total: mission.targets.length,
                      color: context.ms.success,
                      rest: context.ms.inkSoft),
                ],
              ],
            ),
          ),
          const SizedBox(height: 6),
          for (final t in mission.targets) TargetTile(t, done: mission.scannedIds.contains(t.id)),
        ],
      ),
    );
  }
}

class TargetTile extends StatelessWidget {
  const TargetTile(this.target, {super.key, required this.done, this.trailing});

  final ScanTarget target;
  final bool done;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.ms;
    return Semantics(
      checked: done,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
        child: Row(
          children: [
            Icon(done ? MsIcons.selected : MsIcons.qr,
                size: 30, color: done ? c.success : c.inkSoft),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr(target.label), style: context.text.titleMedium),
                  if (target.quantity > 1)
                    Text(context.l.quantityOf('${target.quantity}'), style: context.text.bodySmall),
                ],
              ),
            ),
            if (target.location != null) ...[
              const SizedBox(width: 12),
              Text(target.location!,
                  textDirection: TextDirection.ltr, style: codeStyle(18, color: c.ink)),
            ],
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

/// The one thing to do next, always at the bottom, within reach of the thumb.
class _NextStep extends ConsumerWidget {
  const _NextStep(this.item);

  final MissionItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, m = item.mission;
    if (item.needsDecision) {
      return ActionBar(
        child: BusyButton(
          key: const Key('decide'),
          label: l.decide,
          icon: MsIcons.conflict,
          busy: false,
          onPressed: () => context.push('/mission/${m.id}/decide'),
        ),
      );
    }

    Future<void> act(ActionType type) async {
      unawaited(HapticFeedback.mediumImpact());
      final workspace = await ref.read(workspaceProvider.future);
      await workspace.act(m.id, type);
    }

    final (IconData, String, VoidCallback)? step = switch (m.status) {
      MissionStatus.assigned => (MsIcons.accepted, l.accept, () => act(ActionType.accept)),
      MissionStatus.accepted || MissionStatus.issue => (
          MsIcons.play,
          m.status == MissionStatus.issue ? l.resume : l.start,
          () async {
            final workspace = await ref.read(workspaceProvider.future);
            final answered =
                await workspace.store.db.readSetting(TrackingController.consentKey) != null;
            if (!answered && context.mounted) await askTrackingConsent(context, ref);
            await act(ActionType.start);
          }
        ),
      MissionStatus.inProgress when !m.allScanned => (
          MsIcons.scan,
          l.scanCodes,
          () => context.push('/mission/${m.id}/scan')
        ),
      MissionStatus.inProgress when m.proofRequired => (
          MsIcons.stamp,
          l.addProof,
          () => context.push('/mission/${m.id}/proof')
        ),
      MissionStatus.inProgress => (
          MsIcons.check,
          l.complete,
          () async {
            await act(ActionType.complete);
            if (context.mounted) context.go('/done/${m.id}');
          }
        ),
      _ => null,
    };
    if (step == null) return const SizedBox.shrink();
    return ActionBar(
      child: BusyButton(
          key: const Key('next-step'),
          label: step.$2,
          icon: step.$1,
          busy: false,
          onPressed: step.$3),
    );
  }
}
