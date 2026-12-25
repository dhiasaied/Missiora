import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/palette.dart';
import 'providers.dart';

/// Look and language. Kept outside the encrypted store because they are needed
/// before anyone signs in; they say nothing about the worker.
class AppSettings {
  const AppSettings({required this.palette, required this.mode, this.language});

  final Palette palette;
  final ThemeMode mode;

  /// Null follows the phone.
  final String? language;

  AppSettings copyWith({Palette? palette, ThemeMode? mode}) =>
      AppSettings(palette: palette ?? this.palette, mode: mode ?? this.mode, language: language);
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  static const languages = ['fr', 'en', 'ar'];

  @override
  AppSettings build() {
    final p = ref.watch(preferencesProvider);
    final id = p.getString('palette');
    final main = p.getInt('palette-main'), accent = p.getInt('palette-accent');
    return AppSettings(
      palette: id == Palette.customId && main != null && accent != null
          ? Palette(Palette.customId, Color(main), Color(accent))
          : Palette.byId(id),
      mode: ThemeMode.values.asNameMap()[p.getString('mode')] ?? ThemeMode.light,
      language: p.getString('language'),
    );
  }

  void setPalette(Palette palette) {
    state = state.copyWith(palette: palette);
    ref.read(preferencesProvider)
      ..setString('palette', palette.id)
      ..setInt('palette-main', palette.main.toARGB32Safe())
      ..setInt('palette-accent', palette.accent.toARGB32Safe());
  }

  void setMode(ThemeMode mode) {
    state = state.copyWith(mode: mode);
    ref.read(preferencesProvider).setString('mode', mode.name);
  }

  void setLanguage(String? language) {
    state = AppSettings(palette: state.palette, mode: state.mode, language: language);
    final p = ref.read(preferencesProvider);
    language == null ? p.remove('language') : p.setString('language', language);
  }
}

extension on Color {
  int toARGB32Safe() {
    int channel(double v) => (v * 255).round() & 0xff;
    return channel(a) << 24 | channel(r) << 16 | channel(g) << 8 | channel(b);
  }
}
