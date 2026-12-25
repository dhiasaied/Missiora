import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/workspace.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/luggage_label.dart';
import '../data/scan_service.dart';
import 'camera_view.dart';

/// Scans for one mission, or for any mission when opened from the tab bar.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key, this.missionId});

  final String? missionId;

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  ScanFeedback? _feedback;
  String? _lastCode;
  DateTime _lastAt = DateTime(0);
  bool _busy = false;
  Timer? _leave;

  @override
  void dispose() {
    _leave?.cancel();
    super.dispose();
  }

  Future<void> _onCode(String code) async {
    // The camera reports the same label several times a second.
    final now = DateTime.now();
    if (_busy || (code == _lastCode && now.difference(_lastAt) < const Duration(seconds: 3))) {
      return;
    }
    _busy = true;
    _lastCode = code;
    _lastAt = now;
    try {
      final workspace = await ref.read(workspaceProvider.future);
      final items = await ref.read(missionsProvider.future);
      final feedback = await ScanService(
        missions: [for (final i in items) i.mission],
        act: workspace.act,
      ).submit(code, missionId: widget.missionId);
      unawaited(feedback.isGood ? HapticFeedback.mediumImpact() : HapticFeedback.vibrate());
      if (!mounted) return;
      setState(() => _feedback = feedback);
      if (feedback is ScanSaved && feedback.allDone && widget.missionId != null) {
        _leave = Timer(const Duration(milliseconds: 900), () {
          if (mounted && context.canPop()) context.pop();
        });
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _typeCode() async {
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _CodeSheet(),
    );
    if (code != null && code.trim().isNotEmpty) {
      _lastCode = null;
      await _onCode(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.ms;
    final mission = widget.missionId == null
        ? null
        : ref.watch(missionProvider(widget.missionId!)).valueOrNull?.mission;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: widget.missionId == null ? 20 : null,
        title: Text(mission == null
            ? l.scanTitle
            : l.scannedOf('${mission.scannedCount}', '${mission.targets.length}')),
      ),
      body: PageWidth(
        max: 760,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (mission != null && mission.targets.length > 1) ...[
                EyeletTrack(
                    done: mission.scannedCount,
                    total: mission.targets.length,
                    color: c.success,
                    rest: c.inkSoft),
                const SizedBox(height: 12),
              ],
              Expanded(
                child: ClipPath(
                  clipper: const ShapeBorderClipper(
                      shape: BeveledRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(24)))),
                  child: ColoredBox(
                    color: c.ink,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ref.watch(cameraViewProvider)(_onCode),
                        IgnorePointer(
                          child: TweenAnimationBuilder(
                            duration: quick(context),
                            tween: ColorTween(
                              end: switch (_feedback) {
                                null || ScanRepeated() => c.accent,
                                ScanSaved() => const Color(0xFF7BE08F),
                                _ => const Color(0xFFFF8A7A),
                              },
                            ),
                            builder: (_, color, __) =>
                                CustomPaint(painter: _FramePainter(color ?? c.accent)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _FeedbackPanel(_feedback),
              const SizedBox(height: 14),
              SafeArea(
                top: false,
                child: OutlinedButton.icon(
                  key: const Key('type-code'),
                  onPressed: _typeCode,
                  icon: const Icon(MsIcons.keyboard),
                  label: Text(l.typeCode),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel(this.feedback);

  final ScanFeedback? feedback;

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.ms;
    final (IconData icon, String text, Color? color) = switch (feedback) {
      null => (MsIcons.scan, '${l.scanHint} ${l.scanOfflineOk}', null),
      ScanSaved(:final target, :final allDone) => (
          MsIcons.completed,
          [l.scanOk(context.tr(target.label)), if (allDone) l.scanAllDone].join('\n'),
          c.success
        ),
      ScanRepeated(:final target) => (
          MsIcons.info,
          l.scanAlready(context.tr(target.label)),
          c.mainText
        ),
      ScanElsewhere(:final mission) => (
          MsIcons.alert,
          l.scanOther(ltr(mission.code)),
          c.dangerText
        ),
      ScanTooEarly(:final mission) => (
          MsIcons.alert,
          l.scanStartFirst(ltr(mission.code)),
          c.dangerText
        ),
      ScanRefused() => (MsIcons.alert, l.scanUnknown, c.dangerText),
    };
    // A full block of colour is seen from the corner of the eye; the sign and
    // the words say the same.
    return Semantics(
      liveRegion: true,
      child: AnimatedSwitcher(
        duration: quick(context, 160),
        child: Material(
          key: ValueKey(text),
          color: color ?? c.surface,
          shape: LuggageLabelBorder(
            cut: 18,
            hole: 0,
            side: color == null ? BorderSide(color: c.line, width: 1.5) : BorderSide.none,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: IconLine(icon, text,
                  color: color == null ? null : c.surface,
                  size: 32,
                  style: context.text.titleMedium),
            ),
          ),
        ),
      ),
    );
  }
}

class _CodeSheet extends StatefulWidget {
  const _CodeSheet();

  @override
  State<_CodeSheet> createState() => _CodeSheetState();
}

class _CodeSheetState extends State<_CodeSheet> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.l.typeCode, style: context.text.headlineSmall),
              const SizedBox(height: 14),
              TextField(
                key: const Key('code-field'),
                controller: _code,
                autofocus: true,
                autocorrect: false,
                enableSuggestions: false,
                textDirection: TextDirection.ltr,
                textCapitalization: TextCapitalization.characters,
                style: codeStyle(20, color: context.ms.ink),
                decoration: InputDecoration(labelText: context.l.codeField),
                onSubmitted: (v) => Navigator.pop(context, v),
              ),
              const SizedBox(height: 14),
              FilledButton(
                key: const Key('check-code'),
                onPressed: () => Navigator.pop(context, _code.text),
                child: Text(context.l.checkCode),
              ),
            ],
          ),
        ),
      );
}

/// The window of the scanner: an upright label cut out of a shade, with its
/// corners marked.
class _FramePainter extends CustomPainter {
  const _FramePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.shortestSide * 0.7, h = min(w * 1.12, size.height * 0.9);
    final r = Rect.fromCenter(center: size.center(Offset.zero), width: w, height: h);
    final cut = w * 0.16, arm = w * 0.13;
    final window = Path()
      ..addPolygon([
        r.topLeft + Offset(cut, 0),
        r.topRight - Offset(cut, 0),
        r.topRight + Offset(0, cut),
        r.bottomRight,
        r.bottomLeft,
        r.topLeft + Offset(0, cut),
      ], true);
    canvas.drawPath(
        Path.combine(PathOperation.difference, Path()..addRect(Offset.zero & size), window),
        Paint()..color = const Color(0x8C0C1213));
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeJoin = StrokeJoin.miter;
    for (final side in [-1.0, 1.0]) {
      final x = r.center.dx + side * w / 2;
      canvas
        ..drawPath(
            Path()
              ..moveTo(x - side * (cut + arm), r.top)
              ..lineTo(x - side * cut, r.top)
              ..lineTo(x, r.top + cut)
              ..lineTo(x, r.top + cut + arm),
            line)
        ..drawPath(
            Path()
              ..moveTo(x - side * arm * 1.6, r.bottom)
              ..lineTo(x, r.bottom)
              ..lineTo(x, r.bottom - arm * 1.6),
            line);
    }
    // The eyelet sits on the upper edge, out of the way of the code.
    canvas.drawCircle(Offset(r.center.dx, r.top), 9, line);
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.color != color;
}
