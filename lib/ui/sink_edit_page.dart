import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/sink_config.dart';
import 'sink_forms/osc_form.dart';
import 'sink_forms/push_mqtt_forms.dart';
import 'sink_forms/server_forms.dart';
import 'widgets/sink_status_list.dart';

/// Edits one sink config (already a working copy) and pops it on save.
class SinkEditPage extends StatefulWidget {
  final SinkConfig config;

  const SinkEditPage({super.key, required this.config});

  @override
  State<SinkEditPage> createState() => _SinkEditPageState();
}

class _SinkEditPageState extends State<SinkEditPage> {
  late final TextEditingController _labelController;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.config.label);
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  void _save() {
    final label = _labelController.text.trim();
    if (label.isNotEmpty) {
      widget.config.label = label;
    }
    Navigator.pop(context, widget.config);
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.channelPageTitle(sinkKindName(l10n, config))),
        actions: [IconButton(tooltip: l10n.saveTooltip, icon: const Icon(Icons.check), onPressed: _save)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _labelController,
            decoration: InputDecoration(labelText: l10n.channelNameLabel, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          switch (config) {
            OscSinkConfig() => OscForm(config: config),
            HttpServerSinkConfig() => HttpServerForm(config: config),
            WsServerSinkConfig() => WsServerForm(config: config),
            HttpPushSinkConfig() => HttpPushForm(config: config),
            MqttSinkConfig() => MqttForm(config: config),
          },
        ],
      ),
    );
  }
}
