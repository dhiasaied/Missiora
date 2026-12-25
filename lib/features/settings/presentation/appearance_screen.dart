import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/ms_icons.dart';
import '../../../core/theme/palette.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/luggage_label.dart';

/// The colour selector. The whole app changes while the worker is choosing.
class AppearanceScreen extends ConsumerStatefulWidget {
  const AppearanceScreen({super.key});

  @override
  ConsumerState<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends ConsumerState<AppearanceScreen> {
  bool _editAccent = false;

  static String name(BuildContext context, String id) => switch (id) {
        'petrol' => context.l.themePetrol,
        'cobalt' => context.l.themeCobalt,
        'plum' => context.l.themePlum,
        'brick' => context.l.themeBrick,
        'forest' => context.l.themeForest,
        'graphite' => context.l.themeGraphite,
        _ => context.l.themeCustom,
      };

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.ms;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final palette = settings.palette;
    final edited = HSLColor.fromColor(_editAccent ? palette.accent : palette.main);

    void change(HSLColor color) => controller.setPalette(Palette(
          Palette.customId,
          _editAccent ? palette.main : color.toColor(),
          _editAccent ? color.toColor() : palette.accent,
        ));

    return Scaffold(
      appBar: AppBar(title: Text(l.appearance)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          PageWidth(
            child: LayoutBuilder(
              builder: (context, box) {
                final columns = box.maxWidth > 520 ? 3 : 2;
                final width = (box.maxWidth - 12 * (columns - 1)) / columns;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final p in Palette.presets)
                      SizedBox(
                        width: width,
                        child: _PaletteLabel(
                          key: Key('palette-${p.id}'),
                          palette: p,
                          name: name(context, p.id),
                          selected: palette.id == p.id,
                          onTap: () => controller.setPalette(p),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 22),
          PageWidth(
            child: Sheet(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionTitle(l.themeCustom, icon: MsIcons.colours),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final accent in [false, true]) ...[
                        if (accent) const SizedBox(width: 12),
                        Expanded(
                          child: _Swatch(
                            label: accent ? l.accentColour : l.mainColour,
                            color: accent ? palette.accent : palette.main,
                            selected: _editAccent == accent,
                            onTap: () => setState(() => _editAccent = accent),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                  _ColourSlider(
                    key: const Key('hue'),
                    label: l.hue,
                    value: edited.hue / 360,
                    onChanged: (v) => change(edited.withHue(v * 359.9)),
                  ),
                  _ColourSlider(
                    label: l.strength,
                    value: edited.saturation,
                    // Never fully grey, or the hue would be forgotten.
                    onChanged: (v) => change(edited.withSaturation(v.clamp(0.02, 1))),
                  ),
                  _ColourSlider(
                    label: l.lightness,
                    value: edited.lightness,
                    onChanged: (v) => change(edited.withLightness(v.clamp(0.08, 0.92))),
                  ),
                  const SizedBox(height: 4),
                  Text(l.contrastNote, style: context.text.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          PageWidth(
            child: Sheet(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionTitle(l.brightness, icon: MsIcons.light),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      minimumSize: const Size(0, touch),
                      textStyle: context.text.labelMedium,
                      foregroundColor: c.ink,
                      selectedBackgroundColor: c.main,
                      selectedForegroundColor: c.onMain,
                      side: BorderSide(color: c.inkSoft, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
                    ).copyWith(
                      iconColor: WidgetStateProperty.resolveWith(
                          (s) => s.contains(WidgetState.selected) ? c.onMain : c.ink),
                    ),
                    segments: [
                      ButtonSegment(
                          value: ThemeMode.light,
                          icon: const Icon(MsIcons.light),
                          label: Text(l.modeLight)),
                      ButtonSegment(
                          value: ThemeMode.dark,
                          icon: const Icon(MsIcons.dark),
                          label: Text(l.modeDark)),
                      ButtonSegment(
                          value: ThemeMode.system,
                          icon: const Icon(MsIcons.phone),
                          label: Text(l.modeSystem)),
                    ],
                    selected: {settings.mode},
                    onSelectionChanged: (s) => controller.setMode(s.first),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaletteLabel extends StatelessWidget {
  const _PaletteLabel({
    super.key,
    required this.palette,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final Palette palette;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = MsColors.from(palette, Theme.of(context).brightness);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: c.main,
        shape: LuggageLabelBorder(cut: 22, hole: 7),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(42, 22, 14, 18),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(name, style: context.text.titleMedium!.copyWith(color: c.onMain)),
                    ),
                    Icon(selected ? MsIcons.selected : MsIcons.unselected,
                        color: c.onMain, size: 30),
                  ],
                ),
              ),
              Container(height: 16, color: c.accent),
            ],
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(
      {required this.label, required this.color, required this.selected, required this.onTap});

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ms;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        customBorder: const LuggageLabelBorder(cut: 14, hole: 0),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: ShapeDecoration(
            shape: LuggageLabelBorder(
              cut: 14,
              hole: 0,
              side: BorderSide(color: selected ? c.ink : c.inkSoft, width: selected ? 4 : 1.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                  height: 48,
                  alignment: AlignmentDirectional.centerEnd,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: ShapeDecoration(
                      color: color, shape: const LuggageLabelBorder(cut: 10, hole: 0, corner: 3)),
                  child: selected
                      ? Icon(MsIcons.edit,
                          color: color.computeLuminance() > 0.18
                              ? const Color(0xFF0C1213)
                              : Colors.white)
                      : null),
              const SizedBox(height: 8),
              Text(label, style: context.text.labelMedium, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColourSlider extends StatelessWidget {
  const _ColourSlider(
      {super.key, required this.label, required this.value, required this.onChanged});

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          SizedBox(width: 104, child: Text(label, style: context.text.bodyMedium)),
          Expanded(
            child: Slider(
              value: value.clamp(0, 1),
              onChanged: onChanged,
              semanticFormatterCallback: (v) => '$label ${(v * 100).round()}%',
            ),
          ),
        ],
      );
}
