import 'package:bfclash/models/models.dart';
import 'package:bfclash/providers/app.dart' as app_provider;
import 'package:bfclash/state.dart';
import 'package:bfclash/views/dashboard/widgets/network_detection.dart';
import 'package:bfclash/views/dashboard/widgets/intranet_ip.dart';
import 'package:bfclash/views/dashboard/widgets/ip_address_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixed_network_detection.dart';
import '../../helpers/test_app.dart';

class FixedIpv6NetworkDetection extends app_provider.NetworkDetection {
  @override
  NetworkDetectionState build() => const NetworkDetectionState(
    isLoading: false,
    ipInfo: IpInfo(
      ip: '240e:b65:301:a117:265e:beff:fe83:24ea',
      countryCode: 'CN',
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('narrow dashboard cards show complete IPv4 and IPv6 addresses', (
    tester,
  ) async {
    const ipv4 = '192.168.123.254';
    const ipv6 = '240e:b65:301:a117:265e:beff:fe83:24ea';
    final container = ProviderContainer(
      overrides: [
        app_provider.networkDetectionProvider.overrideWith(
          FixedIpv6NetworkDetection.new,
        ),
        app_provider.localIpProvider.overrideWithBuild((_, _) => ipv4),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(
          child: Center(
            child: SizedBox(
              width: 128,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [NetworkDetection(), IntranetIP()],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final address in [ipv4, ipv6]) {
      final text = find.text(address);
      final cardValue = find.ancestor(
        of: text,
        matching: find.byType(IpAddressText),
      );
      expect(cardValue, findsOneWidget);
      final textRect = tester.getRect(text);
      final boxRect = tester.getRect(cardValue).inflate(1);
      expect(boxRect.contains(textRect.topLeft), isTrue);
      expect(boxRect.contains(textRect.bottomRight), isTrue);
      expect(tester.widget<Text>(text).overflow, isNot(TextOverflow.ellipsis));
      await tester.longPress(cardValue);
      await tester.pumpAndSettle();
      expect(find.text(address), findsNWidgets(2));
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('NetworkDetection IP privacy toggle hides and reveals IPv4', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        app_provider.networkDetectionProvider.overrideWith(
          FixedNetworkDetection.new,
        ),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: NetworkDetection()),
      ),
    );
    await tester.pumpAndSettle();

    // Initially, actual IP is visible and eye icon shows visibility_outlined
    expect(find.text('192.0.2.42'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    expect(find.byIcon(Icons.visibility_off_outlined), findsNothing);

    // Tap the privacy eye toggle button
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();

    // Now, actual IP is hidden and replaced by mask
    expect(find.text('192.0.2.42'), findsNothing);
    expect(find.text('***.***.***.***'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsNothing);

    // Tap again to reveal IP
    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pumpAndSettle();

    expect(find.text('192.0.2.42'), findsOneWidget);
    expect(find.text('***.***.***.***'), findsNothing);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
  });

  testWidgets('NetworkDetection IP privacy toggle masks IPv6 correctly', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        app_provider.networkDetectionProvider.overrideWith(
          FixedIpv6NetworkDetection.new,
        ),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: NetworkDetection()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('240e:b65:301:a117:265e:beff:fe83:24ea'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();

    expect(find.text('240e:b65:301:a117:265e:beff:fe83:24ea'), findsNothing);
    expect(find.text('****:****:****:****'), findsOneWidget);
  });
}
