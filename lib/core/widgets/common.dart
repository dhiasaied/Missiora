import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/ms_icons.dart';
import 'luggage_label.dart';

/// Keeps text at a comfortable width on tablets.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child, this.max = 680});

  final Widget child;
  final double max;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: max), child: child),
      );
}

/// What to show when there is nothing, or when something failed.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                HangingLabel(icon),
                const SizedBox(height: 26),
                Text(title, style: context.text.headlineSmall, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(message,
                    style: context.text.bodyLarge!.copyWith(color: context.ms.inkSoft),
                    textAlign: TextAlign.center),
                if (onAction != null) ...[
                  const SizedBox(height: 24),
                  FilledButton(onPressed: onAction, child: Text(actionLabel!)),
                ],
              ],
            ),
          ),
        ),
      );
}

/// An icon and a line of text that wrap together.
class IconLine extends StatelessWidget {
  const IconLine(this.icon, this.text, {super.key, this.color, this.style, this.size = 22});

  final IconData icon;
  final String text;
  final Color? color;
  final TextStyle? style;
  final double size;

  @override
  Widget build(BuildContext context) {
    final base = style ?? context.text.bodyMedium!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: size, color: color ?? context.ms.inkSoft),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: color == null ? base : base.copyWith(color: color))),
      ],
    );
  }
}

/// A card with one cut corner, used for grouped content.
class Sheet extends StatelessWidget {
  const Sheet(
      {super.key, required this.child, this.padding = const EdgeInsets.all(20), this.color});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) => Material(
        color: color ?? context.ms.surface,
        shape: LuggageLabelBorder(
          cut: 18,
          hole: 0,
          bothCuts: false,
          side: BorderSide(color: color ?? context.ms.line, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      );
}

/// The perforation between two parts of a ticket.
class Perforation extends StatelessWidget {
  const Perforation({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: const Size(double.infinity, 2),
        painter: _PerforationPainter(color ?? context.ms.line),
      );
}

class _PerforationPainter extends CustomPainter {
  const _PerforationPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    for (var x = 0.0; x < size.width; x += 10) {
      canvas.drawLine(Offset(x, 1), Offset(x + 5, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_PerforationPainter old) => old.color != color;
}

class BusyButton extends StatelessWidget {
  const BusyButton(
      {super.key, required this.label, required this.busy, required this.onPressed, this.icon});

  final String label;
  final bool busy;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: busy ? null : onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (busy)
                const SizedBox.square(
                    dimension: 26, child: CircularProgressIndicator(strokeWidth: 4))
              else if (icon != null)
                Icon(icon, size: 28),
              if (busy || icon != null) const SizedBox(width: 12),
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          ),
        ),
      );
}

/// The bar that holds the one main action, within reach of the thumb.
class ActionBar extends StatelessWidget {
  const ActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: context.ms.surface,
          border: Border(top: BorderSide(color: context.ms.line, width: 1.5)),
        ),
        child: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.center,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 712),
              child: Padding(padding: const EdgeInsets.all(16), child: child),
            ),
          ),
        ),
      );
}

/// The drawing of a row or a section, on a small solid label.
class IconChip extends StatelessWidget {
  const IconChip(this.icon, {super.key, this.size = 46, this.color, this.onColor});

  final IconData icon;
  final double size;
  final Color? color;
  final Color? onColor;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: ShapeDecoration(
          color: color ?? context.ms.main,
          shape: LuggageLabelBorder(cut: size * 0.24, hole: 0, corner: 3),
        ),
        child: SizedBox.square(
          dimension: size,
          child: Icon(icon, size: size * 0.6, color: onColor ?? context.ms.onMain),
        ),
      );
}

/// Title of a card, with its drawing and, when it applies, a "done" sign.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.icon, this.done = false, this.trailing});

  final String text;
  final IconData? icon;
  final bool done;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 26, color: context.ms.mainText),
            const SizedBox(width: 12),
          ],
          Expanded(child: Text(text, style: context.text.titleLarge)),
          AnimatedScale(
            scale: done ? 1 : 0,
            duration: quick(context),
            curve: Curves.easeOutBack,
            child: Icon(MsIcons.completed, color: context.ms.success, size: 28),
          ),
          if (trailing != null) trailing!,
        ],
      );
}

/// One choice among several: a sign tells which one is chosen.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Icon(selected ? MsIcons.selected : MsIcons.unselected,
                      size: 30, color: selected ? context.ms.mainText : context.ms.inkSoft),
                  const SizedBox(width: 16),
                  Expanded(child: Text(label, style: context.text.titleMedium)),
                ],
              ),
            ),
          ),
        ),
      );
}

/// The sign of work under way. Still when motion is reduced.
class TurningIcon extends StatefulWidget {
  const TurningIcon(this.icon, {super.key, required this.turning, this.size = 28, this.color});

  final IconData icon;
  final bool turning;
  final double size;
  final Color? color;

  @override
  State<TurningIcon> createState() => _TurningIconState();
}

class _TurningIconState extends State<TurningIcon> with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  void _update() {
    final on = widget.turning && !context.calm;
    if (on == _turn.isAnimating) return;
    on ? _turn.repeat() : _turn.reset();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(TurningIcon old) {
    super.didUpdateWidget(old);
    _update();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
      turns: _turn, child: Icon(widget.icon, size: widget.size, color: widget.color));
}
