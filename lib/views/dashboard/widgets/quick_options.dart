import 'package:bfclash/common/common.dart';
import 'package:bfclash/providers/config.dart';
import 'package:bfclash/views/config/network.dart';
import 'package:bfclash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _QuickSwitchCard extends StatelessWidget {
  const _QuickSwitchCard({
    required this.label,
    required this.iconData,
    required this.items,
    required this.selector,
    required this.onChanged,
    required this.detail,
    this.height,
  });

  final String label;
  final IconData iconData;
  final List<Widget> items;
  final ProviderListenable<bool> selector;
  final void Function(WidgetRef ref, bool value) onChanged;
  final String Function(BuildContext context, WidgetRef ref, bool value) detail;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height ?? getWidgetHeight(1);
    final expandedLayout = effectiveHeight >= 110;
    return SizedBox(
      height: effectiveHeight,
      child: Consumer(
        builder: (context, ref, _) {
          final isOn = ref.watch(selector);
          final accent = BfClashAccent.of(context);
          final colors = context.colorScheme;
          return CommonCard(
            radius: AppCorner.lg,
            showTopStrip: true,
            isSelected: accent.isTelemetry && isOn,
            onPressed: () {
              showSheet(
                context: context,
                builder: (_) {
                  return AdaptiveSheetScaffold(
                    body: generateListView(generateSection(items: items)),
                    title: label,
                  );
                },
              );
            },
            info: Info(label: label, iconData: iconData),
            child: expandedLayout
                ? Container(
                    padding: baseInfoEdgeInsets.copyWith(
                      top: 0,
                      bottom: 12,
                      right: 14,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                isOn
                                    ? context.appLocalizations.stateOn
                                    : context.appLocalizations.stateOff,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isOn
                                      ? (accent.isTelemetry
                                            ? (accent.statusGood ??
                                                  colors.primary)
                                            : colors.onSurface)
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Switch(
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              value: isOn,
                              onChanged: (value) => onChanged(ref, value),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          detail(context, ref, isOn),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontFeatures: accent.isTelemetry
                                ? const [FontFeature.tabularFigures()]
                                : null,
                          ),
                        ),
                      ],
                    ),
                  )
                : Container(
                    padding: baseInfoEdgeInsets.copyWith(
                      top: 0,
                      bottom: 6,
                      right: 10,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            accent.isTelemetry
                                ? (isOn
                                      ? context.appLocalizations.stateOn
                                      : context.appLocalizations.stateOff)
                                : context.appLocalizations.options,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: accent.isTelemetry
                                ? context.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: isOn
                                        ? (accent.statusGood ?? colors.primary)
                                        : colors.onSurfaceVariant,
                                  )
                                : Theme.of(context).textTheme.titleSmall
                                      ?.adjustSize(-2)
                                      .toLight,
                          ),
                        ),
                        const SizedBox(width: 6),
                        SizedBox(
                          height: 28,
                          child: FittedBox(
                            fit: BoxFit.contain,
                            child: Switch(
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              value: isOn,
                              onChanged: (value) => onChanged(ref, value),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class TUNButton extends StatelessWidget {
  const TUNButton({super.key, this.height});

  final double? height;

  @override
  Widget build(BuildContext context) {
    return _QuickSwitchCard(
      label: context.appLocalizations.tun,
      iconData: Icons.stacked_line_chart,
      items: [
        if (system.isDesktop) const TUNItem(),
        if (system.isMacOS) const AutoSetSystemDnsItem(),
        const TunStackItem(),
      ],
      selector: patchClashConfigProvider.select((state) => state.tun.enable),
      onChanged: (ref, value) {
        ref
            .read(patchClashConfigProvider.notifier)
            .update((state) => state.copyWith.tun(enable: value));
      },
      height: height,
      detail: (context, ref, value) {
        if (!value) return context.appLocalizations.tun;
        final stack = ref.watch(
          patchClashConfigProvider.select((state) => state.tun.stack),
        );
        return 'TUN · ${stack.name}';
      },
    );
  }
}

class SystemProxyButton extends StatelessWidget {
  const SystemProxyButton({super.key, this.height});

  final double? height;

  @override
  Widget build(BuildContext context) {
    return _QuickSwitchCard(
      label: context.appLocalizations.systemProxy,
      iconData: Icons.shuffle,
      items: const [SystemProxyItem(), BypassDomainItem()],
      selector: networkSettingProvider.select((state) => state.systemProxy),
      onChanged: (ref, value) {
        ref
            .read(networkSettingProvider.notifier)
            .update((state) => state.copyWith(systemProxy: value));
      },
      height: height,
      detail: (context, ref, _) {
        final port = ref.watch(
          patchClashConfigProvider.select((state) => state.mixedPort),
        );
        return 'HTTP · 127.0.0.1:$port';
      },
    );
  }
}

class VpnButton extends StatelessWidget {
  const VpnButton({super.key});

  @override
  Widget build(BuildContext context) {
    return _QuickSwitchCard(
      label: 'VPN',
      iconData: Icons.stacked_line_chart,
      items: const [VPNItem(), VpnSystemProxyItem(), TunStackItem()],
      selector: vpnSettingProvider.select((state) => state.enable),
      onChanged: (ref, value) {
        ref
            .read(vpnSettingProvider.notifier)
            .update((state) => state.copyWith(enable: value));
      },
      detail: (context, ref, value) => value ? 'VPN · TUN' : 'VPN',
    );
  }
}
