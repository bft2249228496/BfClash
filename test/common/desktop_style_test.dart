import 'package:bfclash/common/bfclash_theme.dart';
import 'package:bfclash/common/desktop_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'desktop dark surfaces follow the reference and retain custom accent',
    () {
      final original = ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFB923C),
          brightness: Brightness.dark,
        ),
      );
      final result = buildDesktopTheme(original);
      expect(result.colorScheme.surface, const Color(0xFF0B0B12));
      expect(result.colorScheme.surfaceContainerLow, const Color(0xFF12121B));
      expect(result.colorScheme.primary, original.colorScheme.primary);
      expect(result.colorScheme.error, original.colorScheme.error);
    },
  );

  test('desktop adaptation retains the pure-black preference', () {
    final original = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.indigo,
        brightness: Brightness.dark,
      ).copyWith(surface: Colors.black),
    );
    final result = buildDesktopTheme(original);
    expect(result.colorScheme.surface, Colors.black);
    expect(result.colorScheme.surfaceContainerLowest, Colors.black);
  });

  test('light color scheme remains selected by the user', () {
    final original = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
    );
    final result = buildDesktopTheme(original);
    expect(result.brightness, Brightness.light);
    expect(result.colorScheme, original.colorScheme);
  });

  test('desktop adaptation preserves telemetry preset dark surfaces', () {
    final scheme = buildBfClashColorScheme(
      color: const Color(bfclashAmberColor),
      brightness: Brightness.dark,
      variant: DynamicSchemeVariant.content,
    );
    final accent = buildBfClashAccent(
      color: const Color(bfclashAmberColor),
      brightness: Brightness.dark,
    );
    final original = ThemeData(colorScheme: scheme, extensions: [accent]);
    final result = buildDesktopTheme(original);
    expect(result.colorScheme.surface, const Color(0xFF14110E));
    expect(result.colorScheme.surfaceContainerLow, const Color(0xFF1F1A15));
    expect(result.colorScheme.primary, const Color(0xFFF59E0B));
  });
}
