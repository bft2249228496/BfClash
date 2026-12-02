import 'dart:async';

import 'package:bfclash/common/common.dart';
import 'package:bfclash/common/desktop_style.dart';
import 'package:bfclash/common/permission.dart';
import 'package:bfclash/common/system_dns.dart';
import 'package:bfclash/enum/enum.dart';
import 'package:bfclash/manager/window_manager.dart';
import 'package:bfclash/models/models.dart';
import 'package:bfclash/providers/providers.dart';
import 'package:bfclash/state.dart';
import 'package:bfclash/widgets/animated_visibility.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppStateManager extends ConsumerStatefulWidget {
  final Widget child;

  const AppStateManager({super.key, required this.child});

  @override
  ConsumerState<AppStateManager> createState() => _AppStateManagerState();
}

class _AppStateManagerState extends ConsumerState<AppStateManager>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual(checkIpProvider, (prev, next) {
      if (prev != next && next.isInit && next.containsDetection) {
        ref.read(networkDetectionProvider.notifier).startCheck();
      }
    });
    ref.listenManual(configProvider, (prev, next) {
      if (prev != next) {
        ref.read(storeActionProvider.notifier).savePreferencesDebounce();
      }
    });
    ref.listenManual(needUpdateGroupsProvider, (prev, next) {
      if (prev != next) {
        ref.read(proxiesActionProvider.notifier).updateGroupsDebounce();
      }
    });
    ref.listenManual(suspendProvider, (prev, next) {
      final isStart = ref.read(isStartProvider);
      if (prev != next && isStart) {
        debouncer.call(FunctionTag.suspend, () async {
          final core = ref.read(coreHandlerProvider);
          if (next == true) {
            await core.stopListener();
          } else {
            await core.startListener();
          }
          ref.read(checkIpNumProvider.notifier).add();
        });
      }
    });
    final systemDns = systemDnsCoordinator;
    if (systemDns != null) {
      ref.listenManual(shouldPatchSystemDnsProvider, (prev, next) {
        unawaited(systemDns.sync(next));
      }, fireImmediately: true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    commonPrint.log('$state');
    if (system.isAndroid) {
      ref
          .read(setupActionProvider.notifier)
          .updateTrafficVisibility(state == AppLifecycleState.resumed);
    }
    if (state == AppLifecycleState.resumed) {
      permissions.check(ref.read);
      render?.resume();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        ref.read(setupActionProvider.notifier).tryCheckIp();
      });
    }
  }

  @override
  void didChangePlatformBrightness() {
    ref.read(themeActionProvider.notifier).updateBrightness();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerHover: (_) {
        render?.resume();
      },
      child: widget.child,
    );
  }
}

class AppEnvManager extends StatelessWidget {
  final Widget child;

  const AppEnvManager({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      if (globalState.isPre) {
        return Banner(
          message: 'DEBUG',
          location: BannerLocation.topEnd,
          child: child,
        );
      }
    }
    if (globalState.isPre) {
      return Banner(
        message: globalState.appEnv.toUpperCase(),
        location: BannerLocation.topEnd,
        child: child,
      );
    }
    return child;
  }
}

class _SidebarRail extends StatelessWidget {
  const _SidebarRail({
    required this.items,
    required this.currentIndex,
    required this.showLabel,
    required this.onSelected,
  });

  final List<NavigationItem> items;
  final int currentIndex;
  final bool showLabel;
  final void Function(int index) onSelected;

  @override
  Widget build(BuildContext context) {
    final extended =
        system.isDesktop &&
        showLabel &&
        MediaQuery.sizeOf(context).width >= 1100;
    if (extended) {
      return SizedBox(
        width: 236,
        child: _ExtendedSidebar(
          items: items,
          currentIndex: currentIndex,
          onSelected: onSelected,
        ),
      );
    }
    final labelStyle = context.textTheme.labelLarge!.copyWith(
      color: context.colorScheme.onSurface,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: NavigationRail(
            scrollable: true,
            minExtendedWidth: system.isDesktop ? 236 : 200,
            minWidth: system.isDesktop ? 76 : null,
            groupAlignment: -1,
            indicatorShape: system.isDesktop ? AppShape.sm : null,
            indicatorColor: system.isDesktop
                ? context.colorScheme.primary.withValues(alpha: 0.14)
                : null,
            backgroundColor: Colors.transparent,
            selectedLabelTextStyle: labelStyle,
            unselectedLabelTextStyle: labelStyle,
            destinations: [
              for (final item in items)
                NavigationRailDestination(
                  icon: item.icon,
                  label: Text(item.label.label),
                ),
            ],
            onDestinationSelected: onSelected,
            extended: false,
            selectedIndex: currentIndex,
            labelType: showLabel
                ? NavigationRailLabelType.all
                : NavigationRailLabelType.none,
          ),
        ),
      ],
    );
  }
}

const _monitorLabels = {PageLabel.dashboard};
const _networkLabels = {
  PageLabel.proxies,
  PageLabel.profiles,
  PageLabel.requests,
  PageLabel.connections,
};
const _diagnosticsLabels = {PageLabel.logs, PageLabel.tools};

// Widget tests render the shell without bootstrap, where packageInfo is unset.
String? _sidebarVersionLabel() {
  try {
    final version = globalState.packageInfo.version;
    return version.isEmpty ? null : 'v$version';
  } on Error {
    return null;
  }
}

class _ExtendedSidebar extends StatelessWidget {
  const _ExtendedSidebar({
    required this.items,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<NavigationItem> items;
  final int currentIndex;
  final void Function(int index) onSelected;

  List<({int index, NavigationItem item})> _of(Set<PageLabel> labels) {
    return [
      for (var i = 0; i < items.length; i++)
        if (labels.contains(items[i].label)) (index: i, item: items[i]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final labels = context.appLocalizations;
    final groups = [
      (labels.navGroupMonitor, _of(_monitorLabels)),
      (labels.navGroupNetwork, _of(_networkLabels)),
      (labels.navGroupDiagnostics, _of(_diagnosticsLabels)),
    ];
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      children: [
        for (final (title, entries) in groups)
          if (entries.isNotEmpty) ...[
            _SidebarSectionLabel(label: title),
            for (final entry in entries)
              _SidebarTile(
                item: entry.item,
                selected: entry.index == currentIndex,
                onTap: () => onSelected(entry.index),
              ),
            const SizedBox(height: 4),
          ],
      ],
    );
  }
}

class _SidebarSectionLabel extends StatelessWidget {
  const _SidebarSectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 16, 10, 6),
      child: Text(
        label,
        style: context.textTheme.labelSmall?.copyWith(
          color: context.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
          letterSpacing: 0.8,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SidebarTile extends ConsumerWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NavigationItem item;
  final bool selected;
  final VoidCallback onTap;

  int? _badgeCount(WidgetRef ref) {
    if (item.label != PageLabel.proxies) return null;
    final groups = ref.watch(currentGroupsStateProvider).value;
    if (groups.isEmpty) return null;
    final names = <String>{
      for (final group in groups)
        for (final proxy in group.all) proxy.name,
    };
    return names.isEmpty ? null : names.length;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colorScheme;
    final isTelemetry = BfClashAccent.of(context).isTelemetry;
    final badge = _badgeCount(ref);
    final foreground = selected ? colors.primary : colors.onSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.sm,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.sm,
          child: Container(
            decoration: isTelemetry
                ? BoxDecoration(
                    color: selected
                        ? colors.primary.withValues(alpha: 0.15)
                        : null,
                    borderRadius: BorderRadius.circular(8),
                    border: selected
                        ? Border.all(
                            color: colors.primary.withValues(alpha: 0.35),
                          )
                        : null,
                  )
                : BoxDecoration(
                    gradient: selected
                        ? LinearGradient(
                            colors: desktopAccentGradient(context).colors
                                .map((color) => color.withValues(alpha: 0.16))
                                .toList(),
                          )
                        : null,
                    borderRadius: AppRadius.sm,
                    border: selected
                        ? Border(
                            left: BorderSide(color: colors.primary, width: 3),
                          )
                        : null,
                  ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Row(
              children: [
                IconTheme.merge(
                  data: IconThemeData(
                    size: 18,
                    color: selected ? colors.primary : colors.onSurfaceVariant,
                  ),
                  child: item.icon,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.label.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(width: 6),
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      color: colors.onSurface.withValues(alpha: 0.08),
                      shape: isTelemetry
                          ? RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(5),
                            )
                          : AppShape.full,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      child: Text(
                        '$badge',
                        style: context.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontFeatures: isTelemetry
                              ? const [FontFeature.tabularFigures()]
                              : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppSidebarContainer extends ConsumerWidget {
  final Widget child;

  const AppSidebarContainer({super.key, required this.child});

  Widget _buildBackground({
    required BuildContext context,
    required Widget child,
  }) {
    final accent = BfClashAccent.of(context);
    final baseTheme = Theme.of(context);
    final colors = baseTheme.colorScheme;
    final bg =
        accent.sidebarBackground ??
        (system.isDesktop
            ? colors.surfaceContainerLowest
            : colors.surfaceContainer);
    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        border: system.isDesktop
            ? Border(
                right: BorderSide(
                  color: accent.darkContrastSidebar
                      ? const Color(0xFF1E293B)
                      : colors.outlineVariant.withValues(alpha: 0.6),
                ),
              )
            : null,
      ),
      child: child,
    );
    if (accent.darkContrastSidebar) {
      final contrastScheme = ColorScheme.dark(
        primary: const Color(0xFF22D3EE),
        onPrimary: const Color(0xFF042129),
        surface: bg,
        surfaceContainerLowest: bg,
        surfaceContainerLow: const Color(0xFF162238),
        surfaceContainer: const Color(0xFF1E293B),
        onSurface: const Color(0xFFF1F5F9),
        onSurfaceVariant: const Color(0xFF94A3B8),
        outlineVariant: const Color(0xFF1E293B),
      );
      content = Theme(
        data: baseTheme.copyWith(
          colorScheme: contrastScheme,
          textTheme: baseTheme.textTheme.apply(
            bodyColor: const Color(0xFFF1F5F9),
            displayColor: const Color(0xFFF1F5F9),
          ),
          iconTheme: const IconThemeData(color: Color(0xFF94A3B8)),
        ),
        child: content,
      );
    }
    return Material(color: Colors.transparent, child: content);
  }

  void _updateSideBarWidth(WidgetRef ref, double contentWidth) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(sideWidthProvider.notifier).value =
          ref.read(viewSizeProvider.select((state) => state.width)) -
          contentWidth;
    });
  }

  void _handleToPage(WidgetRef ref, PageLabel pageLabel) {
    final focusNode = FocusManager.instance.primaryFocus;
    final preserveNavigationFocus =
        focusNode?.context?.findAncestorWidgetOfExactType<NavigationRail>() !=
        null;
    ref.read(currentPageLabelProvider.notifier).toPage(pageLabel);
    if (!preserveNavigationFocus || focusNode == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (focusNode.context != null && focusNode.canRequestFocus) {
        focusNode.requestFocus();
      }
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navigationState = ref.watch(navigationStateProvider);
    final navigationItems = navigationState.navigationItems;
    final isMobileView = navigationState.viewMode == ViewMode.mobile;
    final currentIndex = navigationState.currentIndex;
    final showLabel = ref.watch(appSettingProvider).showLabel;
    final extended =
        system.isDesktop &&
        showLabel &&
        MediaQuery.sizeOf(context).width >= 1100;
    return Container(
      color: system.isDesktop
          ? context.colorScheme.surfaceContainerLowest
          : context.colorScheme.surfaceContainer,
      child: Row(
        children: [
          AnimatedVisibility.sidebar(
            visible: !isMobileView,
            child: _buildBackground(
              context: context,
              child: Builder(
                builder: (context) => SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (system.isMacOS) const SizedBox(height: 22),
                      const SizedBox(height: 10),
                      if (extended)
                        SizedBox(
                          width: 236,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 10, 0),
                            child: Row(
                              children: [
                                const ClipRect(child: AppIcon()),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'BfClash',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: context.textTheme.titleMedium
                                              ?.copyWith(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: context
                                                    .colorScheme
                                                    .onSurface,
                                              ),
                                        ),
                                      ),
                                      if (_sidebarVersionLabel()
                                          case final versionLabel?) ...[
                                        const SizedBox(width: 5),
                                        DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: context.colorScheme.primary
                                                .withValues(alpha: 0.14),
                                            borderRadius: BorderRadius.circular(
                                              5,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 5,
                                              vertical: 2,
                                            ),
                                            child: Text(
                                              versionLabel,
                                              style: context
                                                  .textTheme
                                                  .labelSmall
                                                  ?.copyWith(
                                                    fontSize: 10.5,
                                                    color: context
                                                        .colorScheme
                                                        .primary,
                                                    fontWeight: FontWeight.w700,
                                                    fontFeatures: const [
                                                      FontFeature.tabularFigures(),
                                                    ],
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: context.appLocalizations.toggleLabel,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints.tightFor(
                                    width: 30,
                                    height: 30,
                                  ),
                                  onPressed: () => ref
                                      .read(appSettingProvider.notifier)
                                      .update(
                                        (state) =>
                                            state.copyWith(showLabel: false),
                                      ),
                                  icon: const Icon(
                                    Icons.keyboard_double_arrow_left,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        const ClipRect(child: AppIcon()),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ScrollConfiguration(
                          behavior: const HiddenBarScrollBehavior(),
                          child: _SidebarRail(
                            items: navigationItems,
                            currentIndex: currentIndex,
                            showLabel: showLabel,
                            onSelected: (index) {
                              _handleToPage(ref, navigationItems[index].label);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (extended)
                        SizedBox(
                          width: 236,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Consumer(
                              builder: (context, ref, _) {
                                final running = ref.watch(isStartProvider);
                                final connected =
                                    ref.watch(coreStatusProvider) ==
                                    CoreStatus.connected;
                                final active = running && connected;
                                final accent = BfClashAccent.of(context);
                                final colors = context.colorScheme;
                                final statusColor = active
                                    ? (accent.statusGood ??
                                          const Color(0xFF10B981))
                                    : colors.onSurfaceVariant;
                                final themeMode = ref.watch(
                                  themeSettingProvider.select(
                                    (s) => s.themeMode,
                                  ),
                                );
                                final isDarkNow =
                                    Theme.of(context).brightness ==
                                    Brightness.dark;
                                return DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: colors.surfaceContainerLow
                                        .withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: colors.outlineVariant.withValues(
                                        alpha: 0.55,
                                      ),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 9,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 7,
                                          height: 7,
                                          decoration: BoxDecoration(
                                            color: statusColor,
                                            shape: BoxShape.circle,
                                            boxShadow: active
                                                ? [
                                                    BoxShadow(
                                                      color: statusColor
                                                          .withValues(
                                                            alpha: 0.55,
                                                          ),
                                                      blurRadius: 6,
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                'CORE',
                                                style: context
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      fontSize: 9.5,
                                                      color: colors
                                                          .onSurfaceVariant
                                                          .withValues(
                                                            alpha: 0.72,
                                                          ),
                                                      letterSpacing: 0.9,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                              Text(
                                                active ? 'RUNNING' : 'STOPPED',
                                                style: context
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: statusColor,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      letterSpacing: 0.4,
                                                      fontFeatures: const [
                                                        FontFeature.tabularFigures(),
                                                      ],
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: context
                                              .appLocalizations
                                              .themeMode,
                                          padding: EdgeInsets.zero,
                                          constraints:
                                              const BoxConstraints.tightFor(
                                                width: 28,
                                                height: 28,
                                              ),
                                          onPressed: () {
                                            final nextMode =
                                                themeMode == ThemeMode.dark ||
                                                    (themeMode ==
                                                            ThemeMode.system &&
                                                        isDarkNow)
                                                ? ThemeMode.light
                                                : ThemeMode.dark;
                                            ref
                                                .read(
                                                  themeSettingProvider.notifier,
                                                )
                                                .update(
                                                  (s) => s.copyWith(
                                                    themeMode: nextMode,
                                                  ),
                                                );
                                          },
                                          icon: Icon(
                                            isDarkNow
                                                ? Icons.light_mode_outlined
                                                : Icons.dark_mode_outlined,
                                            size: 16,
                                            color: colors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      if (!extended)
                        IconButton(
                          tooltip: context.appLocalizations.toggleLabel,
                          onPressed: () {
                            ref
                                .read(appSettingProvider.notifier)
                                .update(
                                  (state) => state.copyWith(
                                    showLabel: !state.showLabel,
                                  ),
                                );
                          },
                          icon: Icon(
                            Icons.menu,
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: ClipRect(
              child: LayoutBuilder(
                builder: (_, constraints) {
                  _updateSideBarWidth(ref, constraints.maxWidth);
                  return child;
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
