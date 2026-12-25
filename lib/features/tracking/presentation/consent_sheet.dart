import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/workspace.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/common.dart';
import '../data/position_source.dart';
import '../data/tracking_controller.dart';

/// Explains the tracking before the system asks for the permission. Closing the
/// sheet counts as "not now": nothing is recorded and the question comes back.
Future<void> askTrackingConsent(BuildContext context, WidgetRef ref) async {
  final agreed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const IconChip(MsIcons.position, size: 56),
                const SizedBox(width: 16),
                Expanded(
                    child: Text(context.l.trackingAskTitle, style: context.text.headlineSmall)),
              ],
            ),
            const SizedBox(height: 16),
            Text(context.l.trackingAskBody, style: context.text.bodyLarge),
            const SizedBox(height: 22),
            FilledButton(
              key: const Key('tracking-yes'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l.trackingYes),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              key: const Key('tracking-no'),
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l.trackingNo),
            ),
          ],
        ),
      ),
    ),
  );
  if (agreed != null) await applyTrackingConsent(ref, agreed: agreed);
}

Future<void> applyTrackingConsent(WidgetRef ref, {required bool agreed}) async {
  final workspace = await ref.read(workspaceProvider.future);
  final source = ref.read(positionSourceProvider);
  if (agreed && await source.access() == LocationAccess.denied) await source.request();
  await TrackingController.setConsent(workspace.store, agreed: agreed);
  workspace.tracking.recheck();
}
