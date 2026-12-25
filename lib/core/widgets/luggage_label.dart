import 'package:flutter/material.dart';

import '../../features/missions/domain/mission.dart';
import '../theme/app_theme.dart';
import '../theme/ms_icons.dart';
import '../theme/palette.dart';

/// Outline of a luggage label: cut corners and an eyelet on the start side.
/// Follows the reading direction by itself.
@immutable
class LuggageLabelBorder extends OutlinedBorder {
  const LuggageLabelBorder({
    super.side,
    this.cut = 10,
    this.hole = 3.5,
    this.corner = 6,
    this.holeAt,
    this.bothCuts = true,
  });

  final double cut;

  /// Radius of the eyelet, 0 for none.
  final double hole;
  final double corner;

  /// Distance from the start edge to the middle of the eyelet.
  final double? holeAt;

  /// False cuts the upper corner only, for cards that hold long content.
  final bool bothCuts;

  double get eyelet => holeAt ?? hole * 2.9;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect.deflate(side.strokeInset), textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect, textDirection);

  Path _path(Rect rect, TextDirection? direction) {
    final w = rect.width, h = rect.height;
    final c = cut.clamp(0.0, h / 2);
    final r = Radius.circular(corner);
    var path = Path()
      ..moveTo(c, 0)
      ..lineTo(w - corner, 0)
      ..arcToPoint(Offset(w, corner), radius: r)
      ..lineTo(w, h - corner)
      ..arcToPoint(Offset(w - corner, h), radius: r);
    if (bothCuts) {
      path
        ..lineTo(c, h)
        ..lineTo(0, h - c);
    } else {
      path
        ..lineTo(corner, h)
        ..arcToPoint(Offset(0, h - corner), radius: r);
    }
    path
      ..lineTo(0, c)
      ..close();
    if (hole > 0) {
      path = Path.combine(PathOperation.difference, path,
          Path()..addOval(Rect.fromCircle(center: Offset(eyelet, h / 2), radius: hole)));
    }
    if (direction == TextDirection.rtl) {
      path = path.transform((Matrix4.identity()
            ..translate(w)
            ..scale(-1.0, 1.0))
          .storage);
    }
    return path.shift(rect.topLeft);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(_path(rect.deflate(side.width / 2), textDirection), side.toPaint());
  }

  @override
  LuggageLabelBorder copyWith({BorderSide? side}) => LuggageLabelBorder(
      side: side ?? this.side,
      cut: cut,
      hole: hole,
      corner: corner,
      holeAt: holeAt,
      bothCuts: bothCuts);

  @override
  ShapeBorder scale(double t) => LuggageLabelBorder(
      side: side.scale(t),
      cut: cut * t,
      hole: hole * t,
      corner: corner * t,
      holeAt: holeAt == null ? null : holeAt! * t,
      bothCuts: bothCuts);

  @override
  bool operator ==(Object other) =>
      other is LuggageLabelBorder &&
      other.side == side &&
      other.cut == cut &&
      other.hole == hole &&
      other.corner == corner &&
      other.holeAt == holeAt &&
      other.bothCuts == bothCuts;

  @override
  int get hashCode => Object.hash(side, cut, hole, corner, holeAt, bothCuts);
}

/// A complete label: the shape, a coloured band at the eyelet, a metal ring
/// and, for the most important one on a screen, the cord it hangs on.
class LuggageLabel extends StatelessWidget {
  const LuggageLabel({
    super.key,
    required this.color,
    required this.child,
    this.onTap,
    this.band,
    this.bandWidth = 48,
    this.cut = 20,
    this.hole = 7,
    this.ring,
    this.cord,
    this.outline,
    this.padding = const EdgeInsets.all(16),
  });

  final Color color;
  final Widget child;
  final VoidCallback? onTap;

  /// Colour of the part around the eyelet. The same information is always
  /// written or drawn somewhere on the label as well.
  final Color? band;
  final double bandWidth;
  final double cut;
  final double hole;
  final Color? ring;
  final Color? cord;
  final Color? outline;

  /// Around the content, after the band.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return CustomPaint(
      foregroundPainter:
          _EyeletPainter(at: bandWidth / 2, radius: hole, ring: ring, cord: cord, rtl: rtl),
      child: Material(
        color: color,
        shape: LuggageLabelBorder(
          cut: cut,
          hole: hole,
          holeAt: bandWidth / 2,
          side: outline == null ? BorderSide.none : BorderSide(color: outline!, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: CustomPaint(
            painter: band == null ? null : _BandPainter(band!, color, bandWidth, rtl: rtl),
            child: Padding(
              padding: EdgeInsetsDirectional.only(start: bandWidth).add(padding),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _BandPainter extends CustomPainter {
  const _BandPainter(this.color, this.paper, this.width, {required this.rtl});

  final Color color;
  final Color paper;
  final double width;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final x = rtl ? size.width - width : width;
    canvas.drawRect(
        Rect.fromLTRB(rtl ? x : 0, 0, rtl ? size.width : x, size.height), Paint()..color = color);
    // The tear-off line.
    final notch = Paint()..color = paper;
    for (var y = 6.0; y < size.height; y += 12) {
      canvas.drawCircle(Offset(x, y), 2.6, notch);
    }
  }

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.color != color || old.paper != paper || old.width != width || old.rtl != rtl;
}

class _EyeletPainter extends CustomPainter {
  const _EyeletPainter(
      {required this.at, required this.radius, required this.rtl, this.ring, this.cord});

  final double at;
  final double radius;
  final Color? ring;
  final Color? cord;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final sign = rtl ? -1.0 : 1.0;
    final centre = Offset(rtl ? size.width - at : at, size.height / 2);
    if (ring != null) {
      canvas.drawCircle(
          centre,
          radius + 1.5,
          Paint()
            ..color = ring!
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4);
    }
    if (cord != null) {
      // Leaves the label at 45 degrees, like every cut in the design.
      final reach = at + 16;
      canvas.drawPath(
          Path()
            ..moveTo(centre.dx, centre.dy)
            ..lineTo(centre.dx - sign * reach, centre.dy - reach),
          Paint()
            ..color = cord!
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 4);
    }
  }

  @override
  bool shouldRepaint(_EyeletPainter old) =>
      old.at != at ||
      old.radius != radius ||
      old.ring != ring ||
      old.cord != cord ||
      old.rtl != rtl;
}

/// A label hanging upright, as in the icons, with a drawing on it.
class HangingLabel extends StatelessWidget {
  const HangingLabel(this.icon, {super.key, this.width = 124, this.cordLength = 28});

  final IconData icon;
  final double width;
  final double cordLength;

  @override
  Widget build(BuildContext context) {
    final c = context.ms;
    return ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.only(top: cordLength),
        child: CustomPaint(
          painter: _HangingPainter(c.main, c.accent, c.ink, cordLength),
          child: SizedBox(
            width: width,
            height: width * 1.18,
            child: Padding(
              padding: EdgeInsets.only(top: width * 0.3),
              child: Center(child: Icon(icon, size: width * 0.5, color: c.onMain)),
            ),
          ),
        ),
      ),
    );
  }
}

class _HangingPainter extends CustomPainter {
  const _HangingPainter(this.color, this.ring, this.cord, this.cordLength);

  final Color color;
  final Color ring;
  final Color cord;
  final double cordLength;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, cut = w * 0.27;
    final eye = Offset(w / 2, w * 0.2), r = w * 0.07;
    final shape = Path()
      ..addPolygon([
        Offset(cut, 0),
        Offset(w - cut, 0),
        Offset(w, cut),
        Offset(w, h),
        Offset(0, h),
        Offset(0, cut),
      ], true);
    canvas
      ..drawPath(
          Path.combine(PathOperation.difference, shape,
              Path()..addOval(Rect.fromCircle(center: eye, radius: r))),
          Paint()..color = color)
      ..drawCircle(
          eye,
          r + 1.5,
          Paint()
            ..color = ring
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4)
      ..drawLine(
          eye,
          Offset(w / 2, -cordLength),
          Paint()
            ..color = cord
            ..strokeWidth = 4);
  }

  @override
  bool shouldRepaint(_HangingPainter old) =>
      old.color != color || old.ring != ring || old.cord != cord || old.cordLength != cordLength;
}

/// Eyelets on a line, one per step. Always beside the same fact in words.
class EyeletTrack extends StatelessWidget {
  const EyeletTrack(
      {super.key,
      required this.done,
      required this.total,
      required this.color,
      required this.rest});

  final int done;
  final int total;
  final Color color;
  final Color rest;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: const Size(double.infinity, 22),
          painter: _TrackPainter(done, total, color, rest,
              rtl: Directionality.of(context) == TextDirection.rtl),
        ),
      );
}

class _TrackPainter extends CustomPainter {
  const _TrackPainter(this.done, this.total, this.color, this.rest, {required this.rtl});

  final int done;
  final int total;
  final Color color;
  final Color rest;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (total < 1) return;
    const r = 8.0;
    final y = size.height / 2;
    final step = total == 1 ? 0.0 : (size.width - 2 * r - 4) / (total - 1);
    double x(int i) => rtl ? size.width - r - 2 - i * step : r + 2 + i * step;
    for (var i = 0; i < total; i++) {
      final reached = i < done;
      if (i > 0) {
        final sign = rtl ? -1 : 1;
        canvas.drawLine(
            Offset(x(i - 1) + sign * (r + 5), y),
            Offset(x(i) - sign * (r + 5), y),
            Paint()
              ..color = reached ? color : rest
              ..strokeWidth = reached ? 4 : 2);
      }
      canvas.drawCircle(
          Offset(x(i), y),
          reached ? r : r - 1.5,
          Paint()
            ..color = reached ? color : rest
            ..style = reached ? PaintingStyle.fill : PaintingStyle.stroke
            ..strokeWidth = 3);
    }
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.done != done ||
      old.total != total ||
      old.color != color ||
      old.rest != rest ||
      old.rtl != rtl;
}

IconData priorityIcon(MissionPriority p) => switch (p) {
      MissionPriority.low => MsIcons.priorityLow,
      MissionPriority.normal => MsIcons.priorityNormal,
      MissionPriority.high => MsIcons.priorityHigh,
      MissionPriority.urgent => MsIcons.priorityUrgent,
    };

/// Background and foreground of a priority.
(Color, Color) priorityColors(MsColors c, MissionPriority p) => switch (p) {
      MissionPriority.urgent => (c.danger, c.onDanger),
      MissionPriority.high => (c.accent, c.onAccent),
      _ => (c.main, c.onMain),
    };

/// The mission code, written on a small label coloured by priority. High and
/// urgent also carry their sign.
class CodeLabel extends StatelessWidget {
  const CodeLabel(this.code,
      {super.key, this.priority = MissionPriority.normal, this.size = 15, this.muted = false});

  final String code;
  final MissionPriority priority;
  final double size;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.ms;
    final (background, foreground) = muted ? (c.line, c.ink) : priorityColors(c, priority);
    final marked = !muted && priority.index >= MissionPriority.high.index;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: background,
        shape: LuggageLabelBorder(cut: size * 0.6, hole: size * 0.2, corner: 3),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(size * 1.35, size * 0.4, size * 0.7, size * 0.4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Codes keep their order in Arabic.
            Text(code, textDirection: TextDirection.ltr, style: codeStyle(size, color: foreground)),
            if (marked) ...[
              SizedBox(width: size * 0.4),
              Icon(priorityIcon(priority), size: size * 1.35, color: foreground),
            ],
          ],
        ),
      ),
    );
  }
}
