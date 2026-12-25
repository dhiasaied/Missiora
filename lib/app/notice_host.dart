import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/ms_icons.dart';
import '../core/utils/labels.dart';
import '../core/widgets/luggage_label.dart';
import '../features/missions/data/mission_store.dart';
import 'providers.dart';
import 'router.dart';
import 'workspace.dart';

/// Shows what the dispatcher has just changed, over any screen, and follows
/// the app between foreground and background.
class NoticeHost extends ConsumerStatefulWidget {
  const NoticeHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<NoticeHost> createState() => _NoticeHostState();
}

class _NoticeHostState extends ConsumerState<NoticeHost> with WidgetsBindingObserver {
  StreamSubscription<MissionNotice>? _notices;
  StreamSubscription<String>? _opened;
  Workspace? _workspace;
  final List<MissionNotice> _queue = [];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final push = ref.read(pushServiceProvider);
    _opened = push.opened.listen(_open);
    ref.listenManual(workspaceProvider, fireImmediately: true, (_, next) {
      final workspace = next.valueOrNull;
      if (identical(workspace, _workspace)) return;
      _workspace = workspace;
      _notices?.cancel();
      _notices = workspace?.engine.notices.listen(_show);
      _nameTracking();
      final first = workspace == null ? null : push.takeFirstMission();
      if (first != null) _open(first);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _nameTracking();
  }

  void _nameTracking() => _workspace?.tracking.notification =
      (title: context.l.trackingNotice, text: context.l.trackingNoticeBody);

  void _open(String missionId) => ref.read(routerProvider).push('/mission/$missionId');

  void _show(MissionNotice notice) {
    HapticFeedback.heavyImpact();
    setState(() {
      _queue
        ..removeWhere((n) => n.mission.id == notice.mission.id)
        ..add(notice);
    });
    _arm();
  }

  void _arm() {
    _timer?.cancel();
    if (_queue.isEmpty) return;
    _timer = Timer(const Duration(seconds: 8), _dismiss);
  }

  void _dismiss() {
    if (!mounted || _queue.isEmpty) return;
    setState(() => _queue.removeAt(0));
    _arm();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _workspace?.onForeground();
      case AppLifecycleState.paused:
        _workspace?.onBackground();
      default:
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notices?.cancel();
    _opened?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notice = _queue.firstOrNull;
    return Stack(
      children: [
        widget.child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: AnimatedSwitcher(
            duration: quick(context, 240),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, animation) => SlideTransition(
                position: Tween(begin: const Offset(0, -1.2), end: Offset.zero).animate(animation),
                child: child),
            child: notice == null
                ? const SizedBox(width: double.infinity)
                : _NoticeCard(
                    notice,
                    key: ValueKey('${notice.mission.id}-${notice.mission.version}'),
                    onOpen: () {
                      _open(notice.mission.id);
                      _dismiss();
                    },
                    onClose: _dismiss,
                  ),
          ),
        ),
      ],
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard(this.notice, {super.key, required this.onOpen, required this.onClose});

  final MissionNotice notice;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.ms, m = notice.mission;
    final (icon, title) = switch (notice.change) {
      MissionChange.assigned => (MsIcons.fresh, l.noticeAssigned),
      MissionChange.reassignedAway => (MsIcons.reassigned, l.noticeReassigned),
      MissionChange.cancelled => (MsIcons.cancelled, l.noticeCancelled),
      MissionChange.updated => (MsIcons.edit, l.noticeUpdated),
    };
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Semantics(
              liveRegion: true,
              child: Material(
                key: const Key('notice'),
                color: c.ink,
                elevation: 6,
                shape: const LuggageLabelBorder(cut: 22, hole: 0),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onOpen,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 6, 16),
                    child: Row(
                      children: [
                        Icon(icon, color: c.ground, size: 40),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title,
                                  style: context.text.titleMedium!.copyWith(color: c.ground)),
                              Text(context.tr(m.title),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.bodyMedium!.copyWith(color: c.ground)),
                              const SizedBox(height: 8),
                              CodeLabel(m.code, priority: m.priority, size: 13),
                            ],
                          ),
                        ),
                        // Above the navigator there is no overlay for a tooltip.
                        Semantics(
                          label: l.close,
                          child: IconButton(
                            style: IconButton.styleFrom(foregroundColor: c.ground),
                            onPressed: onClose,
                            icon: const Icon(MsIcons.close),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
