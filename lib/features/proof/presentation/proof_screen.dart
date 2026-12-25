import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/providers.dart';
import '../../../app/workspace.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/common.dart';
import '../../tracking/data/position_source.dart';
import '../data/photo_source.dart';
import '../domain/proof.dart';
import 'signature_pad.dart';

class ProofScreen extends ConsumerStatefulWidget {
  const ProofScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<ProofScreen> createState() => _ProofScreenState();
}

class _ProofScreenState extends ConsumerState<ProofScreen> {
  final _signature = SignatureController();
  final _name = TextEditingController();
  Uint8List? _photo;
  bool _photoFailed = false;
  bool _locating = true;
  LocationAccess? _access;
  Fix? _fix;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _signature.addListener(_refresh);
    _name.addListener(_refresh);
    unawaited(_locate());
    unawaited(ref.read(photoSourceProvider).recover().then((p) {
      if (p != null && mounted) setState(() => _photo ??= p);
    }));
  }

  @override
  void dispose() {
    _signature.dispose();
    _name.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  Future<void> _locate({bool ask = false}) async {
    final source = ref.read(positionSourceProvider);
    if (!_locating) setState(() => _locating = true);
    var access = await source.access();
    if (ask && access != LocationAccess.granted) {
      access = await source.request();
      if (access != LocationAccess.granted) await source.openSettings(access);
    }
    final fix = access == LocationAccess.granted ? await source.current() : null;
    if (mounted) {
      setState(() {
        _locating = false;
        _access = access;
        _fix = fix ?? _fix;
      });
    }
  }

  Future<void> _takePhoto() async {
    try {
      final photo = await ref.read(photoSourceProvider).take();
      if (mounted) {
        setState(() {
          _photo = photo ?? _photo;
          _photoFailed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _photoFailed = true);
    }
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    final signature = await _signature.toPng();
    final workspace = await ref.read(workspaceProvider.future);
    final saved = await workspace.completeWithProof(Proof(
      id: const Uuid().v4(),
      missionId: widget.id,
      photo: _photo!,
      signature: signature,
      signedBy: _name.text.trim(),
      capturedAt: ref.read(clockProvider)(),
      latitude: _fix?.latitude,
      longitude: _fix?.longitude,
      accuracy: _fix?.accuracy,
    ));
    if (!mounted) return;
    unawaited(HapticFeedback.heavyImpact());
    saved ? context.go('/done/${widget.id}') : context.go('/mission/${widget.id}');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.ms;
    final missing = [
      if (_photo == null) l.proofPhoto,
      if (!_signature.isSigned) l.proofSignature,
      if (_name.text.trim().isEmpty) l.proofSignedBy,
    ];
    final now = ref.read(clockProvider)();

    Widget title(IconData icon, String text, bool done) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: SectionTitle(text, icon: icon, done: done),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.proofTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: PageWidth(
          child: Column(
            children: [
              Sheet(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    title(MsIcons.camera, l.proofPhoto, _photo != null),
                    if (_photo != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(radius),
                        child: Image.memory(_photo!,
                            height: 220,
                            fit: BoxFit.cover,
                            cacheWidth: 1000,
                            semanticLabel: l.proofPhoto),
                      ),
                      const SizedBox(height: 12),
                    ],
                    OutlinedButton.icon(
                      key: const Key('take-photo'),
                      onPressed: _takePhoto,
                      icon: const Icon(MsIcons.camera),
                      label: Text(_photo == null ? l.proofTakePhoto : l.proofRetake),
                    ),
                    if (_photoFailed) ...[
                      const SizedBox(height: 12),
                      IconLine(MsIcons.alert, l.proofPhotoFailed, color: c.dangerText),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Sheet(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    title(MsIcons.signature, l.proofSignature, _signature.isSigned),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.ground,
                        border: Border.all(color: c.inkSoft, width: 2),
                        borderRadius: BorderRadius.circular(radius),
                      ),
                      child: SignaturePad(
                        key: const Key('signature'),
                        controller: _signature,
                        ink: c.ink,
                        hint: Text(l.proofSignHere,
                            style: context.text.titleMedium!.copyWith(color: c.inkSoft)),
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: _signature.isEmpty ? null : _signature.clear,
                        child: Text(l.proofClear),
                      ),
                    ),
                    TextField(
                      key: const Key('signed-by'),
                      controller: _name,
                      maxLength: 80,
                      textCapitalization: TextCapitalization.words,
                      style: context.text.titleMedium,
                      decoration: InputDecoration(labelText: l.proofSignedBy, counterText: ''),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Sheet(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    title(MsIcons.position, l.proofPlaceTime, _fix != null),
                    IconLine(MsIcons.clock, dayAndClock(context, now),
                        style: context.text.bodyLarge),
                    const SizedBox(height: 10),
                    IconLine(
                      _fix == null && !_locating ? MsIcons.positionOff : MsIcons.position,
                      switch (_fix) {
                        final fix? => l.proofPosition(ltr(fix.latitude.toStringAsFixed(5)),
                            ltr(fix.longitude.toStringAsFixed(5)), '${fix.accuracy.round()}'),
                        _ => _locating ? l.proofLocating : l.proofNoPosition,
                      },
                      style: context.text.bodyLarge,
                    ),
                    if (_fix == null && !_locating) ...[
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => _locate(ask: true),
                        child: Text(
                            _access == LocationAccess.granted ? l.tryAgain : l.proofAllowPosition),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ActionBar(
          child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (missing.isNotEmpty) ...[
            Text(l.proofMissing(missing.join(context.language == 'ar' ? '، ' : ', ')),
                style: context.text.bodySmall, textAlign: TextAlign.center),
            const SizedBox(height: 10),
          ],
          BusyButton(
            key: const Key('proof-submit'),
            label: l.proofSubmit,
            icon: MsIcons.stamp,
            busy: _busy,
            onPressed: missing.isEmpty ? _submit : null,
          ),
        ],
      )),
    );
  }
}
