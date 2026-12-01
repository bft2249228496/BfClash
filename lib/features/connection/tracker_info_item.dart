import 'package:bfclash/features/overwrite/rule.dart';
import 'package:bfclash/common/common.dart';
import 'package:bfclash/enum/enum.dart';
import 'package:bfclash/database/database.dart';
import 'package:bfclash/providers/providers.dart';
import 'package:bfclash/models/models.dart';
import 'package:bfclash/state.dart';
import 'package:bfclash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TrackerInfoItem extends ConsumerWidget {
  final TrackerInfo trackerInfo;
  final Function(String)? onClickKeyword;
  final Widget? trailing;
  final String detailTitle;

  const TrackerInfoItem({
    super.key,
    required this.trackerInfo,
    this.onClickKeyword,
    this.trailing,
    required this.detailTitle,
  });

  Widget _buildMeta(BuildContext context) {
    final traffic = Traffic(up: trackerInfo.upload, down: trackerInfo.download);
    final chains = trackerInfo.chains;
    final metaText =
        '${trackerInfo.start.getLastUpdateTimeDesc(context)} · ${traffic.desc}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            metaText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (chains.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 0),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final chain in chains)
                  CommonChip(
                    label: chain,
                    onPressed: () => onClickKeyword?.call(chain),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  void _openDetails(BuildContext context) {
    showExtend(
      context,
      builder: (_) => AdaptiveSheetScaffold(
        sheetTransparentToolBar: true,
        body: TrackerInfoDetailView(trackerInfo: trackerInfo),
        title: detailTitle,
      ),
    );
  }

  Widget _buildTrafficAmount(
    BuildContext context,
    IconData icon,
    String label,
    int bytes,
  ) {
    return Tooltip(
      message: label,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: 4,
        children: [
          Icon(icon, size: 14, color: context.colorScheme.onSurfaceVariant),
          Text(
            bytes.traffic.show,
            style: context.textTheme.bodySmall?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopRow(BuildContext context) {
    final metadata = trackerInfo.metadata;
    final secondary = [
      metadata.process,
      metadata.network.toUpperCase(),
    ].where((value) => value.isNotEmpty).join(' · ');
    return InkWell(
      onTap: () => _openDetails(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          spacing: 20,
          children: [
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    trackerInfo.desc,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium,
                  ),
                  Text(
                    secondary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final chain in trackerInfo.chains)
                    CommonChip(
                      label: chain,
                      onPressed: () => onClickKeyword?.call(chain),
                    ),
                ],
              ),
            ),
            SizedBox(
              width: 112,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 4,
                children: [
                  _buildTrafficAmount(
                    context,
                    Icons.arrow_upward_rounded,
                    context.appLocalizations.upload,
                    trackerInfo.upload,
                  ),
                  _buildTrafficAmount(
                    context,
                    Icons.arrow_downward_rounded,
                    context.appLocalizations.download,
                    trackerInfo.download,
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 100,
              child: Text(
                trackerInfo.start.getLastUpdateTimeDesc(context),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, ref) {
    final showIcon = ref.watch(
      patchClashConfigProvider.select(
        (state) =>
            state.findProcessMode == FindProcessMode.always && system.isAndroid,
      ),
    );
    final process = trackerInfo.metadata.process;
    final icon = showIcon
        ? GestureDetector(
            onTap: () {
              if (process.isEmpty) return;
              onClickKeyword?.call(process);
            },
            child: Padding(
              padding: const EdgeInsetsGeometry.only(top: 6),
              child: PackageIcon(packageName: process, size: 44),
            ),
          )
        : null;
    final item = ListItem(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ).copyWith(bottom: 12),
      minVerticalPadding: 0,
      horizontalTitleGap: 12,
      tileTitleAlignment: ListTileTitleAlignment.top,
      onTap: () => _openDetails(context),
      leading: icon,
      title: Text(
        trackerInfo.desc,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.textTheme.bodyLarge,
      ),
      subtitle: _buildMeta(context),
      trailing: trailing,
    );
    if (!system.isDesktop) return item;
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth >= 880 ? _buildDesktopRow(context) : item,
    );
  }
}

class TrackerInfoDetailView extends ConsumerWidget {
  final TrackerInfo trackerInfo;

  const TrackerInfoDetailView({super.key, required this.trackerInfo});

  String _getRuleText() {
    final rule = trackerInfo.rule;
    final rulePayload = trackerInfo.rulePayload;
    if (rulePayload.isNotEmpty) {
      return '$rule($rulePayload)';
    }
    return rule;
  }

  String _getProcessText() {
    final process = trackerInfo.metadata.process;
    final uid = trackerInfo.metadata.uid;
    if (uid != 0) {
      return '$process($uid)';
    }
    return process;
  }

  Widget _buildChains(BuildContext context) {
    return DecorationListItem(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          Text(context.appLocalizations.proxyChains),
          Flexible(
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              alignment: WrapAlignment.end,
              children: [
                for (final chain in trackerInfo.chains) MetaChip(label: chain),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildRows(List<(String, String)> entries) {
    return [
      for (final (title, value) in entries)
        if (value.isNotEmpty) _DetailRow(title: title, value: value),
    ];
  }

  Future<void> _addLocalRule(
    BuildContext context,
    WidgetRef ref,
    Profile profile,
    String host,
  ) async {
    final labels = context.appLocalizations;
    final config = await globalState.safeRun(
      () => ref.read(clashConfigProvider(profile.id).future),
      title: labels.addRule,
    );
    if (!context.mounted) return;
    final rule = await dialogs.showCommonDialog<Rule>(
      context: context,
      child: AddOrEditRuleDialog(
        isDraft: true,
        rule: Rule(content: host),
        actions: const [RuleAction.DOMAIN, RuleAction.DOMAIN_SUFFIX],
        extraTargets: {
          for (final group in config?.proxyGroups ?? const <ProxyGroup>[])
            group.name,
        }.toList(),
      ),
    );
    if (rule == null || !context.mounted) return;
    final content = rule.content?.trim() ?? '';
    if (!RegExp(r'^[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$').hasMatch(content)) {
      dialogs.showNotifier(labels.contentNotEmpty, level: MessageLevel.error);
      return;
    }
    final draft = rule.copyWith(content: content.toLowerCase());
    final confirmed = await dialogs.showMessage(
      context: context,
      title: labels.addRule,
      confirmText: labels.save,
      message: TextSpan(
        text:
            '${profile.realLabel}\n${draft.rawValue}\n\n${labels.connectionLocalRuleHint}',
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final saved = await globalState.safeRun(() async {
      final dao = database.rulesDao;
      return database.transaction(() async {
        final rules = await dao.queryProfileAddedRules(profile.id).get();
        if (rules.any((item) => item.rawValue == draft.rawValue)) return -1;
        final newRule = draft.copyWith(id: snowflake.id);
        await dao.putProfileAddedRule(
          profile.id,
          newRule.autoOrder(newRule, null, rules.firstOrNull?.order),
        );
        return newRule.id;
      });
    }, title: labels.addRule);
    if (saved == null || !context.mounted) return;
    ref.invalidate(setupStateProvider(profile.id));
    final undo = await dialogs.showMessage(
      context: context,
      title: saved == -1
          ? labels.connectionRuleExists
          : labels.connectionRuleSaved,
      message: TextSpan(text: '${profile.realLabel}\n${draft.rawValue}'),
      confirmText: saved == -1 ? labels.confirm : labels.undo,
      cancelText: labels.confirm,
      cancelable: saved != -1,
    );
    if (undo != true || saved == -1 || !context.mounted) return;
    await globalState.safeRun(() async {
      await database.rulesDao.delRules([saved]);
      if (context.mounted) ref.invalidate(setupStateProvider(profile.id));
    }, title: labels.undo);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final metadata = trackerInfo.metadata;
    final profile = ref.watch(currentProfileProvider);
    final host = metadata.host.trim().toLowerCase().replaceFirst(
      RegExp(r'\.$'),
      '',
    );
    final canAddRule =
        profile != null &&
        profile.overwriteType == OverwriteType.standard &&
        host.length <= 253 &&
        RegExp(r'^[a-z0-9-]+(?:\.[a-z0-9-]+)+$').hasMatch(host) &&
        !RegExp(r'^[0-9.]+$').hasMatch(host);
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
      ).copyWith(bottom: 20, top: context.sheetTopPadding),
      children: [
        if (canAddRule)
          TextButton(
            onPressed: () => _addLocalRule(context, ref, profile, host),
            child: Text(appLocalizations.addRule),
          ),
        generateSectionV3(
          title: appLocalizations.basicInfo,
          items: _buildRows([
            (appLocalizations.creationTime, trackerInfo.start.showFull),
            (appLocalizations.networkType, metadata.network),
            (appLocalizations.process, _getProcessText()),
            (appLocalizations.rule, _getRuleText()),
            (appLocalizations.upload, trackerInfo.upload.traffic.show),
            (appLocalizations.download, trackerInfo.download.traffic.show),
          ]),
        ),
        generateSectionV3(
          title: appLocalizations.address,
          items: _buildRows([
            (appLocalizations.host, metadata.host),
            (
              appLocalizations.source,
              formatNetworkEndpoint(metadata.sourceIP, metadata.sourcePort),
            ),
            (
              appLocalizations.destination,
              formatNetworkEndpoint(
                metadata.destinationIP,
                metadata.destinationPort,
              ),
            ),
            (
              appLocalizations.destinationGeoIP,
              metadata.destinationGeoIP.join(' '),
            ),
            (appLocalizations.destinationIPASN, metadata.destinationIPASN),
            (appLocalizations.remoteDestination, metadata.remoteDestination),
          ]),
        ),
        generateSectionV3(
          title: appLocalizations.proxies,
          items: [
            ..._buildRows([
              (appLocalizations.specialProxy, metadata.specialProxy),
              (appLocalizations.specialRules, metadata.specialRules),
              (appLocalizations.dnsMode, metadata.dnsMode?.name ?? ''),
            ]),
            _buildChains(context),
          ],
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String title;
  final String value;

  const _DetailRow({required this.title, required this.value});

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    context.showNotifier(context.appLocalizations.copySuccess);
  }

  @override
  Widget build(BuildContext context) {
    return DecorationListItem(
      onPressed: () => _copy(context),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          Text(title),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
