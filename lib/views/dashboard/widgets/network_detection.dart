import 'package:bfclash/common/common.dart';
import 'package:bfclash/enum/enum.dart';
import 'package:bfclash/providers/app.dart';
import 'package:bfclash/state.dart';
import 'package:bfclash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ip_address_text.dart';

class HideNetworkDetectionIpNotifier extends Notifier<bool> {
  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    final hide = await preferences.getHideNetworkDetectionIp();
    if (state != hide) {
      state = hide;
    }
  }

  Future<void> toggle() async {
    final next = !state;
    state = next;
    await preferences.setHideNetworkDetectionIp(next);
  }
}

final hideNetworkDetectionIpProvider =
    NotifierProvider<HideNetworkDetectionIpNotifier, bool>(
      HideNetworkDetectionIpNotifier.new,
    );

class NetworkDetection extends ConsumerStatefulWidget {
  const NetworkDetection({super.key, this.height});

  final double? height;

  @override
  ConsumerState<NetworkDetection> createState() => _NetworkDetectionState();
}

class _NetworkDetectionState extends ConsumerState<NetworkDetection> {
  String _countryCodeToEmoji(String countryCode) {
    final String code = countryCode.toUpperCase();
    if (code.length != 2) {
      return countryCode;
    }
    final int firstLetter = code.codeUnitAt(0) - 0x41 + 0x1F1E6;
    final int secondLetter = code.codeUnitAt(1) - 0x41 + 0x1F1E6;
    return String.fromCharCode(firstLetter) + String.fromCharCode(secondLetter);
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final networkDetection = ref.watch(networkDetectionProvider);
    final hideIp = ref.watch(hideNetworkDetectionIpProvider);
    final ipInfo = networkDetection.ipInfo;
    final isLoading = networkDetection.isLoading;
    final emojiTextStyle = context.textTheme.titleMedium?.toLight.copyWith(
      fontFamily: FontFamily.twEmoji.value,
    );
    final titleTextStyle = context.colorScheme.onSurfaceVariant;
    final descTextStyle = context.textTheme.titleSmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    return SizedBox(
      height: widget.height ?? getWidgetHeight(1),
      child: CommonCard(
        radius: AppCorner.lg,
        showTopStrip: true,
        onPressed: () {
          ref.read(networkDetectionProvider.notifier).startCheck();
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              height: globalState.measure.titleMediumHeight + 16,
              padding: baseInfoEdgeInsets.copyWith(bottom: 0),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  ipInfo != null
                      ? Text(
                          _countryCodeToEmoji(ipInfo.countryCode),
                          style: emojiTextStyle,
                        )
                      : Icon(Icons.network_check, color: titleTextStyle),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 1,
                    // Scale instead of clipping so the full label stays
                    // readable inside narrow dashboard tiles.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        appLocalizations.networkDetection,
                        maxLines: 1,
                        style: descTextStyle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  AspectRatio(
                    aspectRatio: 1,
                    child: IconButton(
                      tooltip: appLocalizations.tip,
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        dialogs.showMessage(
                          title: appLocalizations.tip,
                          message: TextSpan(
                            text: appLocalizations.detectionTip,
                          ),
                          cancelable: false,
                        );
                      },
                      icon: Icon(
                        size: 16.ap,
                        Icons.info_outline,
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  AspectRatio(
                    aspectRatio: 1,
                    child: IconButton(
                      tooltip: appLocalizations.actionView,
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        ref
                            .read(hideNetworkDetectionIpProvider.notifier)
                            .toggle();
                      },
                      icon: Icon(
                        size: 16.ap,
                        hideIp
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: baseInfoEdgeInsets.copyWith(top: 0),
              child: SizedBox(
                height: globalState.measure.bodyMediumHeight + 2,
                child: FadeThroughBox(
                  child: ipInfo != null
                      ? Builder(
                          builder: (context) {
                            final accent = BfClashAccent.of(context);
                            final displayIp = hideIp
                                ? (ipInfo.ip.contains(':')
                                      ? '****:****:****:****'
                                      : '***.***.***.***')
                                : ipInfo.ip;
                            if (accent.enabled) {
                              return IpAddressText(
                                address: displayIp,
                                child: GradientText(
                                  displayIp,
                                  style: context.textTheme.bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.bold)
                                      .adjustSize(1),
                                  gradient: LinearGradient(
                                    colors: accent.aurora!,
                                  ),
                                  maxLines: 1,
                                ),
                              );
                            }
                            return IpAddressText(
                              address: displayIp,
                              child: Text(
                                displayIp,
                                style:
                                    (accent.isTelemetry
                                            ? context.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    color: context
                                                        .colorScheme
                                                        .onSurface,
                                                    fontWeight: FontWeight.w700,
                                                    fontFeatures: const [
                                                      FontFeature.tabularFigures(),
                                                    ],
                                                  )
                                            : context
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.toLight)
                                        ?.adjustSize(1),
                                maxLines: 1,
                              ),
                            );
                          },
                        )
                      : isLoading == false && ipInfo == null
                      ? Text(
                          'Timeout',
                          style: context.textTheme.bodyMedium
                              ?.copyWith(color: Colors.red)
                              .adjustSize(1),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : Container(
                          padding: const EdgeInsets.all(2),
                          child: const AspectRatio(
                            aspectRatio: 1,
                            child: CommonCircleLoading(),
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
