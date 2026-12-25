import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/luggage_label.dart';
import '../data/mission_store.dart';
import '../domain/mission.dart';

/// The mission to deal with now, on one large luggage label.
class MissionHero extends ConsumerWidget {
  const MissionHero(this.item, {super.key});

  final MissionItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.ms, m = item.mission;
    final (statusIcon, status) = statusLabel(l, m.status);
    final on = c.onMain;
    final marked = m.priority.index >= MissionPriority.high.index;
    final (band, onBand) = priorityColors(c, m.priority);
    return Semantics(
      button: true,
      child: LuggageLabel(
        color: c.main,
        band: marked ? band : null,
        bandWidth: MediaQuery.sizeOf(context).width < 360 ? 48 : 60,
        cut: 34,
        hole: 10,
        ring: marked ? onBand : c.accent,
        cord: c.ink,
        padding: const EdgeInsetsDirectional.fromSTEB(18, 20, 18, 18),
        onTap: () => context.push('/mission/${m.id}'),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(m.code, textDirection: TextDirection.ltr, style: codeStyle(18, color: on)),
                  if (marked) PriorityFlag(m.priority),
                ],
              ),
              const SizedBox(height: 16),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(window(m),
                    textDirection: TextDirection.ltr,
                    style: timeStyle(32, color: on, weight: FontWeight.w700)),
              ),
              if (m.isLate(ref.read(clockProvider)())) ...[
                const SizedBox(height: 8),
                IconTag(MsIcons.late, l.late, color: on),
              ],
              const SizedBox(height: 12),
              Text(context.tr(m.title),
                  textScaler: context.titleScaler,
                  style: context.text.headlineSmall!.copyWith(color: on)),
              const SizedBox(height: 4),
              Text(context.tr(m.place), style: context.text.titleMedium!.copyWith(color: on)),
              const SizedBox(height: 18),
              Perforation(color: on),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconTag(statusIcon, status, color: on),
                        if (item.needsDecision || item.unsent > 0) ...[
                          const SizedBox(height: 8),
                          LocalState(item, color: on),
                        ],
                      ],
                    ),
                  ),
                  Icon(MsIcons.forward, color: on, size: 28),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// High and urgent, with their sign and in words.
class PriorityFlag extends StatelessWidget {
  const PriorityFlag(this.priority, {super.key});

  final MissionPriority priority;

  @override
  Widget build(BuildContext context) {
    final c = context.ms;
    // On the main colour, red would lose its contrast.
    final urgent = priority == MissionPriority.urgent;
    final color = urgent ? c.onMain : c.accent, on = urgent ? c.main : c.onAccent;
    return DecoratedBox(
      decoration: ShapeDecoration(
          color: color, shape: const LuggageLabelBorder(cut: 8, hole: 0, corner: 3)),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 5, 11, 5),
        child: IconTag(priorityIcon(priority), priorityLabel(context.l, priority), color: on),
      ),
    );
  }
}

/// A short icon and label that never wraps badly in a row.
class IconTag extends StatelessWidget {
  const IconTag(this.icon, this.label, {super.key, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 23, color: color),
          const SizedBox(width: 8),
          Flexible(child: Text(label, style: context.text.labelMedium!.copyWith(color: color))),
        ],
      );
}

/// What the dispatcher does not know yet, or what waits for a decision.
class LocalState extends StatelessWidget {
  const LocalState(this.item, {super.key, required this.color});

  final MissionItem item;
  final Color color;

  @override
  Widget build(BuildContext context) => item.needsDecision
      ? IconTag(MsIcons.conflict, context.l.stateConflict, color: color)
      : IconTag(MsIcons.toSend, context.l.unsent(item.unsent), color: color);
}

/// One mission in a list, on its own label: the hour first, then what and where.
class MissionRowTile extends StatelessWidget {
  const MissionRowTile(this.item, {super.key});

  final MissionItem item;

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.ms, m = item.mission;
    final (statusIcon, status) = statusLabel(l, m.status);
    final closed = !m.status.isOpen;
    return Semantics(
      button: true,
      child: LuggageLabel(
        color: c.surface,
        outline: c.line,
        band: closed ? c.line : priorityColors(c, m.priority).$1,
        bandWidth: 36,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 15, 16, 16),
        onTap: () => context.push('/mission/${m.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [
                Text(window(m),
                    textDirection: TextDirection.ltr,
                    style: timeStyle(19, color: c.ink, weight: FontWeight.w700)),
                Text(m.code,
                    textDirection: TextDirection.ltr, style: codeStyle(14, color: c.inkSoft)),
              ],
            ),
            const SizedBox(height: 6),
            Text(context.tr(m.title), style: context.text.titleMedium),
            const SizedBox(height: 2),
            Text(context.tr(m.place), style: context.text.bodySmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (!closed && m.priority != MissionPriority.normal)
                  IconTag(priorityIcon(m.priority), priorityLabel(l, m.priority),
                      color: m.priority == MissionPriority.urgent ? c.dangerText : c.ink),
                IconTag(statusIcon, status, color: statusColor(c, m.status)),
                if (item.isNew && !closed) IconTag(MsIcons.fresh, l.newBadge, color: c.mainText),
                if (item.needsDecision || item.unsent > 0)
                  LocalState(item, color: item.needsDecision ? c.dangerText : c.inkSoft),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
