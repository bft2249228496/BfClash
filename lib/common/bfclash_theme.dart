import 'package:material_ui/material_ui.dart';

import 'shape.dart';

const bfclashCarbonColor = 0xFF10B981;
const bfclashAmberColor = 0xFFD97706;
const bfclashGlacierColor = 0xFF0E7490;
const bfclashPartyColor = 0xFF6366F1;
const bfclashGeminiColor = 0xFF818CF8;
const bfclashSlateColor = 0xFF94A3B8;
const bfclashDraculaColor = 0xFFC084FC;
const bfclashSakuraColor = 0xFFFB7185;
const bfclashSunsetColor = 0xFFFB923C;
const bfclashOceanColor = 0xFF38BDF8;
const bfclashObsidianColor = 0xFF5EEAD4;
const bfclashEmberColor = 0xFFF59E0B;
const bfclashNeonColor = 0xFF06B6D4;

/// 深色模式下带主色倾向的层级容器色。
///
/// 不配置时回退到 [background] / [card] / [border] 的插值，
/// 也就是纯中性层级，不额外染色。
class BfClashThemeTint {
  const BfClashThemeTint({
    required this.container,
    required this.containerHigh,
    required this.containerHighest,
    required this.outlineVariant,
    required this.secondaryContainer,
  });

  final Color container;
  final Color containerHigh;
  final Color containerHighest;
  final Color outlineVariant;
  final Color secondaryContainer;
}

/// 靛蓝极光层级，供 Party / Gemini / Obsidian 深色模式使用。
const bfclashIndigoTint = BfClashThemeTint(
  container: Color(0xFF191B28),
  containerHigh: Color(0xFF202334),
  containerHighest: Color(0xFF2D3148),
  outlineVariant: Color(0xFF383C56),
  secondaryContainer: Color(0xFF272147),
);

class BfClashLightTint {
  const BfClashLightTint({
    required this.container,
    required this.containerHigh,
    required this.containerHighest,
    required this.outlineVariant,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    this.sidebarBackground,
    this.darkContrastSidebar = false,
  });

  final Color container;
  final Color containerHigh;
  final Color containerHighest;
  final Color outlineVariant;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color? sidebarBackground;
  final bool darkContrastSidebar;
}

/// 主题装饰 token。
///
/// 过去各 widget 用 `primary == 0xFF818CF8` 判断是否启用渐变装饰，
/// 主题撞色时装饰会串味，自定义取色也可能误触发。
/// 现在改由预设显式声明，widget 只读取 token。
class BfClashAccent extends ThemeExtension<BfClashAccent> {
  const BfClashAccent({
    required this.aurora,
    required this.accent,
    required this.softLabel,
    this.isTelemetry = false,
    this.preservePresetSurfaces = false,
    this.downTint,
    this.upTint,
    this.topStripColor,
    this.sidebarBackground,
    this.darkContrastSidebar = false,
    this.statusGood,
  });

  const BfClashAccent.fallback()
    : aurora = null,
      accent = null,
      softLabel = const Color(0xFFA5B4FC),
      isTelemetry = false,
      preservePresetSurfaces = false,
      downTint = null,
      upTint = null,
      topStripColor = null,
      sidebarBackground = null,
      darkContrastSidebar = false,
      statusGood = null;

  /// 标题、主数值使用的三色极光渐变；null 表示该主题不启用渐变文字。
  final List<Color>? aurora;

  /// 局部高亮使用的双色渐变；null 表示不启用。
  final List<Color>? accent;

  /// 单位、副标题等说明性文字的柔和色。
  final Color softLabel;

  final bool isTelemetry;
  final bool preservePresetSurfaces;
  final Color? downTint;
  final Color? upTint;
  final Color? topStripColor;
  final Color? sidebarBackground;
  final bool darkContrastSidebar;
  final Color? statusGood;

  bool get enabled => aurora != null;

  LinearGradient? get auroraGradient =>
      aurora == null ? null : LinearGradient(colors: aurora!);

  LinearGradient? get accentGradient =>
      accent == null ? null : LinearGradient(colors: accent!);

  static BfClashAccent of(BuildContext context) =>
      Theme.of(context).extension<BfClashAccent>() ??
      const BfClashAccent.fallback();

  @override
  BfClashAccent copyWith({
    List<Color>? aurora,
    List<Color>? accent,
    Color? softLabel,
    bool? isTelemetry,
    bool? preservePresetSurfaces,
    Color? downTint,
    Color? upTint,
    Color? topStripColor,
    Color? sidebarBackground,
    bool? darkContrastSidebar,
    Color? statusGood,
  }) {
    return BfClashAccent(
      aurora: aurora ?? this.aurora,
      accent: accent ?? this.accent,
      softLabel: softLabel ?? this.softLabel,
      isTelemetry: isTelemetry ?? this.isTelemetry,
      preservePresetSurfaces:
          preservePresetSurfaces ?? this.preservePresetSurfaces,
      downTint: downTint ?? this.downTint,
      upTint: upTint ?? this.upTint,
      topStripColor: topStripColor ?? this.topStripColor,
      sidebarBackground: sidebarBackground ?? this.sidebarBackground,
      darkContrastSidebar: darkContrastSidebar ?? this.darkContrastSidebar,
      statusGood: statusGood ?? this.statusGood,
    );
  }

  @override
  BfClashAccent lerp(covariant BfClashAccent? other, double t) {
    if (other == null) return this;
    return BfClashAccent(
      aurora: t < 0.5 ? aurora : other.aurora,
      accent: t < 0.5 ? accent : other.accent,
      softLabel: Color.lerp(softLabel, other.softLabel, t) ?? softLabel,
      isTelemetry: t < 0.5 ? isTelemetry : other.isTelemetry,
      preservePresetSurfaces: t < 0.5
          ? preservePresetSurfaces
          : other.preservePresetSurfaces,
      downTint: Color.lerp(downTint, other.downTint, t),
      upTint: Color.lerp(upTint, other.upTint, t),
      topStripColor: Color.lerp(topStripColor, other.topStripColor, t),
      sidebarBackground: Color.lerp(
        sidebarBackground,
        other.sidebarBackground,
        t,
      ),
      darkContrastSidebar: t < 0.5
          ? darkContrastSidebar
          : other.darkContrastSidebar,
      statusGood: Color.lerp(statusGood, other.statusGood, t),
    );
  }
}

class BfClashThemePreset {
  const BfClashThemePreset({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.selectionValue,
    required this.primaryDark,
    required this.backgroundDark,
    required this.cardDark,
    required this.borderDark,
    required this.primaryLight,
    required this.backgroundLight,
    required this.cardLight,
    required this.borderLight,
    this.darkTint,
    this.lightTint,
    this.isTelemetry = false,
    this.downTintDark,
    this.upTintDark,
    this.downTintLight,
    this.upTintLight,
    this.topStripDark,
    this.topStripLight,
    this.statusGoodDark,
    this.statusGoodLight,
    this.aurora,
    this.accent,
    this.textPrimaryDark = const Color(0xFFEDE9FE),
    this.textSecondaryDark = const Color(0xFFA5B4FC),
    this.textTertiaryDark = const Color(0xFF8E96B8),
  });

  final String id;
  final String name;
  final String subtitle;
  final int selectionValue;
  final Color primaryDark;
  final Color backgroundDark;
  final Color cardDark;
  final Color borderDark;
  final Color primaryLight;
  final Color backgroundLight;
  final Color cardLight;
  final Color borderLight;

  /// 深色模式层级容器色；null 表示使用中性插值层级。
  final BfClashThemeTint? darkTint;

  final BfClashLightTint? lightTint;
  final bool isTelemetry;
  final Color? downTintDark;
  final Color? upTintDark;
  final Color? downTintLight;
  final Color? upTintLight;
  final Color? topStripDark;
  final Color? topStripLight;
  final Color? statusGoodDark;
  final Color? statusGoodLight;

  /// 标题三色极光渐变；null 表示该主题不启用渐变装饰。
  final List<Color>? aurora;

  /// 局部高亮双色渐变；null 表示不启用。
  final List<Color>? accent;

  /// 深色模式主文字色，默认沿用原有的冰月白。
  final Color textPrimaryDark;

  /// 深色模式次级文字色，默认沿用原有的雾感紫蓝灰。
  final Color textSecondaryDark;

  /// 深色模式第三级文字色，用于最小号的说明、单位与标签。
  final Color textTertiaryDark;

  Color get selectionColor => Color(selectionValue);
  Color primary(Brightness brightness) =>
      brightness == Brightness.dark ? primaryDark : primaryLight;
  Color background(Brightness brightness) =>
      brightness == Brightness.dark ? backgroundDark : backgroundLight;
  Color card(Brightness brightness) =>
      brightness == Brightness.dark ? cardDark : cardLight;
  Color border(Brightness brightness) =>
      brightness == Brightness.dark ? borderDark : borderLight;
}

const bfclashThemePresets = <BfClashThemePreset>[
  BfClashThemePreset(
    id: 'carbon',
    name: 'Carbon',
    subtitle: '碳黑示波 · 钛银机械',
    selectionValue: bfclashCarbonColor,
    isTelemetry: true,
    darkTint: BfClashThemeTint(
      container: Color(0xFF0E1217),
      containerHigh: Color(0xFF1A212B),
      containerHighest: Color(0xFF222B35),
      outlineVariant: Color(0xFF222B35),
      secondaryContainer: Color(0xFF0D2820),
    ),
    lightTint: BfClashLightTint(
      container: Color(0xFFEDF1F5),
      containerHigh: Color(0xFFEBF0F5),
      containerHighest: Color(0xFFC6D0DC),
      outlineVariant: Color(0xFFC6D0DC),
      secondaryContainer: Color(0xFFDCE4EC),
      onSecondaryContainer: Color(0xFF0F172A),
      sidebarBackground: Color(0xFFD8DFE7),
    ),
    downTintDark: Color(0xFF10B981),
    upTintDark: Color(0xFF94A3B8),
    downTintLight: Color(0xFF0891B2),
    upTintLight: Color(0xFF64748B),
    statusGoodDark: Color(0xFF10B981),
    statusGoodLight: Color(0xFF059669),
    textPrimaryDark: Color(0xFFF1F5F9),
    textSecondaryDark: Color(0xFF8A99AD),
    textTertiaryDark: Color(0xFF64748B),
    primaryDark: Color(0xFF10B981),
    backgroundDark: Color(0xFF0B0E11),
    cardDark: Color(0xFF12171D),
    borderDark: Color(0xFF222B35),
    primaryLight: Color(0xFF111827),
    backgroundLight: Color(0xFFE2E7EC),
    cardLight: Color(0xFFF8FAFC),
    borderLight: Color(0xFFC6D0DC),
  ),
  BfClashThemePreset(
    id: 'amber',
    name: 'Amber',
    subtitle: '黑金暖珀 · 暖砂墨绿',
    selectionValue: bfclashAmberColor,
    isTelemetry: true,
    darkTint: BfClashThemeTint(
      container: Color(0xFF181410),
      containerHigh: Color(0xFF2A231C),
      containerHighest: Color(0xFF382E24),
      outlineVariant: Color(0xFF382E24),
      secondaryContainer: Color(0xFF33240C),
    ),
    lightTint: BfClashLightTint(
      container: Color(0xFFF4F1EA),
      containerHigh: Color(0xFFEFECE4),
      containerHighest: Color(0xFFD5CFC2),
      outlineVariant: Color(0xFFD5CFC2),
      secondaryContainer: Color(0xFFDCECE9),
      onSecondaryContainer: Color(0xFF115E59),
      sidebarBackground: Color(0xFFE4E0D6),
    ),
    downTintDark: Color(0xFFFBBF24),
    upTintDark: Color(0xFFFB923C),
    downTintLight: Color(0xFF0F766E),
    upTintLight: Color(0xFFB45309),
    statusGoodDark: Color(0xFF84CC16),
    statusGoodLight: Color(0xFF0F766E),
    textPrimaryDark: Color(0xFFFAF4E8),
    textSecondaryDark: Color(0xFFB8A68E),
    textTertiaryDark: Color(0xFF8C7B65),
    primaryDark: Color(0xFFF59E0B),
    backgroundDark: Color(0xFF14110E),
    cardDark: Color(0xFF1F1A15),
    borderDark: Color(0xFF382E24),
    primaryLight: Color(0xFF115E59),
    backgroundLight: Color(0xFFEDEAE2),
    cardLight: Color(0xFFFAF8F3),
    borderLight: Color(0xFFD5CFC2),
  ),
  BfClashThemePreset(
    id: 'glacier',
    name: 'Glacier',
    subtitle: '深海舰桥 · 冰川电青',
    selectionValue: bfclashGlacierColor,
    isTelemetry: true,
    darkTint: BfClashThemeTint(
      container: Color(0xFF0A1522),
      containerHigh: Color(0xFF14263B),
      containerHighest: Color(0xFF1D334A),
      outlineVariant: Color(0xFF1D334A),
      secondaryContainer: Color(0xFF0A2E3D),
    ),
    lightTint: BfClashLightTint(
      container: Color(0xFFF8FAFC),
      containerHigh: Color(0xFFEDF4FA),
      containerHighest: Color(0xFFB8C9DA),
      outlineVariant: Color(0xFFB8C9DA),
      secondaryContainer: Color(0xFFCCFBF1),
      onSecondaryContainer: Color(0xFF0E7490),
      sidebarBackground: Color(0xFF0F172A),
      darkContrastSidebar: true,
    ),
    downTintDark: Color(0xFF38BDF8),
    upTintDark: Color(0xFF60A5FA),
    downTintLight: Color(0xFF0284C7),
    upTintLight: Color(0xFF4F46E5),
    topStripDark: Color(0xFF06B6D4),
    topStripLight: Color(0xFF0E7490),
    statusGoodDark: Color(0xFF10B981),
    statusGoodLight: Color(0xFF059669),
    textPrimaryDark: Color(0xFFE6F4FE),
    textSecondaryDark: Color(0xFF8BB0CE),
    textTertiaryDark: Color(0xFF6488A8),
    primaryDark: Color(0xFF06B6D4),
    backgroundDark: Color(0xFF071019),
    cardDark: Color(0xFF0E1B2A),
    borderDark: Color(0xFF1D334A),
    primaryLight: Color(0xFF0E7490),
    backgroundLight: Color(0xFFD8E3EE),
    cardLight: Color(0xFFFFFFFF),
    borderLight: Color(0xFFB8C9DA),
  ),
  BfClashThemePreset(
    id: 'party',
    name: 'Party',
    subtitle: '黑曜派对',
    selectionValue: bfclashPartyColor,
    darkTint: bfclashIndigoTint,
    aurora: [Color(0xFF38BDF8), Color(0xFF818CF8), Color(0xFFE879F9)],
    accent: [Color(0xFF818CF8), Color(0xFFC084FC)],
    downTintDark: Color(0xFF38BDF8),
    upTintDark: Color(0xFFC084FC),
    downTintLight: Color(0xFF4F46E5),
    upTintLight: Color(0xFF9333EA),
    primaryDark: Color(0xFF818CF8),
    backgroundDark: Color(0xFF0B0C10),
    cardDark: Color(0xFF151620),
    borderDark: Color(0xFF282B3C),
    primaryLight: Color(0xFF4F46E5),
    backgroundLight: Color(0xFFF8FAFC),
    cardLight: Color(0xFFFFFFFF),
    borderLight: Color(0xFFE2E8F0),
  ),
  BfClashThemePreset(
    id: 'gemini',
    name: 'Gemini',
    subtitle: '星夜蓝紫',
    selectionValue: bfclashGeminiColor,
    darkTint: bfclashIndigoTint,
    aurora: [Color(0xFF38BDF8), Color(0xFF818CF8), Color(0xFFE879F9)],
    accent: [Color(0xFF818CF8), Color(0xFFC084FC)],
    downTintDark: Color(0xFF38BDF8),
    upTintDark: Color(0xFFC084FC),
    downTintLight: Color(0xFF4F46E5),
    upTintLight: Color(0xFF7C3AED),
    primaryDark: Color(0xFF818CF8),
    backgroundDark: Color(0xFF0B0F19),
    cardDark: Color(0xFF111827),
    borderDark: Color(0xFF1F293D),
    primaryLight: Color(0xFF4F46E5),
    backgroundLight: Color(0xFFF8FAFC),
    cardLight: Color(0xFFFFFFFF),
    borderLight: Color(0xFFE2E8F0),
  ),
  BfClashThemePreset(
    id: 'slate',
    name: 'Slate',
    subtitle: '极客石墨',
    selectionValue: bfclashSlateColor,
    downTintDark: Color(0xFF94A3B8),
    upTintDark: Color(0xFF64748B),
    downTintLight: Color(0xFF334155),
    upTintLight: Color(0xFF64748B),
    textPrimaryDark: Color(0xFFF1F5F9),
    textSecondaryDark: Color(0xFF94A3B8),
    textTertiaryDark: Color(0xFF64748B),
    primaryDark: Color(0xFFCBD5E1),
    backgroundDark: Color(0xFF0F172A),
    cardDark: Color(0xFF1E293B),
    borderDark: Color(0xFF334155),
    primaryLight: Color(0xFF475569),
    backgroundLight: Color(0xFFF8FAFC),
    cardLight: Color(0xFFFFFFFF),
    borderLight: Color(0xFFCBD5E1),
  ),
  BfClashThemePreset(
    id: 'dracula',
    name: 'Dracula',
    subtitle: '霓虹暗紫',
    selectionValue: bfclashDraculaColor,
    downTintDark: Color(0xFFC084FC),
    upTintDark: Color(0xFF38BDF8),
    downTintLight: Color(0xFF9333EA),
    upTintLight: Color(0xFF0284C7),
    textPrimaryDark: Color(0xFFF5F3FF),
    textSecondaryDark: Color(0xFFC4B5FD),
    textTertiaryDark: Color(0xFF8B7DB8),
    primaryDark: Color(0xFFC084FC),
    backgroundDark: Color(0xFF140D24),
    cardDark: Color(0xFF22173B),
    borderDark: Color(0xFF3B2766),
    primaryLight: Color(0xFF9333EA),
    backgroundLight: Color(0xFFFAF5FF),
    cardLight: Color(0xFFFFFFFF),
    borderLight: Color(0xFFDDD6FE),
  ),
  BfClashThemePreset(
    id: 'sakura',
    name: 'Sakura',
    subtitle: '柔和樱霞',
    selectionValue: bfclashSakuraColor,
    downTintDark: Color(0xFFFB7185),
    upTintDark: Color(0xFFF472B6),
    downTintLight: Color(0xFFE11D48),
    upTintLight: Color(0xFF9333EA),
    textPrimaryDark: Color(0xFFFFF1F2),
    textSecondaryDark: Color(0xFFFDA4AF),
    textTertiaryDark: Color(0xFFB37384),
    primaryDark: Color(0xFFFB7185),
    backgroundDark: Color(0xFF1F0C16),
    cardDark: Color(0xFF2F1322),
    borderDark: Color(0xFF4C1D37),
    primaryLight: Color(0xFFE11D48),
    backgroundLight: Color(0xFFFFF1F2),
    cardLight: Color(0xFFFFFFFF),
    borderLight: Color(0xFFFECDD3),
  ),
  BfClashThemePreset(
    id: 'sunset',
    name: 'Sunset',
    subtitle: '落日暖橘',
    selectionValue: bfclashSunsetColor,
    downTintDark: Color(0xFFFB923C),
    upTintDark: Color(0xFFFACC15),
    downTintLight: Color(0xFFEA580C),
    upTintLight: Color(0xFFD97706),
    textPrimaryDark: Color(0xFFFFF7ED),
    textSecondaryDark: Color(0xFFFDBA74),
    textTertiaryDark: Color(0xFFB08463),
    primaryDark: Color(0xFFFB923C),
    backgroundDark: Color(0xFF1C1209),
    cardDark: Color(0xFF2D1A0B),
    borderDark: Color(0xFF49280E),
    primaryLight: Color(0xFFEA580C),
    backgroundLight: Color(0xFFFFF7ED),
    cardLight: Color(0xFFFFFFFF),
    borderLight: Color(0xFFFED7AA),
  ),
  BfClashThemePreset(
    id: 'ocean',
    name: 'Ocean',
    subtitle: '清透海盐',
    selectionValue: bfclashOceanColor,
    downTintDark: Color(0xFF38BDF8),
    upTintDark: Color(0xFF818CF8),
    downTintLight: Color(0xFF0284C7),
    upTintLight: Color(0xFF4F46E5),
    textPrimaryDark: Color(0xFFF0F9FF),
    textSecondaryDark: Color(0xFF7DD3FC),
    textTertiaryDark: Color(0xFF5D8AA8),
    primaryDark: Color(0xFF38BDF8),
    backgroundDark: Color(0xFF061626),
    cardDark: Color(0xFF0C243C),
    borderDark: Color(0xFF163B60),
    primaryLight: Color(0xFF0284C7),
    backgroundLight: Color(0xFFF0F9FF),
    cardLight: Color(0xFFFFFFFF),
    borderLight: Color(0xFFBAE6FD),
  ),
  BfClashThemePreset(
    id: 'obsidian',
    name: 'Obsidian',
    subtitle: '极光黑曜',
    selectionValue: bfclashObsidianColor,
    darkTint: BfClashThemeTint(
      container: Color(0xFF0F1C1F),
      containerHigh: Color(0xFF14262A),
      containerHighest: Color(0xFF1B3339),
      outlineVariant: Color(0xFF24434A),
      secondaryContainer: Color(0xFF12302F),
    ),
    aurora: [Color(0xFF5EEAD4), Color(0xFF818CF8), Color(0xFFE879F9)],
    accent: [Color(0xFF5EEAD4), Color(0xFFA78BFA)],
    downTintDark: Color(0xFF5EEAD4),
    upTintDark: Color(0xFFA78BFA),
    downTintLight: Color(0xFF0D9488),
    upTintLight: Color(0xFF6366F1),
    textPrimaryDark: Color(0xFFE6FBF7),
    textSecondaryDark: Color(0xFF8FD9CF),
    textTertiaryDark: Color(0xFF6BA8A1),
    primaryDark: Color(0xFF5EEAD4),
    backgroundDark: Color(0xFF08080D),
    cardDark: Color(0xFF12121B),
    borderDark: Color(0xFF282B3C),
    primaryLight: Color(0xFF0D9488),
    backgroundLight: Color(0xFFF0FDFA),
    cardLight: Color(0xFFFFFFFF),
    borderLight: Color(0xFF99F6E4),
  ),
  BfClashThemePreset(
    id: 'ember',
    name: 'Ember',
    subtitle: '琥珀余烬',
    selectionValue: bfclashEmberColor,
    darkTint: BfClashThemeTint(
      container: Color(0xFF241708),
      containerHigh: Color(0xFF2C1C0B),
      containerHighest: Color(0xFF3A2611),
      outlineVariant: Color(0xFF4A3118),
      secondaryContainer: Color(0xFF3B2609),
    ),
    aurora: [Color(0xFFF59E0B), Color(0xFFFB923C), Color(0xFFFB7185)],
    accent: [Color(0xFFF59E0B), Color(0xFFFB7185)],
    downTintDark: Color(0xFFF59E0B),
    upTintDark: Color(0xFFFB7185),
    downTintLight: Color(0xFFB45309),
    upTintLight: Color(0xFFE11D48),
    textPrimaryDark: Color(0xFFFDF0DC),
    textSecondaryDark: Color(0xFFC9A882),
    textTertiaryDark: Color(0xFF9C7D5E),
    primaryDark: Color(0xFFF59E0B),
    backgroundDark: Color(0xFF120A05),
    cardDark: Color(0xFF1C1108),
    borderDark: Color(0xFF3A2612),
    primaryLight: Color(0xFFB45309),
    backgroundLight: Color(0xFFFFFBED),
    cardLight: Color(0xFFFFFFFF),
    borderLight: Color(0xFFFDE68A),
  ),
  BfClashThemePreset(
    id: 'neon',
    name: 'Neon',
    subtitle: '霓虹赛博',
    selectionValue: bfclashNeonColor,
    darkTint: BfClashThemeTint(
      container: Color(0xFF0B1720),
      containerHigh: Color(0xFF10202C),
      containerHighest: Color(0xFF162C3C),
      outlineVariant: Color(0xFF1E3A4E),
      secondaryContainer: Color(0xFF0A2A38),
    ),
    aurora: [Color(0xFF22D3EE), Color(0xFF06B6D4), Color(0xFFA78BFA)],
    accent: [Color(0xFF06B6D4), Color(0xFFA78BFA)],
    downTintDark: Color(0xFF22D3EE),
    upTintDark: Color(0xFFA78BFA),
    downTintLight: Color(0xFF0891B2),
    upTintLight: Color(0xFF7C3AED),
    textPrimaryDark: Color(0xFFE0F7FB),
    textSecondaryDark: Color(0xFF8FCBD6),
    textTertiaryDark: Color(0xFF6FA3AE),
    primaryDark: Color(0xFF06B6D4),
    backgroundDark: Color(0xFF070B0F),
    cardDark: Color(0xFF0D1420),
    borderDark: Color(0xFF1A2840),
    primaryLight: Color(0xFF0891B2),
    backgroundLight: Color(0xFFECFEFF),
    cardLight: Color(0xFFFFFFFF),
    borderLight: Color(0xFFA5F3FC),
  ),
];

BfClashThemePreset? bfclashThemePresetFor(Color color) {
  for (final preset in bfclashThemePresets) {
    if (preset.selectionValue == color.toARGB32()) return preset;
  }
  return null;
}

ColorScheme buildBfClashColorScheme({
  required Color color,
  required Brightness brightness,
  required DynamicSchemeVariant variant,
}) {
  final preset = bfclashThemePresetFor(color);
  if (preset == null) {
    final seedScheme = ColorScheme.fromSeed(
      seedColor: color,
      brightness: brightness,
      dynamicSchemeVariant: variant,
    );
    final customOnPrimary =
        ThemeData.estimateBrightnessForColor(seedScheme.primary) ==
            Brightness.light
        ? const Color(0xFF0B0E11)
        : Colors.white;
    return seedScheme.copyWith(
      onPrimary: customOnPrimary,
      primaryContainer: seedScheme.primary,
      onPrimaryContainer: customOnPrimary,
    );
  }
  final background = preset.background(brightness);
  final card = preset.card(brightness);
  final border = preset.border(brightness);
  final primary = preset.primary(brightness);
  final tint = brightness == Brightness.dark ? preset.darkTint : null;
  final lightTint = brightness == Brightness.light ? preset.lightTint : null;
  final onPrimary =
      ThemeData.estimateBrightnessForColor(primary) == Brightness.light
      ? const Color(0xFF0B0E11)
      : Colors.white;
  return ColorScheme.fromSeed(
    seedColor: primary,
    brightness: brightness,
    dynamicSchemeVariant: variant,
  ).copyWith(
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: primary,
    onPrimaryContainer: onPrimary,
    surface: background,
    surfaceContainerLowest: background,
    surfaceContainerLow: lightTint != null
        ? card
        : brightness == Brightness.light
        ? Color.lerp(card, primary, 0.03)
        : card,
    surfaceContainer:
        tint?.container ??
        lightTint?.container ??
        Color.lerp(background, card, 0.72),
    surfaceContainerHigh:
        tint?.containerHigh ??
        lightTint?.containerHigh ??
        Color.lerp(card, border, 0.22),
    surfaceContainerHighest:
        tint?.containerHighest ?? lightTint?.containerHighest ?? border,
    outline: border,
    outlineVariant: tint?.outlineVariant ?? lightTint?.outlineVariant ?? border,
    onSurface: brightness == Brightness.dark ? preset.textPrimaryDark : null,
    onSurfaceVariant: brightness == Brightness.dark
        ? preset.textSecondaryDark
        : null,
    secondaryContainer:
        tint?.secondaryContainer ?? lightTint?.secondaryContainer,
    onSecondaryContainer: tint != null
        ? preset.textSecondaryDark
        : lightTint?.onSecondaryContainer,
  );
}

TextTheme buildBfClashTextTheme({
  required Color color,
  required Brightness brightness,
  required TextTheme base,
}) {
  if (brightness != Brightness.dark) return base;

  // 暗黑模式全局彻底消除生硬惨白：文字色跟随当前预设，
  // 默认沿用冰月白 + 雾感紫蓝灰。
  final preset = bfclashThemePresetFor(color);
  final primaryTextColor = preset?.textPrimaryDark ?? const Color(0xFFEDE9FE);
  final secondaryTextColor =
      preset?.textSecondaryDark ?? const Color(0xFFA5B4FC);
  final tertiaryTextColor = preset?.textTertiaryDark ?? const Color(0xFF8E96B8);

  return base.copyWith(
    displayLarge: base.displayLarge?.copyWith(color: primaryTextColor),
    displayMedium: base.displayMedium?.copyWith(color: primaryTextColor),
    displaySmall: base.displaySmall?.copyWith(color: primaryTextColor),
    headlineLarge: base.headlineLarge?.copyWith(color: primaryTextColor),
    headlineMedium: base.headlineMedium?.copyWith(color: primaryTextColor),
    headlineSmall: base.headlineSmall?.copyWith(color: primaryTextColor),
    titleLarge: base.titleLarge?.copyWith(color: primaryTextColor),
    titleMedium: base.titleMedium?.copyWith(color: primaryTextColor),
    titleSmall: base.titleSmall?.copyWith(color: secondaryTextColor),
    bodyLarge: base.bodyLarge?.copyWith(color: primaryTextColor),
    bodyMedium: base.bodyMedium?.copyWith(color: primaryTextColor),
    bodySmall: base.bodySmall?.copyWith(color: secondaryTextColor),
    labelLarge: base.labelLarge?.copyWith(color: primaryTextColor),
    labelMedium: base.labelMedium?.copyWith(color: secondaryTextColor),
    labelSmall: base.labelSmall?.copyWith(color: tertiaryTextColor),
  );
}

/// 按当前预设构建 [BfClashAccent]。
///
/// 全部 13 套预设及自定义取色在深/浅色模式下均统一启用精密遥测样式骨架，
/// 同时保留原有派对/极光主题的渐变装饰与各自独立色板。
BfClashAccent buildBfClashAccent({
  required Color color,
  required Brightness brightness,
}) {
  final preset = bfclashThemePresetFor(color);
  final defaultGood = brightness == Brightness.dark
      ? const Color(0xFF10B981)
      : const Color(0xFF059669);
  if (preset == null) {
    return BfClashAccent(
      aurora: null,
      accent: null,
      softLabel: brightness == Brightness.dark
          ? Color.lerp(color, Colors.white, 0.45)!
          : color,
      isTelemetry: true,
      preservePresetSurfaces: false,
      downTint: color,
      upTint: Color.lerp(
        color,
        brightness == Brightness.dark
            ? const Color(0xFF94A3B8)
            : const Color(0xFF475569),
        0.55,
      ),
      statusGood: defaultGood,
    );
  }
  if (brightness != Brightness.dark) {
    return BfClashAccent(
      aurora: null,
      accent: null,
      softLabel: preset.primaryLight,
      isTelemetry: true,
      downTint: preset.downTintLight ?? preset.primaryLight,
      upTint:
          preset.upTintLight ??
          Color.lerp(preset.primaryLight, const Color(0xFF475569), 0.55),
      topStripColor: preset.topStripLight,
      sidebarBackground:
          preset.lightTint?.sidebarBackground ??
          Color.lerp(preset.backgroundLight, preset.borderLight, 0.35),
      darkContrastSidebar: preset.lightTint?.darkContrastSidebar ?? false,
      statusGood: preset.statusGoodLight ?? defaultGood,
    );
  }
  return BfClashAccent(
    aurora: preset.aurora,
    accent: preset.accent,
    softLabel: preset.textSecondaryDark,
    isTelemetry: true,
    preservePresetSurfaces: true,
    downTint: preset.downTintDark ?? preset.primaryDark,
    upTint:
        preset.upTintDark ??
        Color.lerp(preset.primaryDark, const Color(0xFF94A3B8), 0.55),
    topStripColor: preset.topStripDark,
    sidebarBackground: Color.lerp(preset.backgroundDark, Colors.black, 0.28),
    statusGood: preset.statusGoodDark ?? defaultGood,
  );
}

ThemeData applyBfClashComponentPolish(ThemeData theme) {
  final accent = theme.extension<BfClashAccent>();
  if (accent == null || !accent.isTelemetry) {
    return theme;
  }
  final scheme = theme.colorScheme;
  return theme.copyWith(
    appBarTheme: theme.appBarTheme.copyWith(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    floatingActionButtonTheme: theme.floatingActionButtonTheme.copyWith(
      shape: AppShape.all(10),
      elevation: 2,
      highlightElevation: 4,
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
    ),
    dialogTheme: theme.dialogTheme.copyWith(
      shape: AppShape.all(14),
      backgroundColor: scheme.surfaceContainerLow,
    ),
    popupMenuTheme: theme.popupMenuTheme.copyWith(
      shape: AppShape.all(10),
      color: scheme.surfaceContainerLow,
    ),
    chipTheme: theme.chipTheme.copyWith(
      shape: AppShape.all(6),
      side: BorderSide(color: scheme.outlineVariant),
    ),
    dividerTheme: theme.dividerTheme.copyWith(
      color: scheme.outlineVariant.withValues(alpha: 0.65),
      thickness: 1,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.onPrimary;
        }
        return scheme.onSurfaceVariant;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.primary;
        }
        return scheme.surfaceContainerHigh;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return Colors.transparent;
        }
        return scheme.outlineVariant;
      }),
    ),
  );
}
