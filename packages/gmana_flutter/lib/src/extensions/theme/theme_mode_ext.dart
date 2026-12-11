import 'package:material_ui/material_ui.dart';

/// Storage keys, labels and icons for [ThemeMode], with the
/// system → light → dark cycle.
///
/// ```dart
/// prefs.setString('theme', ThemeMode.dark.toKey());     // 'dark'
/// final mode = prefs.getString('theme')!.toThemeMode(); // ThemeMode.dark
/// ```
extension ThemeModeX on ThemeMode {
  /// Whether this is [ThemeMode.dark].
  bool get isDark => this == ThemeMode.dark;

  /// Whether this is [ThemeMode.light].
  bool get isLight => this == ThemeMode.light;

  /// Whether this is [ThemeMode.system].
  bool get isSystem => this == ThemeMode.system;

  /// The next mode in the system → light → dark cycle.
  ThemeMode next() => _cycle[(_cycle.indexOf(this) + 1) % _cycle.length];

  /// Resolves to a concrete [Brightness], consulting [platformBrightness]
  /// only for [ThemeMode.system].
  Brightness resolveBrightness(Brightness platformBrightness) => switch (this) {
    ThemeMode.system => platformBrightness,
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
  };

  /// Material icon for this mode.
  IconData toIcon() => switch (this) {
    ThemeMode.system => Icons.brightness_6,
    ThemeMode.light => Icons.light_mode,
    ThemeMode.dark => Icons.dark_mode,
  };

  /// Storage key: `'system'`, `'light'` or `'dark'`.
  String toKey() => name;

  /// English display label, such as `'Dark Mode'`.
  String toLabel() => switch (this) {
    ThemeMode.system => 'System Mode',
    ThemeMode.light => 'Light Mode',
    ThemeMode.dark => 'Dark Mode',
  };
}

/// Theme-mode storage keys read back from a [String].
extension StringThemeModeX on String {
  /// Whether this string is one of the storage keys from [ThemeModeX.toKey].
  bool get isThemeKey => _byKey.containsKey(this);

  /// The key after this one in the cycle; unknown keys count as `'system'`.
  String nextThemeKey() => toThemeMode().next().toKey();

  /// Icon for the mode this key names; unknown keys count as `'system'`.
  IconData toThemeIcon() => toThemeMode().toIcon();

  /// Label for the mode this key names; unknown keys count as `'system'`.
  String toThemeLabel() => toThemeMode().toLabel();

  /// The mode this key names, or [ThemeMode.system] for an unknown key.
  ThemeMode toThemeMode() => _byKey[this] ?? ThemeMode.system;
}

const List<ThemeMode> _cycle = [
  ThemeMode.system,
  ThemeMode.light,
  ThemeMode.dark,
];

final Map<String, ThemeMode> _byKey = {
  for (final mode in ThemeMode.values) mode.name: mode,
};
