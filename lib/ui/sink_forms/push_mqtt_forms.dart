import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/sink_config.dart';
import 'form_fields.dart';

class HttpPushForm extends StatelessWidget {
  final HttpPushSinkConfig config;

  const HttpPushForm({super.key, required this.config});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConfigTextField(
          label: l10n.targetUrlLabel,
          hint: 'https://example.com/webhook',
          initialValue: config.url,
          onChanged: (v) => config.url = v.trim(),
        ),
        _MethodDropdown(config: config),
        ConfigTextField(
          label: 'Content-Type',
          initialValue: config.contentType,
          onChanged: (v) => config.contentType = v.trim(),
        ),
        ConfigTextField(
          label: l10n.bodyTemplateLabel,
          initialValue: config.bodyTemplate,
          onChanged: (v) => config.bodyTemplate = v,
        ),
        Text(l10n.templateHelp, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 12),
        ConfigIntField(
          label: l10n.pushIntervalLabel,
          initialValue: config.intervalMs,
          onChanged: (v) => config.intervalMs = v,
        ),
        _OnChangeOnlySwitch(config: config),
      ],
    );
  }
}

class _MethodDropdown extends StatefulWidget {
  final HttpPushSinkConfig config;

  const _MethodDropdown({required this.config});

  @override
  State<_MethodDropdown> createState() => _MethodDropdownState();
}

class _MethodDropdownState extends State<_MethodDropdown> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: widget.config.method,
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context).methodLabel,
          border: const OutlineInputBorder(),
        ),
        items: const [
          DropdownMenuItem(value: 'POST', child: Text('POST')),
          DropdownMenuItem(value: 'PUT', child: Text('PUT')),
          DropdownMenuItem(value: 'GET', child: Text('GET')),
        ],
        onChanged: (v) {
          if (v != null) {
            setState(() => widget.config.method = v);
          }
        },
      ),
    );
  }
}

class _OnChangeOnlySwitch extends StatefulWidget {
  final HttpPushSinkConfig config;

  const _OnChangeOnlySwitch({required this.config});

  @override
  State<_OnChangeOnlySwitch> createState() => _OnChangeOnlySwitchState();
}

class _OnChangeOnlySwitchState extends State<_OnChangeOnlySwitch> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.onChangeOnlyTitle),
      subtitle: Text(l10n.onChangeOnlySubtitle),
      value: widget.config.onChangeOnly,
      onChanged: (v) => setState(() => widget.config.onChangeOnly = v),
    );
  }
}

class MqttForm extends StatefulWidget {
  final MqttSinkConfig config;

  const MqttForm({super.key, required this.config});

  @override
  State<MqttForm> createState() => _MqttFormState();
}

class _MqttFormState extends State<MqttForm> {
  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConfigTextField(
          label: l10n.brokerLabel,
          hint: l10n.brokerHint,
          initialValue: config.host,
          onChanged: (v) => config.host = v.trim(),
        ),
        ConfigIntField(label: l10n.portLabel, initialValue: config.port, onChanged: (v) => config.port = v),
        ConfigTextField(
          label: 'Client ID',
          initialValue: config.clientId,
          onChanged: (v) => config.clientId = v.trim(),
        ),
        ConfigTextField(
          label: l10n.usernameLabel,
          initialValue: config.username,
          onChanged: (v) => config.username = v,
        ),
        ConfigTextField(
          label: l10n.passwordLabel,
          initialValue: config.password,
          onChanged: (v) => config.password = v,
          obscure: true,
        ),
        ConfigTextField(label: 'Topic', initialValue: config.topic, onChanged: (v) => config.topic = v.trim()),
        DropdownButtonFormField<int>(
          initialValue: config.qos,
          decoration: const InputDecoration(labelText: 'QoS', border: OutlineInputBorder()),
          items: [
            DropdownMenuItem(value: 0, child: Text(l10n.qos0)),
            DropdownMenuItem(value: 1, child: Text(l10n.qos1)),
            DropdownMenuItem(value: 2, child: Text(l10n.qos2)),
          ],
          onChanged: (v) {
            if (v != null) {
              setState(() => config.qos = v);
            }
          },
        ),
        const SizedBox(height: 12),
        ConfigTextField(
          label: l10n.payloadTemplateLabel,
          initialValue: config.payloadTemplate,
          onChanged: (v) => config.payloadTemplate = v,
        ),
        Text(l10n.templateHelp, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
