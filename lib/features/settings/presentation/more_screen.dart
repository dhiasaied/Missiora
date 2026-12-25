import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/settings.dart';
import '../../../app/workspace.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/luggage_label.dart';
import '../../auth/data/session_controller.dart';
import '../../auth/domain/session.dart';
import '../../auth/presentation/sign_in_screen.dart';
import '../../missions/domain/mission.dart';
import '../../sync/data/sync_engine.dart';
import '../../tracking/data/tracking_controller.dart';
import '../../tracking/presentation/consent_sheet.dart';

final trackingConsentProvider = StreamProvider<bool?>((ref) async* {
  final workspace = await ref.watch(workspaceProvider.future);
  yield* TrackingController.consentOf(workspace.store);
});

final trackingActiveProvider = StreamProvider<bool>((ref) async* {
  final workspace = await ref.watch(workspaceProvider.future);
  yield workspace.tracking.isActive;
  yield* workspace.tracking.active;
});

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.ms;
    final session = ref.watch(sessionProvider);
    final worker = session is SignedIn ? session.worker : null;
    final unsent = ref.watch(unsentCountProvider);
    final consent = ref.watch(trackingConsentProvider).valueOrNull ?? false;
    final tracking = ref.watch(trackingActiveProvider).valueOrNull ?? false;
    final active = ref
        .watch(missionsProvider)
        .valueOrNull
        ?.where((i) => i.mission.status == MissionStatus.inProgress)
        .firstOrNull
        ?.mission;
    final settings = ref.watch(settingsProvider);
    final isMock = ref.watch(configProvider).isMock;

    return Scaffold(
      appBar: AppBar(titleSpacing: 20, title: Text(l.tabMore)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          if (worker != null)
            PageWidth(
              child: LuggageLabel(
                color: c.main,
                bandWidth: 56,
                cut: 28,
                hole: 9,
                ring: c.accent,
                cord: c.ink,
                padding: const EdgeInsetsDirectional.fromSTEB(6, 20, 20, 20),
                child: Row(
                  children: [
                    Icon(roleIcon(worker.role), size: 48, color: c.onMain),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(worker.name,
                              style: context.text.headlineSmall!.copyWith(color: c.onMain)),
                          Text('${roleLabel(context, worker.role)}, ${worker.site}',
                              style: context.text.bodyMedium!.copyWith(color: c.onMain)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          PageWidth(
            child: Sheet(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  _Row(
                    key: const Key('open-sync'),
                    icon: MsIcons.sync,
                    title: l.syncTitle,
                    subtitle: l.unsent(unsent),
                    onTap: () => context.push('/sync'),
                  ),
                  _Row(
                    key: const Key('open-appearance'),
                    icon: MsIcons.colours,
                    title: l.appearance,
                    subtitle: l.appearanceBody,
                    trailing: _Dots([c.main, c.accent]),
                    onTap: () => context.push('/appearance'),
                  ),
                  _Row(
                    key: const Key('open-language'),
                    icon: MsIcons.language,
                    title: l.language,
                    subtitle: languageNames[settings.language] ?? l.languageSystem,
                    onTap: () => _chooseLanguage(context, ref),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          PageWidth(
            child: Sheet(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MergeSemantics(
                    child: Row(
                      children: [
                        const IconChip(MsIcons.position),
                        const SizedBox(width: 16),
                        Expanded(child: Text(l.trackingTitle, style: context.text.titleMedium)),
                        const SizedBox(width: 12),
                        Switch(
                          key: const Key('tracking'),
                          value: consent,
                          activeTrackColor: c.main,
                          activeColor: c.onMain,
                          onChanged: (v) => applyTrackingConsent(ref, agreed: v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(l.trackingBody, style: context.text.bodySmall),
                  if (consent && active != null) ...[
                    const SizedBox(height: 12),
                    tracking
                        ? IconLine(MsIcons.position, l.trackingOn(ltr(active.code)),
                            color: c.mainText)
                        : IconLine(MsIcons.positionOff, l.trackingBlocked, color: c.dangerText),
                    if (!tracking)
                      TextButton(
                        onPressed: () async {
                          final source = ref.read(positionSourceProvider);
                          await source.openSettings(await source.access());
                        },
                        child: Text(l.openSettings),
                      ),
                  ],
                ],
              ),
            ),
          ),
          if (!ref.watch(pushServiceProvider).isConfigured) ...[
            const SizedBox(height: 16),
            PageWidth(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: IconLine(MsIcons.bellOff, l.pushOff, style: context.text.bodySmall),
              ),
            ),
          ],
          if (isMock) ...[const SizedBox(height: 22), const PageWidth(child: MockPanel())],
          const SizedBox(height: 22),
          PageWidth(
            child: OutlinedButton.icon(
              key: const Key('sign-out'),
              onPressed: () => _signOut(context, ref, unsent),
              icon: const Icon(MsIcons.signOut),
              label: Text(l.signOut),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref, int unsent) async {
    final l = context.l;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.signOutTitle),
        content: Text(unsent == 0 ? l.signOutClean : l.signOutUnsent(unsent)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          TextButton(
              key: const Key('sign-out-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.signOut)),
        ],
      ),
    );
    if (yes ?? false) await ref.read(sessionProvider.notifier).signOut();
  }

  Future<void> _chooseLanguage(BuildContext context, WidgetRef ref) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (context) => SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final e in {null: context.l.languageSystem, ...languageNames}.entries)
                  ChoiceRow(
                    key: Key('language-${e.key}'),
                    label: e.value,
                    selected: e.key == ref.read(settingsProvider).language,
                    onTap: () {
                      ref.read(settingsProvider.notifier).setLanguage(e.key);
                      Navigator.pop(context);
                    },
                  ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      );
}

const languageNames = {'fr': 'Français', 'en': 'English', 'ar': 'العربية'};

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        minTileHeight: 78,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        leading: IconChip(icon),
        title: Text(title, style: context.text.titleMedium),
        subtitle: subtitle == null ? null : Text(subtitle!, style: context.text.bodySmall),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailing != null) ...[trailing!, const SizedBox(width: 8)],
            Icon(MsIcons.forward, color: context.ms.inkSoft),
          ],
        ),
      );
}

class _Dots extends StatelessWidget {
  const _Dots(this.colors);

  final List<Color> colors;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          for (final color in colors)
            Container(
              width: 24,
              height: 28,
              margin: const EdgeInsetsDirectional.only(start: 4),
              decoration: ShapeDecoration(
                color: color,
                shape: BeveledRectangleBorder(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(7)),
                  side: BorderSide(color: context.ms.inkSoft),
                ),
              ),
            ),
        ],
      );
}

/// MOCK. Lets a tester play the dispatcher. Absent when a server is configured.
class MockPanel extends ConsumerStatefulWidget {
  const MockPanel({super.key});

  @override
  ConsumerState<MockPanel> createState() => _MockPanelState();
}

class _MockPanelState extends ConsumerState<MockPanel> {
  void _onNext(void Function(String missionId) decide) {
    final session = ref.read(sessionProvider);
    if (session is! SignedIn) return;
    final open = ref.read(backendProvider).mock!.backend.openFor(session.worker.id);
    // Leave the mission under way alone when there is another one.
    final target =
        open.where((m) => m.status != MissionStatus.inProgress).firstOrNull ?? open.firstOrNull;
    if (target == null) return _say(context.l.mockNothing);
    decide(target.id);
    _say(context.l.mockSent);
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.ms;
    final mock = ref.watch(backendProvider).mock!;
    final server = mock.backend;
    Widget button(String key, IconData icon, String label, VoidCallback onPressed) =>
        TextButton.icon(
          key: Key(key),
          style: TextButton.styleFrom(
              foregroundColor: c.ink,
              alignment: AlignmentDirectional.centerStart,
              padding: const EdgeInsets.symmetric(horizontal: 18)),
          onPressed: onPressed,
          icon: Icon(icon, size: 26, color: c.mainText),
          label: Text(label, style: context.text.titleMedium),
        );
    return DecoratedBox(
      decoration: ShapeDecoration(
          shape: LuggageLabelBorder(
              cut: 18, hole: 0, bothCuts: false, side: BorderSide(color: c.inkSoft, width: 1.5))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.mockTitle, style: context.text.titleLarge),
                  const SizedBox(height: 4),
                  Text(l.mockBody, style: context.text.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              key: const Key('mock-offline'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 18),
              secondary: Icon(MsIcons.offline, color: c.mainText),
              title: Text(l.mockOffline, style: context.text.titleMedium),
              activeTrackColor: c.main,
              activeColor: c.onMain,
              value: mock.offline,
              onChanged: (v) {
                setState(() => mock.offline = v);
                unawaited(
                    ref.read(workspaceProvider.future).then((w) => w.engine.networkReturned()));
              },
            ),
            button('mock-new', MsIcons.fresh, l.mockNew, () {
              final session = ref.read(sessionProvider);
              if (session is! SignedIn) return;
              server.assignNew(session.worker.role);
              _say(l.mockSent);
            }),
            button('mock-reassign', MsIcons.reassigned, l.mockReassign,
                () => _onNext((id) => server.reassign(id))),
            button('mock-urgent', MsIcons.priorityUrgent, l.mockUrgent,
                () => _onNext((id) => server.setPriority(id, MissionPriority.urgent))),
            button('mock-reset', MsIcons.restart, l.mockReset, () async {
              final workspace = await ref.read(workspaceProvider.future);
              server.seed();
              // An unknown cursor makes the server send everything again.
              await workspace.store.db.writeSetting(SyncEngine.cursorKey, 'fresh');
              await workspace.engine.networkReturned();
              if (mounted) _say(l.mockSent);
            }),
          ],
        ),
      ),
    );
  }
}
