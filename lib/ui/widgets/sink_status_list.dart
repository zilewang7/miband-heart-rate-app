import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/sink_config.dart';
import '../../models/sink_status.dart';
import '../../sinks/heart_rate_sink.dart';

IconData sinkKindIcon(SinkConfig config) {
  return switch (config) {
    OscSinkConfig() => Icons.sports_esports,
    HttpServerSinkConfig() => Icons.language,
    WsServerSinkConfig() => Icons.swap_horiz,
    HttpPushSinkConfig() => Icons.publish,
    MqttSinkConfig() => Icons.hub,
  };
}

String sinkKindName(AppLocalizations l10n, SinkConfig config) {
  return switch (config) {
    OscSinkConfig() => 'OSC',
    HttpServerSinkConfig() => l10n.sinkKindHttpServer,
    WsServerSinkConfig() => l10n.sinkKindWsServer,
    HttpPushSinkConfig() => l10n.sinkKindHttpPush,
    MqttSinkConfig() => 'MQTT',
  };
}

String sinkSummary(AppLocalizations l10n, SinkConfig config) {
  return switch (config) {
    OscSinkConfig(:final host, :final port, :final mappings) => l10n.oscSummary(host, port, mappings.length),
    HttpServerSinkConfig(:final port) => l10n.portSummary(port),
    WsServerSinkConfig(:final port) => l10n.portSummary(port),
    HttpPushSinkConfig(:final url) => url,
    MqttSinkConfig(:final host, :final port, :final topic) => '$host:$port → $topic',
  };
}

String sinkIssueText(AppLocalizations l10n, SinkConfigIssue issue) {
  return switch (issue) {
    SinkConfigIssue.missingHost => l10n.issueMissingHost,
    SinkConfigIssue.missingMappings => l10n.issueMissingMappings,
    SinkConfigIssue.invalidUrl => l10n.issueInvalidUrl,
    SinkConfigIssue.missingBroker => l10n.issueMissingBroker,
  };
}

/// Status rows for the sinks of the active profile. When running, each row
/// listens to the live sink status; otherwise it shows the config summary.
/// Rows that still need configuration call [onConfigureTap] when tapped.
class SinkStatusList extends StatelessWidget {
  final List<SinkConfig> configs;
  final List<HeartRateSink> runningSinks;
  final void Function(SinkConfig config)? onConfigureTap;

  const SinkStatusList({super.key, required this.configs, required this.runningSinks, this.onConfigureTap});

  @override
  Widget build(BuildContext context) {
    if (configs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          AppLocalizations.of(context).noChannelsHint,
          style: TextStyle(color: Theme.of(context).colorScheme.outline),
        ),
      );
    }
    return Column(
      children: [
        for (final config in configs)
          _SinkRow(
            config: config,
            sink: runningSinks.where((s) => s.config.id == config.id).firstOrNull,
            onConfigureTap: onConfigureTap,
          ),
      ],
    );
  }
}

class _SinkRow extends StatelessWidget {
  final SinkConfig config;
  final HeartRateSink? sink;
  final void Function(SinkConfig config)? onConfigureTap;

  const _SinkRow({required this.config, this.sink, this.onConfigureTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final runningSink = sink;
    if (runningSink == null) {
      final issue = config.enabled ? config.validationIssue() : null;
      if (issue != null) {
        return ListTile(
          dense: true,
          leading: Icon(sinkKindIcon(config), color: Colors.orange),
          title: Text(config.label),
          subtitle: Text(
            l10n.needsConfigSubtitle(sinkIssueText(l10n, issue)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: _StatusDot(color: Colors.orange, text: l10n.statusNeedsConfig),
          onTap: onConfigureTap == null ? null : () => onConfigureTap!(config),
        );
      }
      return ListTile(
        dense: true,
        leading: Icon(sinkKindIcon(config)),
        title: Text(config.label),
        subtitle: Text(sinkSummary(l10n, config), maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: _StatusDot(
          color: config.enabled ? Colors.grey : Colors.grey.shade300,
          text: config.enabled ? l10n.statusNotRunning : l10n.statusDisabled,
        ),
      );
    }
    return ValueListenableBuilder(
      valueListenable: runningSink.status,
      builder: (context, status, _) {
        final (color, text) = switch (status.state) {
          SinkState.stopped => (Colors.grey, l10n.statusNotRunning),
          SinkState.starting => (Colors.orange, l10n.statusStarting),
          SinkState.running => (Colors.green, status.detail ?? l10n.statusRunning),
          SinkState.error => (Colors.red, status.detail ?? l10n.statusError),
        };
        return ListTile(
          dense: true,
          leading: Icon(sinkKindIcon(config)),
          title: Text(config.label),
          subtitle: Text(sinkSummary(l10n, config), maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: _StatusDot(color: color, text: text),
        );
      },
    );
  }
}

class _StatusDot extends StatelessWidget {
  final Color color;
  final String text;

  const _StatusDot({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 140),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.end,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ],
    );
  }
}
