import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/workspace.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/luggage_label.dart';
import '../../auth/data/session_controller.dart';
import '../../auth/domain/session.dart';
import '../../auth/presentation/sign_in_screen.dart';
import '../../sync/presentation/sync_strip.dart';
import '../data/mission_store.dart';
import '../domain/mission.dart';
import 'mission_widgets.dart';

/// Two labels side by side on a tablet.
const _width = 980.0;

class MissionsScreen extends ConsumerStatefulWidget {
  const MissionsScreen({super.key});

  @override
  ConsumerState<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends ConsumerState<MissionsScreen> {
  bool _history = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final session = ref.watch(sessionProvider);
    final items = ref.watch(missionsProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: session is SignedIn
            ? Row(
                children: [
                  if (MediaQuery.sizeOf(context).width >= 360) ...[
                    IconChip(roleIcon(session.worker.role)),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(session.worker.name, style: context.text.titleLarge),
                        Text(
                            [
                              session.worker.site,
                              if (ref.watch(configProvider).isMock) l.mockBadge,
                            ].join(' / '),
                            style: context.text.bodySmall),
                      ],
                    ),
                  ),
                ],
              )
            : null,
        actions: [
          const SyncButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          PageWidth(
            max: _width + 32,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: _Tabs(
                labels: [l.filterOpen, l.filterDone],
                selected: _history ? 1 : 0,
                onSelected: (i) => setState(() => _history = i == 1),
              ),
            ),
          ),
          Expanded(
            child: items.when(
              skipLoadingOnReload: true,
              loading: () => const MissionsLoading(),
              error: (_, __) => MessageView(
                icon: MsIcons.lock,
                title: l.loadErrorTitle,
                message: l.loadErrorBody,
                actionLabel: l.tryAgain,
                onAction: () => ref.invalidate(workspaceProvider),
              ),
              data: (all) => _MissionList(
                items: [
                  for (final i in all)
                    if (i.mission.status.isOpen != _history || (!_history && i.needsDecision)) i,
                ],
                history: _history,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MissionList extends ConsumerWidget {
  const _MissionList({required this.items, required this.history});

  final List<MissionItem> items;
  final bool history;

  /// What the worker should look at first: work under way, then the earliest
  /// mission already accepted, then the earliest one.
  static MissionItem? _now(List<MissionItem> items) {
    MissionItem? first(MissionStatus s) => items.where((i) => i.mission.status == s).firstOrNull;
    return first(MissionStatus.inProgress) ??
        first(MissionStatus.accepted) ??
        first(MissionStatus.assigned) ??
        items.firstOrNull;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final now = history ? null : _now(items);
    final rest = [
      for (final i in history ? items.reversed : items)
        if (i != now) i,
    ];
    return RefreshIndicator(
      onRefresh: () async => (await ref.read(workspaceProvider.future)).engine.networkReturned(),
      child: items.isEmpty
          ? LayoutBuilder(
              builder: (_, box) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: box.maxHeight,
                  child: MessageView(
                    icon: history ? MsIcons.history : MsIcons.pause,
                    title: history ? l.emptyDoneTitle : l.emptyOpenTitle,
                    message: history ? l.emptyDoneBody : l.emptyOpenBody,
                  ),
                ),
              ),
            )
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                if (now != null)
                  PageWidth(
                      max: _width, child: MissionHero(now, key: Key('now-${now.mission.id}'))),
                if (rest.isNotEmpty) ...[
                  if (!history)
                    PageWidth(
                      max: _width,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 28, 4, 12),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(l.nextSection, style: context.text.titleLarge),
                        ),
                      ),
                    ),
                  PageWidth(max: _width, child: _Labels(rest)),
                ],
              ],
            ),
    );
  }
}

class _Labels extends StatelessWidget {
  const _Labels(this.items);

  final List<MissionItem> items;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        const gap = 12.0;
        final columns = box.maxWidth >= 700 ? 2 : 1;
        final width = (box.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final item in items)
              SizedBox(key: ValueKey(item.mission.id), width: width, child: MissionRowTile(item)),
          ],
        );
      });
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.labels, required this.selected, required this.onSelected});

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  static const _icons = [MsIcons.missions, MsIcons.history];

  @override
  Widget build(BuildContext context) {
    final c = context.ms;
    return Row(
      children: [
        for (final (i, label) in labels.indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              selected: i == selected,
              button: true,
              child: Material(
                color: i == selected ? c.ink : c.surface,
                animationDuration: quick(context),
                shape: LuggageLabelBorder(
                  cut: 14,
                  hole: 0,
                  side: i == selected ? BorderSide.none : BorderSide(color: c.inkSoft, width: 1.5),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelected(i),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: touch),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      child: Center(
                          heightFactor: 1,
                          child: Flex(
                            direction: MediaQuery.textScalerOf(context).scale(1) > 1.3
                                ? Axis.vertical
                                : Axis.horizontal,
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(_icons[i],
                                  size: 26, color: i == selected ? c.ground : c.inkSoft),
                              const SizedBox.square(dimension: 8),
                              Flexible(
                                child: Text(label,
                                    textScaler: context.titleScaler,
                                    style: context.text.titleMedium!
                                        .copyWith(color: i == selected ? c.ground : c.ink)),
                              ),
                            ],
                          )),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Blank labels where the missions will be.
class MissionsLoading extends StatefulWidget {
  const MissionsLoading({super.key});

  @override
  State<MissionsLoading> createState() => _MissionsLoadingState();
}

class _MissionsLoadingState extends State<MissionsLoading> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.calm ? _pulse.value = 0 : _pulse.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ms;
    Widget bar(double width, double height) => FractionallySizedBox(
          widthFactor: width,
          child: Container(height: height, color: c.line),
        );
    Widget blank(double height) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: LuggageLabel(
            color: c.surface,
            outline: c.line,
            band: c.line,
            bandWidth: 36,
            child: SizedBox(
              height: height,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(0.5, 20),
                  const SizedBox(height: 14),
                  bar(0.85, 14),
                  const SizedBox(height: 10),
                  bar(0.6, 14),
                ],
              ),
            ),
          ),
        );
    return Semantics(
      label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: Tween(begin: 1.0, end: 0.45).animate(_pulse),
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: PageWidth(
              max: 760,
              child: Column(children: [blank(180), blank(90), blank(90), blank(90)]),
            ),
          ),
        ),
      ),
    );
  }
}
