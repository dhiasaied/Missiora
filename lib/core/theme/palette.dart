import 'package:flutter/material.dart';

/// The two colours a worker chooses. Everything else is derived.
class Palette {
  const Palette(this.id, this.main, this.accent);

  final String id;
  final Color main;
  final Color accent;

  static const customId = 'custom';

  static const presets = [
    Palette('petrol', Color(0xFF0B4F52), Color(0xFFFFC42E)),
    Palette('cobalt', Color(0xFF1F3FA8), Color(0xFFFF9B54)),
    Palette('plum', Color(0xFF5B2A5E), Color(0xFFF2B8C6)),
    Palette('brick', Color(0xFF8C2F23), Color(0xFFF4D06F)),
    Palette('forest', Color(0xFF24502F), Color(0xFFB7DE6B)),
    Palette('graphite', Color(0xFF2B3138), Color(0xFF5FD0E0)),
  ];

  static Palette byId(String? id) =>
      presets.firstWhere((p) => p.id == id, orElse: () => presets.first);

  @override
  bool operator ==(Object other) =>
      other is Palette && other.id == id && other.main == main && other.accent == accent;

  @override
  int get hashCode => Object.hash(id, main, accent);
}

double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
}

/// Moves [color] lighter or darker, keeping its hue, until it reads on [on].
Color readable(Color color, Color on, double ratio) {
  if (contrast(color, on) >= ratio) return color;
  final darker = on.computeLuminance() > 0.18;
  var hsl = HSLColor.fromColor(color);
  while (darker ? hsl.lightness > 0.01 : hsl.lightness < 0.99) {
    hsl = hsl.withLightness((hsl.lightness + (darker ? -0.01 : 0.01)).clamp(0.0, 1.0));
    if (contrast(hsl.toColor(), on) >= ratio) return hsl.toColor();
  }
  return darker ? Colors.black : Colors.white;
}

/// Every colour used by the screens.
@immutable
class MsColors extends ThemeExtension<MsColors> {
  const MsColors({
    required this.ground,
    required this.surface,
    required this.ink,
    required this.inkSoft,
    required this.line,
    required this.main,
    required this.onMain,
    required this.mainText,
    required this.accent,
    required this.onAccent,
    required this.danger,
    required this.onDanger,
    required this.dangerText,
    required this.success,
  });

  factory MsColors.from(Palette palette, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final hue = HSLColor.fromColor(palette.main);
    Color tone(double lightness, double saturation) => hue
        .withSaturation((hue.saturation * saturation).clamp(0.0, 1.0))
        .withLightness(lightness)
        .toColor();

    final ground = dark ? tone(0.075, 0.45) : tone(0.93, 0.28);
    final surface = dark ? tone(0.135, 0.42) : const Color(0xFFFFFFFF);
    final ink = dark ? tone(0.965, 0.3) : tone(0.095, 0.55);
    // The background on which text is hardest to read.
    final hard = dark ? surface : ground;
    // Solid areas carry white or near-black text at 7:1, for full sun.
    final visible = readable(palette.main, surface, 1.6);
    final main =
        dark ? readable(visible, _on(visible), 5) : readable(palette.main, Colors.white, 7);
    final onMain = _on(main);
    // A middle tone reads badly with white and with black: move it a little.
    final accent = readable(palette.accent, _on(palette.accent), 7);
    final danger = dark ? const Color(0xFFFF8A7A) : const Color(0xFFA8140D);
    return MsColors(
      ground: ground,
      surface: surface,
      ink: ink,
      inkSoft: readable(dark ? tone(0.76, 0.25) : tone(0.3, 0.3), hard, 7),
      line: dark ? tone(0.32, 0.35) : tone(0.78, 0.25),
      main: main,
      onMain: onMain,
      mainText: readable(palette.main, hard, 7),
      accent: accent,
      onAccent: _on(accent),
      danger: danger,
      onDanger: _on(danger),
      dangerText: readable(danger, hard, 7),
      success: readable(const Color(0xFF1E7A3C), hard, 7),
    );
  }

  static Color _on(Color c) {
    const dark = Color(0xFF0C1213);
    return contrast(c, Colors.white) >= contrast(c, dark) ? Colors.white : dark;
  }

  final Color ground;
  final Color surface;
  final Color ink;
  final Color inkSoft;
  final Color line;
  final Color main;
  final Color onMain;

  /// The main colour where it is used for text on the ground.
  final Color mainText;
  final Color accent;
  final Color onAccent;
  final Color danger;
  final Color onDanger;
  final Color dangerText;
  final Color success;

  @override
  MsColors copyWith() => this;

  @override
  MsColors lerp(MsColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return MsColors(
      ground: mix(ground, other.ground),
      surface: mix(surface, other.surface),
      ink: mix(ink, other.ink),
      inkSoft: mix(inkSoft, other.inkSoft),
      line: mix(line, other.line),
      main: mix(main, other.main),
      onMain: mix(onMain, other.onMain),
      mainText: mix(mainText, other.mainText),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      danger: mix(danger, other.danger),
      onDanger: mix(onDanger, other.onDanger),
      dangerText: mix(dangerText, other.dangerText),
      success: mix(success, other.success),
    );
  }
}
