import 'package:bfclash/enum/enum.dart';
import 'package:bfclash/models/models.dart';

final _providerPrefix = RegExp(r'^(?:\[([^\[\]]+)\]|【([^【】]+)】)');

String? proxyProviderLabel(Proxy proxy) {
  if (GroupTypeExtension.valueList.contains(proxy.type)) return null;

  final prefix = _providerPrefix.firstMatch(proxy.name.trimLeft());
  final label = (prefix?.group(1) ?? prefix?.group(2))?.trim();
  if (label != null && label.isNotEmpty) return label;

  final provider = proxy.providerName?.trim();
  return provider == null || provider.isEmpty ? null : provider;
}

Set<String> proxyProviderLabels(Iterable<Group> groups) => {
  for (final group in groups) ...group.all.map(proxyProviderLabel).nonNulls,
};

List<Proxy> sortProxiesByProvider(
  List<Proxy> proxies,
  Set<String> providerOrder,
  Map<String, int?> delays,
) {
  final byProvider = <String, List<(int, Proxy)>>{};
  final unclassified = <Proxy>[];
  for (final (index, proxy) in proxies.indexed) {
    final label = proxyProviderLabel(proxy);
    if (label == null) {
      unclassified.add(proxy);
    } else {
      byProvider.putIfAbsent(label, () => []).add((index, proxy));
    }
  }

  for (final members in byProvider.values) {
    members.sort((a, b) {
      final aDelay = DelayState(delay: delays[a.$2.name] ?? 0, group: false);
      final bDelay = DelayState(delay: delays[b.$2.name] ?? 0, group: false);
      final result = aDelay.compareTo(bDelay);
      return result == 0 ? a.$1.compareTo(b.$1) : result;
    });
  }

  return [
    for (final label in providerOrder)
      for (final (_, proxy) in byProvider[label] ?? const <(int, Proxy)>[])
        proxy,
    ...unclassified,
  ];
}
