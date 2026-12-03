import 'package:bfclash/common/common.dart';
import 'package:bfclash/enum/enum.dart';
import 'package:bfclash/models/models.dart';
import 'package:bfclash/providers/providers.dart';
import 'package:bfclash/state.dart';
import 'package:bfclash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProxyCard extends ConsumerWidget {
  final String groupName;
  final Proxy proxy;
  final GroupType groupType;
  final ProxyCardType type;
  final String? testUrl;

  const ProxyCard({
    super.key,
    required this.groupName,
    required this.testUrl,
    required this.proxy,
    required this.groupType,
    required this.type,
  });

  Measure get measure => globalState.measure;

  void _handleTestCurrentDelay(WidgetRef ref) {
    ref
        .read(proxiesActionProvider.notifier)
        .proxyDelayTest(proxy, testUrl, groupName);
  }

  Widget _buildDelayText() {
    return Consumer(
      builder: (context, ref, _) {
        final manual = ref.watch(
          manualDelayResultProvider(
            groupName: groupName,
            proxyName: proxy.name,
            testUrl: testUrl,
          ),
        );
        final automatic = ref.watch(
          delayProvider(proxyName: proxy.name, testUrl: testUrl),
        );
        final delay = manual?.value ?? automatic;
        final pending = ref.watch(
          delayTestPendingProvider(
            groupName: groupName,
            proxyName: proxy.name,
            testUrl: testUrl,
          ),
        );
        final l10n = context.appLocalizations;
        final isTelemetry = BfClashAccent.of(context).isTelemetry;
        final onTap = pending ? null : () => _handleTestCurrentDelay(ref);
        if (pending) {
          return _DelayBadge(
            tooltip: l10n.delayTest,
            label: l10n.delayTesting,
            color: context.colorScheme.onSurfaceVariant,
            isTelemetry: isTelemetry,
            icon: SizedBox(
              height: 14,
              width: 14,
              child: FittedBox(
                child: CommonCircleLoading(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            onTap: onTap,
          );
        }
        if (delay == null) {
          return _DelayBadge(
            tooltip: l10n.delayTest,
            label: l10n.delayTest,
            color: context.colorScheme.onSurfaceVariant,
            isTelemetry: isTelemetry,
            icon: Icon(
              Icons.bolt,
              size: 14,
              color: context.colorScheme.onSurfaceVariant,
            ),
            onTap: onTap,
          );
        }
        final failure = switch (manual?.failure) {
          'http_status' => 'HTTP ${manual?.httpStatus ?? '—'}',
          'timeout' => l10n.timeout,
          'queue_timeout' => l10n.delayQueueTimeout,
          'dns' => l10n.delayDnsFailure,
          'certificate' => l10n.delayCertificateFailure,
          'handshake' => l10n.delayHandshakeFailure,
          'missing' => l10n.delayNodeMissing,
          'core_unavailable' => l10n.delayCoreUnavailable,
          'canceled' => l10n.cancel,
          _ => l10n.retry,
        };
        final expected = manual?.expectedStatus;
        final details = expected != null && manual?.failure == 'http_status'
            ? l10n.delayHttpExpected(failure, expected)
            : failure;
        final color = getDelayColor(delay, Theme.of(context).brightness);
        final manualDetails = delay > 0
            ? '${l10n.delayTest} · $delay ms'
            : details;
        final automaticDetails = automatic == null
            ? null
            : '${l10n.auto} · ${automatic > 0 ? '$automatic ms' : l10n.retry}';
        return _DelayBadge(
          tooltip: manual != null && automaticDetails != null
              ? '$manualDetails\n$automaticDetails'
              : delay > 0
              ? l10n.delayTest
              : details,
          label: delay > 0 ? '$delay ms' : failure,
          color: color,
          isTelemetry: isTelemetry,
          icon: isTelemetry && delay > 0
              ? _SignalStrengthBars(delay: delay, color: color)
              : Icon(
                  delay > 0 ? Icons.bolt : Icons.refresh,
                  size: 14,
                  color: color,
                ),
          onTap: onTap,
        );
      },
    );
  }

  Widget _buildProxyNameText(BuildContext context) {
    final textStyle = context.textTheme.bodyMedium?.copyWith(
      color: context.colorScheme.onSurface,
      fontWeight: FontWeight.w600,
    );
    if (type == ProxyCardType.min) {
      return SizedBox(
        height: measure.bodyMediumHeight * 1,
        child: EmojiText(
          proxy.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textStyle,
        ),
      );
    } else {
      return SizedBox(
        height: measure.bodyMediumHeight * 2,
        child: EmojiText(
          proxy.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textStyle,
        ),
      );
    }
  }

  Future<void> _changeProxy(WidgetRef ref) async {
    final isComputedSelected = groupType.isComputedSelected;
    final isSelector = groupType == GroupType.Selector;
    if (isComputedSelected || isSelector) {
      final currentProxyName = ref.read(proxyNameProvider(groupName));
      final nextProxyName = switch (isComputedSelected) {
        true => currentProxyName == proxy.name ? '' : proxy.name,
        false => proxy.name,
      };
      ref
          .read(proxiesActionProvider.notifier)
          .changeProxyDebounce(groupName, nextProxyName);
      return;
    }
    dialogs.showNotifier(
      currentAppLocalizations.notSelectedTip,
      level: MessageLevel.warning,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final measure = globalState.measure;
    final delayText = _buildDelayText();
    final proxyNameText = _buildProxyNameText(context);
    return Stack(
      children: [
        Consumer(
          builder: (_, ref, child) {
            final selectedProxyName = ref.watch(
              selectedProxyNameProvider(groupName),
            );
            final selected = selectedProxyName == proxy.name;
            final accent = BfClashAccent.of(context);
            final card = CommonCard(
              radius: AppCorner.lg,
              key: key,
              onPressed: () {
                _changeProxy(ref);
              },
              isSelected: selected,
              child: child!,
            );
            if (!selected ||
                !accent.isTelemetry ||
                groupType.isComputedSelected) {
              return card;
            }
            final dotColor = accent.statusGood ?? context.colorScheme.primary;
            return Stack(
              children: [
                card,
                Positioned(
                  top: 8,
                  right: 8,
                  child: IgnorePointer(
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dotColor,
                        boxShadow: [
                          BoxShadow(
                            color: dotColor.withValues(alpha: 0.55),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
          child: Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                proxyNameText,
                const SizedBox(height: 8),
                if (type == ProxyCardType.expand) ...[
                  SizedBox(
                    height: measure.bodySmallHeight,
                    child: _ProxyDesc(proxy: proxy),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(flex: 1, child: _ProxyTypeTag(type: proxy.type)),
                      const SizedBox(width: 6),
                      Flexible(flex: 2, child: delayText),
                    ],
                  ),
                ] else
                  SizedBox(
                    height: measure.bodySmallHeight < 26.0
                        ? 26.0
                        : measure.bodySmallHeight,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Flexible(
                          flex: 1,
                          child: _ProxyTypeTag(type: proxy.type),
                        ),
                        const SizedBox(width: 6),
                        Flexible(flex: 2, child: delayText),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (groupType.isComputedSelected)
          Positioned(
            top: 0,
            right: 0,
            child: _ProxyComputedMark(groupName: groupName, proxy: proxy),
          ),
      ],
    );
  }
}

class _ProxyDesc extends ConsumerWidget {
  final Proxy proxy;

  const _ProxyDesc({required this.proxy});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final desc = ref.watch(proxyDescProvider(proxy));
    if (BfClashAccent.of(context).isTelemetry && desc == proxy.type) {
      return const SizedBox.shrink();
    }
    return EmojiText(
      desc,
      overflow: TextOverflow.ellipsis,
      style: context.textTheme.bodySmall?.copyWith(
        color: context.textTheme.bodySmall?.color?.opacity80,
      ),
    );
  }
}

class _ProxyComputedMark extends ConsumerWidget {
  final String groupName;
  final Proxy proxy;

  const _ProxyComputedMark({required this.groupName, required this.proxy});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proxyName = ref.watch(proxyNameProvider(groupName));
    if (proxyName != proxy.name) {
      return const SizedBox();
    }
    return Container(
      alignment: Alignment.topRight,
      margin: const EdgeInsets.all(8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.secondaryContainer,
        ),
        child: const SelectIcon(),
      ),
    );
  }
}

class _ProxyTypeTag extends StatelessWidget {
  const _ProxyTypeTag({required this.type});

  final String type;

  static String _shortProtocol(String raw) {
    final normalized = raw.trim().toLowerCase().replaceAll(
      RegExp(r'[\s_-]+'),
      '',
    );
    return switch (normalized) {
      'hysteria2' => 'HY2',
      'hysteria' => 'HY',
      'shadowsocks' => 'SS',
      'shadowsocksr' => 'SSR',
      'shadowtls' => 'STLS',
      'wireguard' => 'WG',
      'urltest' => 'AUTO',
      'loadbalance' => 'LB',
      'selector' => 'SELECT',
      'compatible' => 'COMPAT',
      _ => raw.trim().toUpperCase(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isTelemetry = BfClashAccent.of(context).isTelemetry;
    final colors = context.colorScheme;
    final displayText = isTelemetry ? _shortProtocol(type) : type;
    final label = TooltipText(
      text: Text(
        displayText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style:
            (isTelemetry
                    ? context.textTheme.labelSmall
                    : context.textTheme.bodySmall)
                ?.copyWith(
                  fontSize: isTelemetry ? 10.5 : null,
                  overflow: TextOverflow.ellipsis,
                  fontWeight: isTelemetry ? FontWeight.w700 : null,
                  letterSpacing: isTelemetry ? 0.2 : null,
                  color: colors.onSurfaceVariant.opacity80,
                ),
      ),
    );
    if (!isTelemetry) return label;
    return Tooltip(
      message: type,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        child: label,
      ),
    );
  }
}

class _SignalStrengthBars extends StatelessWidget {
  const _SignalStrengthBars({required this.delay, required this.color});

  final int delay;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final activeBars = delay < 180 ? 4 : (delay < 350 ? 3 : 2);
    final inactiveColor = context.colorScheme.outlineVariant;
    return SizedBox(
      width: 12,
      height: 11,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 1; i <= 4; i++)
            Container(
              width: 2,
              height: 2.0 + i * 2.1,
              decoration: BoxDecoration(
                color: i <= activeBars ? color : inactiveColor,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
        ],
      ),
    );
  }
}

class _DelayBadge extends StatefulWidget {
  const _DelayBadge({
    required this.tooltip,
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
    this.isTelemetry = false,
  });

  final String tooltip;
  final String label;
  final Color color;
  final Widget icon;
  final VoidCallback? onTap;
  final bool isTelemetry;

  @override
  State<_DelayBadge> createState() => _DelayBadgeState();
}

class _DelayBadgeState extends State<_DelayBadge> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.onTap != null;
    final hovered = _hovering && active;
    final surface = Color.alphaBlend(
      widget.color.withValues(alpha: hovered ? 0.16 : 0.1),
      context.colorScheme.surfaceContainerHigh,
    );
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: active ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: active
            ? (_) {
                setState(() => _hovering = true);
              }
            : null,
        onExit: active
            ? (_) {
                setState(() => _hovering = false);
              }
            : null,
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            height: 26,
            padding: widget.isTelemetry
                ? const EdgeInsets.only(left: 6, right: 8)
                : const EdgeInsets.only(left: 8, right: 10),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(widget.isTelemetry ? 6 : 999),
              border: Border.all(
                color: widget.color.withValues(alpha: hovered ? 0.7 : 0.4),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                widget.icon,
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: widget.color,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
