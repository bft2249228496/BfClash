import 'package:bfclash/common/common.dart';
import 'package:bfclash/enum/enum.dart';
import 'package:bfclash/models/models.dart';

import 'proxy_provider_sort.dart';

List<Group> computeSort({
  required List<Group> groups,
  required ProxiesSortType sortType,
  required DelayMap delayMap,
  required Map<String, String> selectedMap,
  required String defaultTestUrl,
  List<String> providerOrder = const [],
}) {
  List<Proxy> sortOfDelay({
    required List<Group> groups,
    required List<Proxy> proxies,
    required DelayMap delayMap,
    required Map<String, String> selectedMap,
    required String testUrl,
    required String groupName,
  }) {
    return List.from(proxies)..sort((a, b) {
      final aDelayState = computeProxyDelayState(
        proxyName: a.name,
        testUrl: testUrl,
        groupName: groupName,
        groups: groups,
        selectedMap: selectedMap,
        delayMap: delayMap,
      );
      final bDelayState = computeProxyDelayState(
        proxyName: b.name,
        testUrl: testUrl,
        groupName: groupName,
        groups: groups,
        selectedMap: selectedMap,
        delayMap: delayMap,
      );
      return aDelayState.compareTo(bDelayState);
    });
  }

  List<Proxy> sortOfName(List<Proxy> proxies) {
    return List.of(proxies)..sort((a, b) => a.name.compareTo(b.name));
  }

  final providerRank = sortType == ProxiesSortType.provider
      ? {...providerOrder, ...proxyProviderLabels(groups)}
      : const <String>{};

  return groups.map((group) {
    final proxies = group.all;
    final newProxies = switch (sortType) {
      ProxiesSortType.none => proxies,
      ProxiesSortType.delay => sortOfDelay(
        groups: groups,
        proxies: proxies,
        delayMap: delayMap,
        selectedMap: selectedMap,
        testUrl: group.testUrl.takeFirstValid([defaultTestUrl]),
        groupName: group.name,
      ),
      ProxiesSortType.name => sortOfName(proxies),
      ProxiesSortType.provider => sortProxiesByProvider(proxies, providerRank, {
        for (final proxy in proxies)
          proxy.name: computeProxyDelayState(
            proxyName: proxy.name,
            testUrl: group.testUrl.takeFirstValid([defaultTestUrl]),
            groupName: group.name,
            groups: groups,
            selectedMap: selectedMap,
            delayMap: delayMap,
          ).delay,
      }),
    };
    return group.copyWith(all: newProxies);
  }).toList();
}

SelectedProxyState getRealSelectedProxyState(
  SelectedProxyState state, {
  required List<Group> groups,
  required Map<String, String> selectedMap,
}) {
  if (state.proxyName.isEmpty) return state;
  final index = groups.indexWhere((element) => element.name == state.proxyName);
  final newState = state.copyWith(group: true);
  if (index == -1) return newState;
  final group = groups[index];
  final currentSelectedName = group.getCurrentSelectedName(
    selectedMap[newState.proxyName] ?? '',
  );
  if (currentSelectedName.isEmpty) {
    return newState;
  }
  return getRealSelectedProxyState(
    newState.copyWith(
      proxyName: currentSelectedName,
      testUrl: group.testUrl ?? newState.testUrl,
      testGroup: group.name,
    ),
    groups: groups,
    selectedMap: selectedMap,
  );
}

SelectedProxyState computeRealSelectedProxyState(
  String proxyName, {
  required List<Group> groups,
  required Map<String, String> selectedMap,
}) {
  return getRealSelectedProxyState(
    SelectedProxyState(proxyName: proxyName),
    groups: groups,
    selectedMap: selectedMap,
  );
}

String manualDelayScope(String url, String groupName) => '$groupName\u0000$url';

String delayTestKey(String testUrl, String proxyName, [String? groupName]) {
  if (groupName != null) testUrl = manualDelayScope(testUrl, groupName);
  return '$testUrl\u0000$proxyName';
}

DelayState computeProxyDelayState({
  required String proxyName,
  required String testUrl,
  String? groupName,
  required List<Group> groups,
  required Map<String, String> selectedMap,
  required DelayMap delayMap,
}) {
  final state = computeRealSelectedProxyState(
    proxyName,
    groups: groups,
    selectedMap: selectedMap,
  );
  final url = state.testUrl.takeFirstValid([testUrl]);
  final manual = groupName == null
      ? null
      : delayMap[manualDelayScope(url, groupName)]?[state.proxyName];
  final delay = manual ?? delayMap[url]?[state.proxyName];
  return DelayState(delay: delay ?? 0, group: state.group);
}
