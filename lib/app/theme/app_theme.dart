import 'package:material_ui/material_ui.dart';

import '../../features/quake_feed/domain/entities/quake_earthquake.dart';

/// Палитра приложения. Земля и сейсмограф: тёмный графит, песок, алый.
abstract final class AppTheme {
  static const Color _seed = Color(0xFFB23A1F);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );

    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 2,
      ),
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide.none,
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: scheme.primaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        space: 1,
        thickness: 1,
      ),
    );
  }
}

/// Цвет магнитуды: чем сильнее, тем злее.
extension QuakeMagnitudeColor on QuakeEarthquake {
  Color magnitudeColor(ColorScheme scheme) {
    final magnitude = magnitudeOrZero;
    if (magnitude >= 7) return const Color(0xFF8E1B1B);
    if (magnitude >= 6) return const Color(0xFFB3261E);
    if (magnitude >= 5) return const Color(0xFFC2410C);
    if (magnitude >= 4) return const Color(0xFFB45309);
    if (magnitude >= 3) return const Color(0xFF4D7C0F);
    if (magnitude >= 2) return const Color(0xFF0F766E);
    return scheme.outline;
  }
}
