import 'package:bfclash/common/common.dart';
import 'package:bfclash/models/config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('restores the 12 distinct BfClash theme presets', () {
    expect(bfclashThemePresets.map((preset) => preset.id), [
      'carbon',
      'amber',
      'glacier',
      'party',
      'slate',
      'dracula',
      'sakura',
      'sunset',
      'ocean',
      'obsidian',
      'ember',
      'neon',
    ]);
    expect(
      bfclashThemePresets.map((preset) => preset.selectionValue).toSet(),
      hasLength(12),
    );
    expect(
      bfclashThemePresets.map((preset) => preset.primaryDark).toSet(),
      hasLength(12),
    );
  });

  test('Party preset uses obsidian dark surfaces', () {
    final dark = buildBfClashColorScheme(
      color: const Color(bfclashPartyColor),
      brightness: Brightness.dark,
      variant: DynamicSchemeVariant.content,
    );
    expect(dark.surface, const Color(0xFF0B0C10));
    expect(dark.surfaceContainerLow, const Color(0xFF151620));
    expect(dark.outline, const Color(0xFF282B3C));
  });

  test('custom colors still use Material color generation', () {
    final scheme = buildBfClashColorScheme(
      color: const Color(0xFF00FF00),
      brightness: Brightness.light,
      variant: DynamicSchemeVariant.content,
    );
    expect(scheme.brightness, Brightness.light);
    expect(bfclashThemePresetFor(const Color(0xFF00FF00)), isNull);
  });

  test('telemetry presets configure distinct dark and light palettes', () {
    final carbonDark = buildBfClashColorScheme(
      color: const Color(bfclashCarbonColor),
      brightness: Brightness.dark,
      variant: DynamicSchemeVariant.content,
    );
    expect(carbonDark.primary, const Color(0xFF10B981));
    expect(carbonDark.primaryContainer, carbonDark.primary);
    expect(carbonDark.onPrimaryContainer, carbonDark.onPrimary);
    expect(carbonDark.surface, const Color(0xFF0B0E11));
    expect(carbonDark.surfaceContainerLow, const Color(0xFF12171D));

    final amberDark = buildBfClashColorScheme(
      color: const Color(bfclashAmberColor),
      brightness: Brightness.dark,
      variant: DynamicSchemeVariant.content,
    );
    expect(amberDark.primary, const Color(0xFFF59E0B));
    expect(amberDark.primaryContainer, amberDark.primary);
    expect(amberDark.onPrimaryContainer, amberDark.onPrimary);
    expect(amberDark.surface, const Color(0xFF14110E));
    expect(amberDark.surfaceContainerLow, const Color(0xFF1F1A15));

    final glacierLight = buildBfClashColorScheme(
      color: const Color(bfclashGlacierColor),
      brightness: Brightness.light,
      variant: DynamicSchemeVariant.content,
    );
    expect(glacierLight.primary, const Color(0xFF0E7490));
    expect(glacierLight.primaryContainer, glacierLight.primary);
    expect(glacierLight.onPrimaryContainer, glacierLight.onPrimary);
    expect(glacierLight.surface, const Color(0xFFD8E3EE));
    expect(glacierLight.surfaceContainerLow, const Color(0xFFFFFFFF));

    final carbonDarkAccent = buildBfClashAccent(
      color: const Color(bfclashCarbonColor),
      brightness: Brightness.dark,
    );
    expect(carbonDarkAccent.statusGood, const Color(0xFF10B981));

    final amberDarkAccent = buildBfClashAccent(
      color: const Color(bfclashAmberColor),
      brightness: Brightness.dark,
    );
    expect(amberDarkAccent.statusGood, const Color(0xFF84CC16));

    final glacierDarkAccent = buildBfClashAccent(
      color: const Color(bfclashGlacierColor),
      brightness: Brightness.dark,
    );
    expect(glacierDarkAccent.isTelemetry, isTrue);
    expect(glacierDarkAccent.preservePresetSurfaces, isTrue);
    expect(glacierDarkAccent.statusGood, const Color(0xFF10B981));

    final glacierLightAccent = buildBfClashAccent(
      color: const Color(bfclashGlacierColor),
      brightness: Brightness.light,
    );
    expect(glacierLightAccent.isTelemetry, isTrue);
    expect(glacierLightAccent.darkContrastSidebar, isTrue);
    expect(glacierLightAccent.sidebarBackground, const Color(0xFF0F172A));
    expect(glacierLightAccent.downTint, const Color(0xFF0284C7));
    expect(glacierLightAccent.upTint, const Color(0xFF4F46E5));
    expect(glacierLightAccent.topStripColor, const Color(0xFF0E7490));
    expect(glacierLightAccent.statusGood, const Color(0xFF059669));
  });

  test(
    'all presets and custom colors enable telemetry styling and preserve dark surfaces',
    () {
      for (final preset in bfclashThemePresets) {
        for (final brightness in Brightness.values) {
          final accent = buildBfClashAccent(
            color: preset.selectionColor,
            brightness: brightness,
          );
          final scheme = buildBfClashColorScheme(
            color: preset.selectionColor,
            brightness: brightness,
            variant: DynamicSchemeVariant.content,
          );
          expect(
            accent.isTelemetry,
            isTrue,
            reason: '${preset.id} $brightness',
          );
          expect(
            accent.downTint,
            isNotNull,
            reason: '${preset.id} $brightness',
          );
          expect(
            accent.statusGood,
            isNotNull,
            reason: '${preset.id} $brightness',
          );
          expect(
            accent.titleGradient,
            isNotNull,
            reason: '${preset.id} $brightness should define titleGradient',
          );
          expect(accent.titleGradient!.length, greaterThanOrEqualTo(2));
          expect(scheme.primaryContainer, scheme.primary);
          expect(scheme.onPrimaryContainer, scheme.onPrimary);
          if (brightness == Brightness.dark) {
            expect(
              accent.preservePresetSurfaces,
              isTrue,
              reason: '${preset.id} dark should preserve preset surfaces',
            );
          }
        }
      }

      final customAccent = buildBfClashAccent(
        color: const Color(0xFF00FF00),
        brightness: Brightness.dark,
      );
      expect(customAccent.isTelemetry, isTrue);
      expect(customAccent.downTint, const Color(0xFF00FF00));
      expect(customAccent.titleGradient, isNotNull);
    },
  );

  test(
    'ThemeProps.safeFromJson migrates legacy config once to Carbon and preserves subsequent choices',
    () {
      const userCustomColor = 0xFF123456;
      final migrated = ThemeProps.safeFromJson({
        'primaryColor': bfclashPartyColor,
        'primaryColors': [bfclashPartyColor, 0xFF818CF8, userCustomColor],
        'themeMode': 'dark',
      });
      expect(migrated.paletteRevision, bfclashThemePaletteRevision);
      expect(migrated.primaryColor, defaultPrimaryColor);
      expect(migrated.primaryColors, containsAll(defaultPrimaryColors));
      expect(migrated.primaryColors, contains(userCustomColor));
      expect(migrated.primaryColors, isNot(contains(0xFF818CF8)));

      final kept = ThemeProps.safeFromJson({
        'primaryColor': bfclashAmberColor,
        'primaryColors': defaultPrimaryColors,
        'paletteRevision': bfclashThemePaletteRevision,
      });
      expect(kept.primaryColor, bfclashAmberColor);

      final keptDynamic = ThemeProps.safeFromJson({
        'primaryColor': null,
        'primaryColors': defaultPrimaryColors,
        'paletteRevision': bfclashThemePaletteRevision,
      });
      expect(keptDynamic.primaryColor, isNull);
    },
  );
}
