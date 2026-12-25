import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart' show Geolocator;
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/utils/labels.dart';

/// The live camera, replaceable in tests.
final cameraViewProvider = Provider<Widget Function(ValueChanged<String> onCode)>(
    (ref) => (onCode) => CameraView(onCode: onCode));

/// Reads QR codes while it is visible, and releases the camera otherwise.
class CameraView extends StatefulWidget {
  const CameraView({super.key, required this.onCode});

  final ValueChanged<String> onCode;

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> with WidgetsBindingObserver {
  final _controller = MobileScannerController(
    autoStart: false,
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.normal,
    detectionTimeoutMs: 300,
  );
  bool _visible = false;
  bool _foreground = true;
  Future<void> _last = Future.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Off for hidden tabs and for screens covered by another one.
    final visible = TickerMode.of(context);
    if (visible != _visible) {
      _visible = visible;
      _apply();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // "inactive" also happens while the permission question is on screen.
    final foreground = switch (state) {
      AppLifecycleState.resumed => true,
      AppLifecycleState.paused || AppLifecycleState.hidden => false,
      _ => _foreground,
    };
    if (foreground == _foreground) return;
    _foreground = foreground;
    _apply();
  }

  void _apply() {
    final on = _visible && _foreground;
    _last = _last.then((_) async {
      if (!mounted) return;
      try {
        on ? await _controller.start() : await _controller.stop();
      } catch (_) {
        // Shown through the controller's state.
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_last.whenComplete(_controller.dispose));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.ms;
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: (capture) {
            final code = capture.barcodes.firstOrNull?.rawValue;
            if (code != null) widget.onCode(code);
          },
          errorBuilder: (context, error, _) {
            final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
            return ColoredBox(
              color: c.ink,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(MsIcons.cameraOff, size: 60, color: c.ground),
                      const SizedBox(height: 14),
                      Text(denied ? l.cameraDeniedTitle : l.cameraErrorTitle,
                          textAlign: TextAlign.center,
                          style: context.text.titleLarge!.copyWith(color: c.ground)),
                      const SizedBox(height: 6),
                      Text(denied ? l.cameraDeniedBody : l.cameraErrorBody,
                          textAlign: TextAlign.center,
                          style: context.text.bodyMedium!.copyWith(color: c.ground)),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                            foregroundColor: c.ground,
                            side: BorderSide(color: c.ground, width: 2),
                            iconColor: c.ground),
                        onPressed: denied ? Geolocator.openAppSettings : _apply,
                        child: Text(denied ? l.openSettings : l.tryAgain),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        PositionedDirectional(
          end: 12,
          top: 12,
          child: ValueListenableBuilder(
            valueListenable: _controller,
            builder: (context, state, _) =>
                state.torchState == TorchState.unavailable || !state.isRunning
                    ? const SizedBox.shrink()
                    : IconButton.filled(
                        tooltip: l.torch,
                        style: IconButton.styleFrom(
                            backgroundColor: c.ink,
                            foregroundColor: c.ground,
                            fixedSize: const Size(60, 60)),
                        onPressed: _controller.toggleTorch,
                        icon: Icon(
                            state.torchState == TorchState.on ? MsIcons.torchOn : MsIcons.torchOff),
                      ),
          ),
        ),
      ],
    );
  }
}
