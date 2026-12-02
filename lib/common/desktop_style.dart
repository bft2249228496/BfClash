import 'package:material_ui/material_ui.dart';

import 'bfclash_theme.dart';

ThemeData buildDesktopTheme(ThemeData base) {
  final dark = base.brightness == Brightness.dark;
  final colors = base.colorScheme;
  final pureBlack = colors.surface == Colors.black;
  final accent = base.extension<BfClashAccent>();
  final preservePreset = dark && (accent?.preservePresetSurfaces ?? false);
  final scheme = dark
      ? preservePreset
            ? (pureBlack
                  ? colors.copyWith(
                      surface: Colors.black,
                      surfaceContainerLowest: Colors.black,
                    )
                  : colors)
            : colors.copyWith(
                surface: pureBlack ? Colors.black : const Color(0xFF0B0E11),
                surfaceContainerLowest: pureBlack
                    ? Colors.black
                    : const Color(0xFF080A0D),
                surfaceContainerLow: const Color(0xFF12161C),
                surfaceContainer: const Color(0xFF161B22),
                surfaceContainerHigh: const Color(0xFF1C232C),
                surfaceContainerHighest: const Color(0xFF252E3A),
                onSurface: const Color(0xFFE8EDF2),
                onSurfaceVariant: const Color(0xFF9AA6B2),
                outline: const Color(0xFF475569),
                outlineVariant: const Color(0xFF26303C),
              )
      : colors;
  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    visualDensity: VisualDensity.compact,
    appBarTheme: base.appBarTheme.copyWith(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        color: scheme.onSurface,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    listTileTheme: base.listTileTheme.copyWith(
      titleTextStyle: base.textTheme.bodyMedium?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w500,
      ),
      subtitleTextStyle: base.textTheme.bodySmall?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    ),
    dividerColor: scheme.outlineVariant.withValues(alpha: 0.5),
  );
}

LinearGradient desktopAccentGradient(BuildContext context) {
  final colors = Theme.of(context).colorScheme;
  final accent = BfClashAccent.of(context);
  if (accent.isTelemetry && accent.downTint != null) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        accent.downTint!,
        colors.primary,
        accent.upTint ?? colors.primary,
      ],
    );
  }
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.lerp(colors.primary, const Color(0xFF38BDF8), 0.7)!,
      colors.primary,
      Color.lerp(colors.primary, const Color(0xFFC084FC), 0.7)!,
    ],
  );
}
