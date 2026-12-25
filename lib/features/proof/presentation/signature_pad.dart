import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Strokes of a signature, stored in fractions of the pad so that a rotation
/// does not distort them.
class SignatureController extends ChangeNotifier {
  final List<List<Offset>> _strokes = [];

  /// A dot or a slip of the finger is not a signature.
  bool get isSigned => _strokes.fold<int>(0, (n, s) => n + s.length) >= 12;
  bool get isEmpty => _strokes.isEmpty;

  void begin(Offset p) {
    _strokes.add([p]);
    notifyListeners();
  }

  void extend(Offset p) {
    if (_strokes.isEmpty) return;
    _strokes.last.add(p);
    notifyListeners();
  }

  void clear() {
    _strokes.clear();
    notifyListeners();
  }

  void draw(Canvas canvas, Size size, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width / 110
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Offset at(Offset p) => Offset(p.dx * size.width, p.dy * size.height);
    for (final stroke in _strokes) {
      final first = at(stroke.first);
      final path = Path()..moveTo(first.dx, first.dy);
      for (var i = 1; i < stroke.length; i++) {
        final a = at(stroke[i - 1]), b = at(stroke[i]);
        final mid = (a + b) / 2;
        path.quadraticBezierTo(a.dx, a.dy, mid.dx, mid.dy);
      }
      final last = at(stroke.last);
      path.lineTo(last.dx, last.dy);
      canvas.drawPath(path, paint);
    }
  }

  /// Dark ink on white, whatever the theme.
  Future<Uint8List> toPng() async {
    const size = Size(900, 390);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawRect(Offset.zero & size, Paint()..color = const Color(0xFFFFFFFF));
    draw(canvas, size, const Color(0xFF101418));
    final picture = recorder.endRecording();
    final image = await picture.toImage(size.width.toInt(), size.height.toInt());
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    return data!.buffer.asUint8List();
  }
}

class SignaturePad extends StatelessWidget {
  const SignaturePad({super.key, required this.controller, required this.ink, required this.hint});

  final SignatureController controller;
  final Color ink;
  final Widget hint;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 900 / 390,
        child: LayoutBuilder(builder: (context, box) {
          Offset unit(Offset p) => Offset((p.dx / box.maxWidth).clamp(0, 1).toDouble(),
              (p.dy / box.maxHeight).clamp(0, 1).toDouble());
          // An eager recognizer: signing must not scroll the page.
          return RawGestureDetector(
            behavior: HitTestBehavior.opaque,
            gestures: {
              _SignatureRecognizer: GestureRecognizerFactoryWithHandlers<_SignatureRecognizer>(
                _SignatureRecognizer.new,
                (r) => r
                  ..onDown = ((d) => controller.begin(unit(d.localPosition)))
                  ..onUpdate = ((d) => controller.extend(unit(d.localPosition))),
              ),
            },
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => CustomPaint(
                foregroundPainter: _InkPainter(controller, ink),
                child: Center(child: controller.isEmpty ? hint : null),
              ),
            ),
          );
        }),
      );
}

class _SignatureRecognizer extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter(this.controller, this.color) : super(repaint: controller);

  final SignatureController controller;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => controller.draw(canvas, size, color);

  @override
  bool shouldRepaint(_InkPainter old) => old.color != color;
}
