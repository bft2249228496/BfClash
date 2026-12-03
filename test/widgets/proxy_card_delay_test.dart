import 'package:bfclash/common/common.dart';
import 'package:bfclash/common/theme.dart';
import 'package:bfclash/enum/enum.dart';
import 'package:bfclash/l10n/l10n.dart';
import 'package:bfclash/models/models.dart';
import 'package:bfclash/providers/state.dart';
import 'package:bfclash/state.dart';
import 'package:bfclash/views/proxies/card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows strict HTTP failure and actual automatic result', (
    tester,
  ) async {
    const result = Delay(
      name: 'node',
      url: 'http://127.0.0.1',
      value: -1,
      failure: 'http_status',
      httpStatus: 503,
      expectedStatus: '204',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          manualDelayResultProvider(
            groupName: 'Strict',
            proxyName: 'node',
          ).overrideWith((_) => result),
          delayProvider(proxyName: 'node').overrideWith((_) => 42),
          delayTestPendingProvider(
            groupName: 'Strict',
            proxyName: 'node',
          ).overrideWith((_) => false),
          selectedProxyNameProvider('Strict').overrideWith((_) => ''),
          proxyNameProvider('Strict').overrideWith((_) => ''),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          builder: (context, child) {
            globalState.measure = Measure.of(context, 1);
            globalState.theme = CommonTheme.of(context, 1);
            return child!;
          },
          home: const Scaffold(
            body: SizedBox(
              height: 90,
              width: 140,
              child: ProxyCard(
                groupName: 'Strict',
                proxy: Proxy(name: 'node', type: 'Direct'),
                groupType: GroupType.URLTest,
                testUrl: null,
                type: ProxyCardType.min,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('HTTP 503'), findsOneWidget);
    expect(find.byTooltip('HTTP 503（预期 204）\n自动 · 42 ms'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
