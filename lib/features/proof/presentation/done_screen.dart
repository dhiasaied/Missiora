import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/luggage_label.dart';

/// The label gets its stamp. Says plainly whether the server knows already.
class DoneScreen extends ConsumerStatefulWidget {
  const DoneScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<DoneScreen> createState() => _DoneScreenState();
}

class _DoneScreenState extends ConsumerState<DoneScreen> with SingleTickerProviderStateMixin {
  late final _stamp = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.calm) {
      _stamp.value = 1;
    } else if (_stamp.isDismissed) {
      Future<void>.delayed(const Duration(milliseconds: 260), () {
        if (mounted) _stamp.forward();
      });
    }
  }

  @override
  void dispose() {
    _stamp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.ms;
    final item = ref.watch(missionProvider(widget.id)).valueOrNull;
    final sent = item != null && item.unsent == 0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
        value: statusBarOn(c.main),
        child: Scaffold(
          backgroundColor: c.main,
          body: SafeArea(
            child: PageWidth(
              max: 520,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _StampedLabel(
                                animation: _stamp,
                                stamp: l.doneStamp,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item?.mission.code ?? '',
                                        textDirection: TextDirection.ltr,
                                        style: codeStyle(26, color: c.ink)),
                                    const SizedBox(height: 10),
                                    Text(item == null ? '' : context.tr(item.mission.title),
                                        style: context.text.titleLarge),
                                    const SizedBox(height: 4),
                                    Text(item == null ? '' : context.tr(item.mission.place),
                                        style: context.text.bodyMedium!.copyWith(color: c.inkSoft)),
                                    const SizedBox(height: 96),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 34),
                              Semantics(
                                header: true,
                                child: Text(l.doneTitle,
                                    style: context.text.displaySmall!.copyWith(color: c.onMain)),
                              ),
                              const SizedBox(height: 10),
                              Semantics(
                                liveRegion: true,
                                child: IconLine(
                                  sent ? MsIcons.synced : MsIcons.onPhone,
                                  sent ? l.doneSent : l.doneSaved,
                                  color: c.onMain,
                                  size: 26,
                                  style: context.text.titleMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('done-next'),
                      style: FilledButton.styleFrom(
                          backgroundColor: c.accent,
                          foregroundColor: c.onAccent,
                          iconColor: c.onAccent),
                      onPressed: () => context.go('/missions'),
                      child: Text(l.doneNext),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ));
  }
}

class _StampedLabel extends StatelessWidget {
  const _StampedLabel({required this.animation, required this.stamp, required this.child});

  final Animation<double> animation;
  final String stamp;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.ms;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Stack(
      children: [
        LuggageLabel(
          color: c.surface,
          bandWidth: 64,
          cut: 36,
          hole: 11,
          ring: c.accent,
          cord: c.accent,
          padding: const EdgeInsetsDirectional.fromSTEB(4, 28, 22, 22),
          child: SizedBox(width: double.infinity, child: child),
        ),
        PositionedDirectional(
          end: 24,
          bottom: 22,
          child: AnimatedBuilder(
            animation: animation,
            builder: (context, child) {
              final t = Curves.easeInCubic.transform(animation.value);
              return Opacity(
                opacity: min(1, t * 1.6),
                child: Transform.rotate(
                  angle: (rtl ? 1 : -1) * (0.13 + (1 - t) * 0.2),
                  child: Transform.scale(scale: 1 + (1 - t) * 1.1, child: child),
                ),
              );
            },
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: BeveledRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: c.success, width: 5),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(MsIcons.completed, size: 40, color: c.success),
                    const SizedBox(width: 10),
                    Text(stamp, style: context.text.displaySmall!.copyWith(color: c.success)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
