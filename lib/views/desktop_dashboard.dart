import 'package:bfclash/common/common.dart';
import 'package:bfclash/common/desktop_style.dart';
import 'package:bfclash/enum/enum.dart';
import 'package:bfclash/models/models.dart' show Group, TrafficShowExt;
import 'package:bfclash/providers/providers.dart' hide NetworkDetection;
import 'package:bfclash/state.dart';
import 'package:bfclash/views/dashboard/widgets/core_status_button.dart';
import 'package:bfclash/views/backup_and_restore.dart';
import 'package:bfclash/views/sub_store.dart';
import 'package:bfclash/views/dashboard/widgets/network_speed.dart';
import 'package:bfclash/views/dashboard/widgets/network_detection.dart';
import 'package:bfclash/views/dashboard/widgets/intranet_ip.dart';
import 'package:bfclash/views/dashboard/widgets/outbound_mode.dart';
import 'package:bfclash/views/dashboard/widgets/quick_options.dart';
import 'package:bfclash/views/dashboard/widgets/traffic_usage.dart';
import 'package:bfclash/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DesktopDashboardView extends ConsumerWidget {
  const DesktopDashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final running = ref.watch(isStartProvider);
    final connected = ref.watch(coreStatusProvider) == CoreStatus.connected;
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 840;
          final tiles = constraints.maxWidth >= 1080;
          const tileHeight = 124.0;
          // 统一网格：所有列间距一致，左列（连接控制台 / 流量统计）同宽，
          // 保证最大化时三行的竖向接缝对齐。
          const gutter = 16.0;
          final sideWidth = (constraints.maxWidth * 0.30).clamp(300.0, 420.0);
          const controls = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutboundModeV2(height: tileHeight),
              SizedBox(height: gutter),
              Row(
                children: [
                  Expanded(child: SystemProxyButton(height: tileHeight)),
                  SizedBox(width: gutter),
                  Expanded(child: TUNButton(height: tileHeight)),
                ],
              ),
            ],
          );
          const quickAccess = KeyedSubtree(
            key: ValueKey('desktop-quick-access'),
            child: _DesktopQuickAccessPanel(),
          );
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1680),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
                children: [
                  const _DesktopHeader(),
                  const SizedBox(height: 24),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: sideWidth,
                          child: _DesktopConnectionCard(
                            running: running,
                            connected: connected,
                          ),
                        ),
                        const SizedBox(width: gutter),
                        const Expanded(
                          child: NetworkSpeed(height: 380, showRates: true),
                        ),
                      ],
                    )
                  else ...[
                    _DesktopConnectionCard(
                      running: running,
                      connected: connected,
                    ),
                    const SizedBox(height: gutter),
                    const NetworkSpeed(height: 320, showRates: true),
                  ],
                  if (tiles) ...[
                    const SizedBox(height: gutter),
                    if (BfClashAccent.of(context).isTelemetry)
                      const Row(
                        children: [
                          Expanded(child: OutboundModeV2(height: tileHeight)),
                          SizedBox(width: 12),
                          Expanded(
                            child: SystemProxyButton(height: tileHeight),
                          ),
                          SizedBox(width: 12),
                          Expanded(child: TUNButton(height: tileHeight)),
                          SizedBox(width: 12),
                          Expanded(child: NetworkDetection(height: tileHeight)),
                          SizedBox(width: 12),
                          Expanded(child: IntranetIP(height: tileHeight)),
                        ],
                      )
                    else
                      const _DesktopControlStrip(
                        children: [
                          Expanded(child: OutboundModeV2(height: tileHeight)),
                          VerticalDivider(width: 1, indent: 16, endIndent: 16),
                          Expanded(
                            child: SystemProxyButton(height: tileHeight),
                          ),
                          VerticalDivider(width: 1, indent: 16, endIndent: 16),
                          Expanded(child: TUNButton(height: tileHeight)),
                          VerticalDivider(width: 1, indent: 16, endIndent: 16),
                          Expanded(child: NetworkDetection(height: tileHeight)),
                          VerticalDivider(width: 1, indent: 16, endIndent: 16),
                          Expanded(child: IntranetIP(height: tileHeight)),
                        ],
                      ),
                    const SizedBox(height: gutter),
                    // 流量统计与工具等高：stretch 使两卡底边始终对齐。
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: sideWidth,
                            child: const TrafficUsage(),
                          ),
                          const SizedBox(width: gutter),
                          const Expanded(child: quickAccess),
                        ],
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: gutter),
                    controls,
                    const SizedBox(height: gutter),
                    if (wide)
                      const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: NetworkDetection(height: tileHeight)),
                          SizedBox(width: gutter),
                          Expanded(child: IntranetIP(height: tileHeight)),
                        ],
                      )
                    else ...[
                      const NetworkDetection(),
                      const SizedBox(height: gutter),
                      const IntranetIP(),
                    ],
                    const SizedBox(height: gutter),
                    if (wide)
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              width: sideWidth,
                              child: const TrafficUsage(),
                            ),
                            const SizedBox(width: gutter),
                            const Expanded(child: quickAccess),
                          ],
                        ),
                      )
                    else ...[
                      const TrafficUsage(),
                      const SizedBox(height: gutter),
                      quickAccess,
                    ],
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Page header: title with subtitle on the left, status capsule and the
/// refresh / update actions on the right, mirroring the prototype.
class _DesktopHeader extends ConsumerWidget {
  const _DesktopHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = context.appLocalizations;
    return LayoutBuilder(
      builder: (context, constraints) {
        final showRates = constraints.maxWidth >= 760;
        final title = Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                labels.dashboard,
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                labels.dashboardSubtitle,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
        final isTelemetry = BfClashAccent.of(context).isTelemetry;
        final refreshButton = OutlinedButton.icon(
          onPressed: () =>
              ref.read(networkDetectionProvider.notifier).startCheck(),
          style: OutlinedButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            side: BorderSide(color: context.colorScheme.outlineVariant),
            foregroundColor: context.colorScheme.onSurface,
            shape: isTelemetry ? AppShape.all(8) : null,
          ),
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(labels.refresh),
        );
        final updateButton = FilledButton.icon(
          onPressed: () async {
            await globalState.safeRun(() async {
              final data = await request.checkForUpdate();
              if (!context.mounted) return;
              await ref
                  .read(commonActionProvider.notifier)
                  .checkUpdateResultHandle(data: data, isUser: true);
            }, title: labels.checkUpdate);
          },
          style: FilledButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: isTelemetry ? AppShape.all(8) : null,
          ),
          icon: const Icon(Icons.system_update_alt_rounded, size: 18),
          label: Text(labels.checkUpdate),
        );
        if (constraints.maxWidth >= 1000) {
          return Row(
            children: [
              title,
              const SizedBox(width: 16),
              _DesktopStatusCapsule(showRates: showRates),
              const SizedBox(width: 12),
              refreshButton,
              const SizedBox(width: 8),
              updateButton,
            ],
          );
        }
        return Column(
          children: [
            Row(
              children: [
                title,
                const SizedBox(width: 12),
                const _DesktopStatusCapsule(showRates: false),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [refreshButton, const SizedBox(width: 8), updateButton],
            ),
          ],
        );
      },
    );
  }
}

/// Pill in the dashboard header: core status plus the live up/down rates
/// streamed by [trafficsProvider], mirroring the prototype's header strip.
class _DesktopStatusCapsule extends ConsumerWidget {
  const _DesktopStatusCapsule({required this.showRates});

  final bool showRates;

  static const _online = Color(0xFF34D399);
  static const _warning = Color(0xFFFBBF24);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = context.appLocalizations;
    final colors = context.colorScheme;
    final accent = BfClashAccent.of(context);
    final isTelemetry = accent.isTelemetry;
    final status = ref.watch(coreStatusProvider);
    final running = ref.watch(isStartProvider);

    late final String label;
    late final Color tone;
    if (status == CoreStatus.connecting) {
      label = labels.connecting;
      tone = _warning;
    } else if (!running) {
      label = labels.proxyStopped;
      tone = colors.onSurfaceVariant;
    } else if (status == CoreStatus.connected) {
      label = labels.proxyRunning;
      tone = accent.statusGood ?? _online;
    } else {
      label = labels.disconnected;
      tone = _warning;
    }

    final traffic = ref.watch(trafficsProvider).list.lastOrNull;
    final active = running && status == CoreStatus.connected;
    final downTint = accent.downTint ?? kDashboardDownTint;
    final upTint = accent.upTint ?? kDashboardUpTint;

    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(isTelemetry ? 8 : 20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: tone,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: tone.withValues(alpha: active ? 0.55 : 0.2),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Text(
            label,
            style: context.textTheme.labelMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (showRates) ...[
            const SizedBox(width: 12),
            Container(width: 1, height: 16, color: colors.outlineVariant),
            const SizedBox(width: 12),
            _RateText(
              icon: Icons.south_rounded,
              tint: downTint,
              value: traffic?.down,
            ),
            const SizedBox(width: 12),
            _RateText(
              icon: Icons.north_rounded,
              tint: upTint,
              value: traffic?.up,
            ),
          ],
        ],
      ),
    );
  }
}

class _RateText extends StatelessWidget {
  const _RateText({required this.icon, required this.tint, this.value});

  final IconData icon;
  final Color tint;
  final num? value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final muted = colors.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: value == null ? muted : tint),
        const SizedBox(width: 4),
        Text(
          value == null ? '—' : '${value!.shortTraffic.show}/s',
          style: context.textTheme.labelMedium?.copyWith(
            color: colors.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// The left "connection console" card: big power toggle, current node and
/// runtime / mode / port summary, following the prototype layout.
class _DesktopConnectionCard extends ConsumerWidget {
  const _DesktopConnectionCard({
    required this.running,
    required this.connected,
  });

  final bool running;
  final bool connected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels = context.appLocalizations;
    final colors = context.colorScheme;
    final accent = BfClashAccent.of(context);
    final active = connected && running;
    final runtime = ref.watch(runTimeProvider);
    final connecting = ref.watch(coreStatusProvider) == CoreStatus.connecting;
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    final port = ref.watch(patchClashConfigProvider.select((s) => s.mixedPort));
    if (accent.isTelemetry) {
      final statusTone = connecting
          ? const Color(0xFFFBBF24)
          : active
          ? (accent.statusGood ?? const Color(0xFF10B981))
          : colors.onSurfaceVariant;
      final statusText = connecting
          ? 'TUNNEL · SYNC'
          : active
          ? 'TUNNEL · ACTIVE'
          : 'TUNNEL · IDLE';
      final dotColor = colors.onSurfaceVariant.withValues(
        alpha: Theme.brightnessOf(context) == Brightness.dark ? 0.13 : 0.15,
      );
      return SizedBox(
        height: 380,
        child: CommonCard(
          showTopStrip: true,
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: TelemetryDotGridPainter(color: dotColor),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusTone.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: statusTone.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: statusTone,
                                  shape: BoxShape.circle,
                                  boxShadow: active || connecting
                                      ? [
                                          BoxShadow(
                                            color: statusTone.withValues(
                                              alpha: 0.55,
                                            ),
                                            blurRadius: 6,
                                          ),
                                        ]
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Text(
                                statusText,
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: statusTone,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        const CoreStatusButton(),
                      ],
                    ),
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: active
                                      ? [
                                          BoxShadow(
                                            color: colors.primary.withValues(
                                              alpha: 0.28,
                                            ),
                                            blurRadius: 18,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: IconButton.filled(
                                  tooltip: running ? labels.stop : labels.start,
                                  onPressed: connecting
                                      ? null
                                      : () => ref
                                            .read(commonActionProvider.notifier)
                                            .toggleRunning(),
                                  style: IconButton.styleFrom(
                                    fixedSize: const Size.square(76),
                                    backgroundColor: active
                                        ? colors.primary
                                        : colors.surfaceContainerHigh,
                                    foregroundColor: active
                                        ? colors.onPrimary
                                        : colors.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      side: active
                                          ? BorderSide.none
                                          : BorderSide(
                                              color: colors.outlineVariant,
                                              width: 1.5,
                                            ),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.power_settings_new_rounded,
                                    size: 34,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                runtime == null
                                    ? '00:00:00'
                                    : getTimeText(runtime),
                                style: context.textTheme.headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.6,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                connecting
                                    ? labels.connecting
                                    : active
                                    ? labels.connected
                                    : labels.proxyStopped,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: statusTone,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHigh.withValues(
                          alpha: 0.7,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: active
                          ? const _DesktopCurrentNodeRow()
                          : Text(
                              labels.start,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                    ),
                    const SizedBox(height: 12),
                    Divider(
                      height: 1,
                      color: colors.outlineVariant.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _ConsoleStat(
                            label: labels.runtimeLabel,
                            value: runtime == null ? '—' : getTimeText(runtime),
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 24,
                          color: colors.outlineVariant.withValues(alpha: 0.6),
                        ),
                        Expanded(
                          child: _ConsoleStat(
                            label: labels.outboundMode,
                            value: mode.label,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 24,
                          color: colors.outlineVariant.withValues(alpha: 0.6),
                        ),
                        Expanded(
                          child: _ConsoleStat(
                            label: labels.portLabel,
                            value: ':$port',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    return SizedBox(
      height: 380,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          gradient: desktopAccentGradient(context),
          shape: AppShape.lg,
        ),
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: CommonCard(
            radius: AppCorner.lg,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: InfoHeader(
                          padding: EdgeInsets.zero,
                          info: Info(
                            label: labels.connectionConsole,
                            iconData: Icons.lan_rounded,
                          ),
                        ),
                      ),
                      const CoreStatusButton(),
                    ],
                  ),
                  const Spacer(),
                  Center(
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        gradient: desktopAccentGradient(context),
                        shape: const CircleBorder(),
                        shadows: [
                          BoxShadow(
                            color: colors.primary.withValues(alpha: 0.35),
                            blurRadius: 28,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: IconButton.filled(
                          tooltip: running ? labels.stop : labels.start,
                          onPressed: connecting
                              ? null
                              : () => ref
                                    .read(commonActionProvider.notifier)
                                    .toggleRunning(),
                          style: IconButton.styleFrom(
                            fixedSize: const Size.square(112),
                            backgroundColor: colors.surfaceContainerLow,
                            foregroundColor: colors.primary,
                            shape: const CircleBorder(),
                          ),
                          icon: const Icon(
                            Icons.power_settings_new_rounded,
                            size: 46,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    connecting
                        ? labels.connecting
                        : active
                        ? labels.connected
                        : labels.proxyStopped,
                    textAlign: TextAlign.center,
                    style: context.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (active)
                    const _DesktopCurrentNodeRow()
                  else
                    Text(
                      labels.start,
                      textAlign: TextAlign.center,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  const Spacer(),
                  Divider(
                    height: 1,
                    color: colors.outlineVariant.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ConsoleStat(
                          label: labels.runtimeLabel,
                          value: runtime == null ? '—' : getTimeText(runtime),
                        ),
                      ),
                      Expanded(
                        child: _ConsoleStat(
                          label: labels.outboundMode,
                          value: mode.label,
                        ),
                      ),
                      Expanded(
                        child: _ConsoleStat(
                          label: labels.portLabel,
                          value: ':$port',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConsoleStat extends StatelessWidget {
  const _ConsoleStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.labelSmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _DesktopCurrentNodeRow extends ConsumerWidget {
  const _DesktopCurrentNodeRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colorScheme;
    final groups = ref.watch(currentGroupsStateProvider).value;
    Group? selector;
    for (final group in groups) {
      if (group.type == GroupType.Selector) {
        selector = group;
        break;
      }
    }
    final node = selector?.now;
    if (node == null || node.isEmpty) {
      return const SizedBox.shrink();
    }
    final delay = ref.watch(delayProvider(proxyName: node));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              node,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          if (delay != null) ...[
            const SizedBox(width: 8),
            DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.primary.withValues(alpha: 0.14),
                shape: AppShape.full,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Text(
                  '$delay ms',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DesktopQuickAccessPanel extends ConsumerWidget {
  const _DesktopQuickAccessPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final isTelemetry = BfClashAccent.of(context).isTelemetry;

    return CommonCard(
      showTopStrip: true,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isTelemetry)
              Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: context.colorScheme.primary.withValues(
                        alpha: 0.12,
                      ),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Icon(
                      Icons.build_circle_outlined,
                      size: 14,
                      color: context.colorScheme.primary,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      appLocalizations.tools,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.25,
                      ),
                    ),
                  ),
                ],
              )
            else
              Text(
                appLocalizations.tools,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _QuickTool(
                  avatar: const Icon(Icons.system_update, size: 24),
                  label: Text(appLocalizations.checkUpdate),
                  onPressed: () async {
                    await globalState.safeRun(() async {
                      final data = await request.checkForUpdate();
                      if (!context.mounted) return;
                      await ref
                          .read(commonActionProvider.notifier)
                          .checkUpdateResultHandle(data: data, isUser: true);
                    }, title: appLocalizations.checkUpdate);
                  },
                ),
                _QuickTool(
                  avatar: const Icon(Icons.cloud_sync, size: 24),
                  label: Text(appLocalizations.backupAndRestore),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const BackupAndRestore(),
                      ),
                    );
                  },
                ),
                _QuickTool(
                  avatar: const Icon(Icons.hub, size: 24),
                  label: Text(appLocalizations.subStoreTitle),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SubStoreView(),
                      ),
                    );
                  },
                ),
                _QuickTool(
                  avatar: const Icon(Icons.view_timeline, size: 24),
                  label: Text(appLocalizations.requests),
                  onPressed: () {
                    ref
                        .read(currentPageLabelProvider.notifier)
                        .toPage(PageLabel.requests);
                  },
                ),
                _QuickTool(
                  avatar: const Icon(Icons.ballot, size: 24),
                  label: Text(appLocalizations.connections),
                  onPressed: () {
                    ref
                        .read(currentPageLabelProvider.notifier)
                        .toPage(PageLabel.connections);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DesktopControlStrip extends StatelessWidget {
  const _DesktopControlStrip({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 124,
      child: Material(
        color: theme.colorScheme.surfaceContainerLow,
        shape: AppShape.lg.copyWith(
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              surfaceContainerHighest: theme.colorScheme.surfaceContainerLow,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}

class _QuickTool extends StatelessWidget {
  const _QuickTool({
    required this.avatar,
    required this.label,
    required this.onPressed,
  });
  final Widget avatar;
  final Widget label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isTelemetry = BfClashAccent.of(context).isTelemetry;
    return ActionChip(
      shape: isTelemetry ? AppShape.all(8) : null,
      backgroundColor: isTelemetry
          ? context.colorScheme.surfaceContainerHigh
          : null,
      side: isTelemetry
          ? BorderSide(color: context.colorScheme.outlineVariant)
          : null,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      onPressed: onPressed,
      label: SizedBox(
        width: 76,
        height: 40 + MediaQuery.textScalerOf(context).scale(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconTheme.merge(
              data: IconThemeData(size: 24, color: context.colorScheme.primary),
              child: avatar,
            ),
            const SizedBox(height: 10),
            DefaultTextStyle.merge(
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              child: label,
            ),
          ],
        ),
      ),
    );
  }
}
