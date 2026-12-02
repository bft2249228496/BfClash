import 'dart:io';
import 'dart:ui' as ui;

import 'package:bfclash/common/common.dart';
import 'package:bfclash/common/desktop_style.dart';
import 'package:bfclash/enum/enum.dart';
import 'package:bfclash/manager/app_manager.dart';
import 'package:bfclash/models/models.dart';
import 'package:bfclash/providers/providers.dart';
import 'package:bfclash/state.dart';
import 'package:bfclash/views/dashboard/dashboard.dart';
import 'package:bfclash/views/dashboard/widgets/network_speed.dart';
import 'package:bfclash/views/dashboard/widgets/quick_options.dart';
import 'package:bfclash/views/desktop_dashboard.dart';
import 'package:bfclash/views/navigation.dart';
import 'package:bfclash/views/proxies/tab.dart';
import 'package:bfclash/views/tools.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fixed_network_detection.dart';
import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

ThemeData _telemetryTheme({
  required int colorValue,
  required Brightness brightness,
  required bool isDesktop,
}) {
  final seed = Color(colorValue);
  final scheme = buildBfClashColorScheme(
    color: seed,
    brightness: brightness,
    variant: DynamicSchemeVariant.content,
  );
  final base = ThemeData(
    useMaterial3: true,
    fontFamilyFallback: const ['DesktopCjk'],
    colorScheme: scheme,
    extensions: [buildBfClashAccent(color: seed, brightness: brightness)],
  );
  final withText = brightness == Brightness.dark
      ? base.copyWith(
          textTheme: buildBfClashTextTheme(
            color: seed,
            brightness: Brightness.dark,
            base: base.textTheme,
          ),
        )
      : base;
  final polished = applyBfClashComponentPolish(withText.withAppShapes);
  return isDesktop ? buildDesktopTheme(polished) : polished;
}

Future<void> _maybeCapture(
  WidgetTester tester,
  Key key,
  String filename,
) async {
  final output = Platform.environment['BFCLASH_SCREENSHOT_DIR'];
  if (output == null || output.isEmpty) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await Directory(output).create(recursive: true);
    await File('$output/$filename').writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(() async {
    final home = Directory.systemTemp;
    AppPath.supportDirectory = () async => home;
    AppPath.temporaryDirectory = () async => home;
    AppPath.cacheDirectory = () async => home;
    AppPath.downloadDirectory = () async => home;
    final root = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
    final cjkFont = Platform.environment['BFCLASH_CJK_FONT'];
    if (cjkFont != null && File(cjkFont).existsSync()) {
      final loader = FontLoader('DesktopCjk')
        ..addFont(
          Future.value(ByteData.sublistView(await File(cjkFont).readAsBytes())),
        );
      await loader.load();
    }
    for (final font in {
      'Roboto': 'Roboto-Regular.ttf',
      'MaterialIcons': 'MaterialIcons-Regular.otf',
    }.entries) {
      final file = File(
        '$root/bin/cache/artifacts/material_fonts/${font.value}',
      );
      if (await file.exists()) {
        final loader = FontLoader(font.key)
          ..addFont(
            Future.value(ByteData.sublistView(await file.readAsBytes())),
          );
        await loader.load();
      }
    }
  });

  const telemetryVariants = [
    (id: 'carbon', color: bfclashCarbonColor),
    (id: 'amber', color: bfclashAmberColor),
    (id: 'glacier', color: bfclashGlacierColor),
  ];

  const groups = [
    Group(
      type: GroupType.Selector,
      name: 'PROXY',
      now: '[VMISS-LA] hysteria2-vmiss',
      all: [
        Proxy(name: '[VMISS-LA] hysteria2-vmiss', type: 'Hysteria2'),
        Proxy(name: '[AK-LA] trojan-aklsj', type: 'Trojan'),
        Proxy(name: '[DMIT-LA] ss-dmit', type: 'ss'),
      ],
    ),
    Group(
      type: GroupType.Selector,
      name: 'Streaming',
      now: '[VMISS-LA] hysteria2-vmiss',
      all: [Proxy(name: '[VMISS-LA] hysteria2-vmiss', type: 'Hysteria2')],
    ),
  ];

  for (final variant in telemetryVariants) {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 1.5]) {
        testWidgets(
          'desktop telemetry UI renders cleanly for ${variant.id} ${brightness.name} scale $scale',
          (tester) async {
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            tester.view.physicalSize = const Size(1400, 1000);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);

            final container = ProviderContainer(
              overrides: [
                dashboardCoreStatsProvider.overrideWithValue(false),
                currentGroupsStateProvider.overrideWithValue(
                  const GroupsState(value: groups),
                ),
                delayDataSourceProvider.overrideWithValue(const {
                  'https://www.gstatic.com/generate_204': {
                    '[VMISS-LA] hysteria2-vmiss': 138,
                  },
                }),
                navigationItemsStateProvider.overrideWithValue(
                  NavigationItemsState(
                    value: navigation.getItems(
                      openLogs: true,
                      hasProxies: true,
                    ),
                  ),
                ),
                networkDetectionProvider.overrideWith(
                  FixedNetworkDetection.new,
                ),
                localIpProvider.overrideWithBuild((_, _) => '192.168.31.22'),
              ],
            );
            addTearDown(container.dispose);
            globalState.container = container;
            container
                .read(appSettingProvider.notifier)
                .update((state) => state.copyWith(showLabel: true));
            container.read(coreStatusProvider.notifier).value =
                CoreStatus.connected;
            container.read(runTimeProvider.notifier).value = 9678000;
            container.read(viewSizeProvider.notifier).value = const Size(
              1400,
              1000,
            );
            navigationPort = navigation;
            addTearDown(() => navigationPort = null);
            for (var i = 0; i < 30; i++) {
              container
                  .read(trafficsProvider.notifier)
                  .addTraffic(
                    Traffic(
                      down: (i % 7 + 1) * 512 * 1024,
                      up: (i % 5 + 1) * 128 * 1024,
                    ),
                  );
            }

            final theme = _telemetryTheme(
              colorValue: variant.color,
              brightness: brightness,
              isDesktop: true,
            );
            const boundaryKey = ValueKey('telemetry-desktop-shot');
            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: container,
                child: TestApp(
                  locale: const Locale('zh', 'CN'),
                  includeNavigatorKey: false,
                  textScaleFactor: scale,
                  theme: theme,
                  child: const RepaintBoundary(
                    key: boundaryKey,
                    child: AppSidebarContainer(child: DesktopDashboardView()),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
            expect(find.text('TUNNEL · ACTIVE'), findsOneWidget);
            expect(find.text('CORE'), findsOneWidget);
            expect(find.text('RUNNING'), findsOneWidget);
            expect(
              find.byWidgetPredicate(
                (w) => w.runtimeType.toString() == '_DesktopControlStrip',
              ),
              findsNothing,
            );

            // Verify OutboundModeV2 selected button foreground matches onPrimary.
            final ruleButton = tester.widget<TextButton>(
              find.byKey(const ValueKey('outbound-rule')),
            );
            expect(
              ruleButton.style?.foregroundColor?.resolve({}),
              theme.colorScheme.onPrimary,
            );

            if (variant.id == 'glacier' && brightness == Brightness.light) {
              final sidebarContext = tester.element(find.text('CORE'));
              final sidebarTheme = Theme.of(sidebarContext);
              expect(
                sidebarTheme.colorScheme.onSurface,
                const Color(0xFFF1F5F9),
              );
              expect(
                sidebarTheme.textTheme.bodyMedium?.color,
                const Color(0xFFF1F5F9),
              );
            }

            if (scale == 1.0) {
              await _maybeCapture(
                tester,
                boundaryKey,
                'desktop-${variant.id}-${brightness.name}.png',
              );
            }
          },
        );
      }

      for (final scale in [1.0, 1.3]) {
        testWidgets(
          'mobile dashboard and proxies render cleanly for ${variant.id} ${brightness.name} scale $scale',
          (tester) async {
            tester.platformDispatcher.textScaleFactorTestValue = scale;
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            tester.view.physicalSize = const Size(390, 844);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);

            final profile = Profile.normal().copyWith(
              currentGroupName: 'PROXY',
            );
            final container = ProviderContainer(
              overrides: [
                dashboardCoreStatsProvider.overrideWithValue(false),
                profilesProvider.overrideWith(() => TestProfiles([profile])),
                currentProfileIdProvider.overrideWithBuild(
                  (_, _) => profile.id,
                ),
                dashboardStateProvider.overrideWithValue(
                  const DashboardState(
                    dashboardWidgets: [
                      DashboardWidget.networkSpeed,
                      DashboardWidget.outboundModeV2,
                      DashboardWidget.tunButton,
                      DashboardWidget.systemProxyButton,
                      DashboardWidget.networkDetection,
                      DashboardWidget.intranetIp,
                    ],
                  ),
                ),
                currentGroupsStateProvider.overrideWithValue(
                  const GroupsState(value: groups),
                ),
                delayDataSourceProvider.overrideWithValue(const {
                  'https://www.gstatic.com/generate_204': {
                    '[VMISS-LA] hysteria2-vmiss': 138,
                  },
                }),
                proxiesTabStateProvider.overrideWithValue(
                  const ProxiesTabState(
                    groups: groups,
                    currentGroupName: 'PROXY',
                    proxyCardType: ProxyCardType.expand,
                  ),
                ),
                networkDetectionProvider.overrideWith(
                  FixedNetworkDetection.new,
                ),
                localIpProvider.overrideWithBuild((_, _) => '192.168.31.22'),
              ],
            );
            addTearDown(container.dispose);
            globalState.container = container;
            container.read(coreStatusProvider.notifier).value =
                CoreStatus.connected;
            container.read(runTimeProvider.notifier).value = 9678000;
            container.read(viewSizeProvider.notifier).value = const Size(
              390,
              844,
            );
            for (var i = 0; i < 30; i++) {
              container
                  .read(trafficsProvider.notifier)
                  .addTraffic(
                    Traffic(
                      down: (i % 7 + 1) * 512 * 1024,
                      up: (i % 5 + 1) * 128 * 1024,
                    ),
                  );
            }

            final theme = _telemetryTheme(
              colorValue: variant.color,
              brightness: brightness,
              isDesktop: false,
            );
            const mobileKey = ValueKey('telemetry-mobile-shot');
            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: container,
                child: TestApp(
                  locale: const Locale('zh', 'CN'),
                  includeNavigatorKey: false,
                  textScaleFactor: scale,
                  theme: theme,
                  child: const RepaintBoundary(
                    key: mobileKey,
                    child: DashboardView(),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
            expect(find.text('TUNNEL · ACTIVE'), findsOneWidget);
            expect(find.text('EXIT'), findsOneWidget);
            expect(find.text('虚拟网卡'), findsOneWidget);

            if (scale == 1.0) {
              await _maybeCapture(
                tester,
                mobileKey,
                'mobile-${variant.id}-${brightness.name}.png',
              );
            }

            // Also verify VpnButton compact 80.ap mobile card directly.
            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: container,
                child: TestApp(
                  locale: const Locale('zh', 'CN'),
                  includeNavigatorKey: false,
                  textScaleFactor: scale,
                  theme: theme,
                  child: const Scaffold(body: Center(child: VpnButton())),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(find.text('VPN'), findsOneWidget);
            expect(find.byType(Switch), findsOneWidget);

            // Verify ProxiesTabView shows uppercase protocol pill on ProxyCardType.expand.
            const proxiesKey = ValueKey('telemetry-proxies-shot');
            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: container,
                child: TestApp(
                  locale: const Locale('zh', 'CN'),
                  includeNavigatorKey: false,
                  textScaleFactor: scale,
                  theme: theme,
                  child: const RepaintBoundary(
                    key: proxiesKey,
                    child: Scaffold(body: ProxiesTabView()),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(find.text('HY2'), findsOneWidget);
            expect(find.text('Hysteria2'), findsNothing);
            expect(find.text('TROJAN'), findsOneWidget);
            expect(find.text('SS'), findsOneWidget);

            if (scale == 1.0) {
              await _maybeCapture(
                tester,
                proxiesKey,
                'proxies-mobile-${variant.id}-${brightness.name}.png',
              );
            }
          },
        );
      }
    }
  }

  testWidgets('ToolsView aligns all leading icons with theme primary color', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = const Size(420, 900);

    final theme = _telemetryTheme(
      colorValue: bfclashAmberColor,
      brightness: Brightness.dark,
      isDesktop: false,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          locale: const Locale('zh', 'CN'),
          includeNavigatorKey: false,
          theme: theme,
          child: const ToolsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    for (final iconData in [
      Icons.hub,
      Icons.hub_outlined,
      Icons.language_outlined,
      Icons.style,
      Icons.cloud_sync,
      Icons.edit,
      Icons.build,
      Icons.settings,
    ]) {
      final finder = find.byIcon(iconData);
      if (finder.evaluate().isNotEmpty) {
        final icon = tester.widget<Icon>(finder.first);
        expect(
          icon.color,
          theme.colorScheme.primary,
          reason: '$iconData should match theme primary color',
        );
      }
    }
  });

  testWidgets('generates full 13-theme README gallery when requested', (
    tester,
  ) async {
    final galleryDir = Platform.environment['BFCLASH_GALLERY_DIR'];
    if (galleryDir == null || galleryDir.isEmpty) {
      return;
    }

    tester.view.physicalSize = const Size(1380, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        dashboardCoreStatsProvider.overrideWithValue(false),
        currentGroupsStateProvider.overrideWithValue(
          const GroupsState(value: groups),
        ),
        delayDataSourceProvider.overrideWithValue(const {
          'https://www.gstatic.com/generate_204': {
            '[VMISS-LA] hysteria2-vmiss': 138,
          },
        }),
        navigationItemsStateProvider.overrideWithValue(
          NavigationItemsState(
            value: navigation.getItems(openLogs: true, hasProxies: true),
          ),
        ),
        networkDetectionProvider.overrideWith(FixedNetworkDetection.new),
        localIpProvider.overrideWithBuild((_, _) => '192.168.31.22'),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(showLabel: true));
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    container.read(runTimeProvider.notifier).value = 9678000;
    container.read(viewSizeProvider.notifier).value = const Size(1380, 960);
    navigationPort = navigation;
    addTearDown(() => navigationPort = null);
    for (var i = 0; i < 30; i++) {
      container
          .read(trafficsProvider.notifier)
          .addTraffic(
            Traffic(
              down: (i % 7 + 1) * 512 * 1024,
              up: (i % 5 + 1) * 128 * 1024,
            ),
          );
    }

    Directory(galleryDir).createSync(recursive: true);

    for (final preset in bfclashThemePresets) {
      for (final brightness in Brightness.values) {
        final theme = _telemetryTheme(
          colorValue: preset.selectionValue,
          brightness: brightness,
          isDesktop: true,
        );
        const key = ValueKey('gallery-desktop-shot');
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TestApp(
              locale: const Locale('zh', 'CN'),
              includeNavigatorKey: false,
              theme: theme,
              child: const RepaintBoundary(
                key: key,
                child: AppSidebarContainer(child: DesktopDashboardView()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(
          () => precacheImage(
            const AssetImage('assets/images/icon.png'),
            tester.element(find.byKey(key)),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(key),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1.0);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '$galleryDir/${preset.id}-${brightness.name}.png',
          ).writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
    }

    // Mobile dashboard gallery for all 13 themes (dark + light).
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    container.read(viewSizeProvider.notifier).value = const Size(390, 844);

    for (final preset in bfclashThemePresets) {
      for (final brightness in Brightness.values) {
        final theme = _telemetryTheme(
          colorValue: preset.selectionValue,
          brightness: brightness,
          isDesktop: false,
        );
        const mobileKey = ValueKey('gallery-mobile-shot');
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TestApp(
              locale: const Locale('zh', 'CN'),
              includeNavigatorKey: false,
              theme: theme,
              child: const RepaintBoundary(
                key: mobileKey,
                child: DashboardView(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(mobileKey),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1.5);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '$galleryDir/mobile-${preset.id}-${brightness.name}.png',
          ).writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
    }
  });
}
