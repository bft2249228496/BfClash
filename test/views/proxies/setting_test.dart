import 'package:bfclash/common/theme.dart';
import 'package:bfclash/enum/enum.dart';
import 'package:bfclash/l10n/l10n.dart';
import 'package:bfclash/models/models.dart';
import 'package:bfclash/providers/app.dart';
import 'package:bfclash/providers/config.dart';
import 'package:bfclash/state.dart';
import 'package:bfclash/views/proxies/setting.dart';
import 'package:bfclash/widgets/setting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('dragging a VPS saves its order and retains absent providers', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final style = container.read(proxiesStyleSettingProvider.notifier);
    style.update(
      (state) => state.copyWith(providerOrder: ['CCS洛杉矶', 'Absent', 'CCS纽约']),
    );
    container.read(groupsProvider.notifier).value = const [
      Group(
        name: 'VPS',
        type: GroupType.Selector,
        all: [
          Proxy(name: '[CCS洛杉矶] AnyTLS', type: 'AnyTLS'),
          Proxy(name: '[CCS纽约] Hysteria2', type: 'Hysteria2'),
          Proxy(name: 'Unnamed', type: 'Shadowsocks'),
        ],
      ),
    ];

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          builder: (context, child) {
            globalState.theme = CommonTheme.of(context, 1);
            return child!;
          },
          home: const Scaffold(
            body: Center(child: SizedBox(width: 320, child: ProxiesSetting())),
          ),
        ),
      ),
    );

    expect(find.text('CCS洛杉矶'), findsNothing);
    final divider = find.byType(Divider);
    expect(divider, findsNothing);

    final providerOption = find.text('Provider order');
    await tester.tap(providerOption);
    await tester.pumpAndSettle();

    final optionBounds = tester.getRect(
      find.ancestor(of: providerOption, matching: find.byType(SettingInfoCard)),
    );
    final dividerBounds = tester.getRect(divider);
    expect(dividerBounds.top - optionBounds.bottom, greaterThanOrEqualTo(12));
    expect(dividerBounds.left, optionBounds.left);
    expect(find.text('CCS洛杉矶'), findsOneWidget);
    expect(find.text('CCS纽约'), findsOneWidget);
    expect(find.text('Absent'), findsNothing);
    expect(find.text('Unnamed'), findsNothing);

    final handle = find.descendant(
      of: find.byKey(const ValueKey('CCS纽约')),
      matching: find.byIcon(Icons.drag_handle),
    );
    expect(handle.hitTestable(), findsOneWidget);
    final drag = await tester.startGesture(tester.getCenter(handle));
    await drag.moveBy(const Offset(0, -20));
    await tester.pump();
    await drag.moveBy(const Offset(0, -27));
    await tester.pump();
    await drag.up();
    await tester.pumpAndSettle();

    final updated = container.read(proxiesStyleSettingProvider);
    expect(updated.sortType, ProxiesSortType.provider);
    expect(updated.providerOrder, ['CCS纽约', 'Absent', 'CCS洛杉矶']);
    expect(ProxiesStyleProps.fromJson(updated.toJson()), updated);
    expect(ProxiesStyleProps.fromJson({}).providerOrder, isEmpty);
    final reverseDrag = await tester.startGesture(tester.getCenter(handle));
    await reverseDrag.moveBy(const Offset(0, 20));
    await tester.pump();
    await reverseDrag.moveBy(const Offset(0, 27));
    await tester.pump();
    await reverseDrag.up();
    await tester.pumpAndSettle();

    expect(container.read(proxiesStyleSettingProvider).providerOrder, [
      'CCS洛杉矶',
      'Absent',
      'CCS纽约',
    ]);
    expect(tester.takeException(), isNull);
  });
}
