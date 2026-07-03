import 'dart:io';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/sink_config.dart';
import 'form_fields.dart';

/// Shows the LAN URLs a server sink will be reachable at.
class LanAddressHint extends StatelessWidget {
  final int port;
  final String scheme;

  const LanAddressHint({super.key, required this.port, this.scheme = 'http'});

  Future<List<String>> _lanAddresses() async {
    final interfaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
    return [
      for (final interface in interfaces)
        for (final addr in interface.addresses)
          if (!addr.isLoopback) '$scheme://${addr.address}:$port',
    ];
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _lanAddresses(),
      builder: (context, snapshot) {
        final addresses = snapshot.data ?? [];
        if (addresses.isEmpty) return const SizedBox.shrink();
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context).lanAddresses, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                for (final address in addresses) SelectableText(address),
              ],
            ),
          ),
        );
      },
    );
  }
}

class HttpServerForm extends StatefulWidget {
  final HttpServerSinkConfig config;

  const HttpServerForm({super.key, required this.config});

  @override
  State<HttpServerForm> createState() => _HttpServerFormState();
}

class _HttpServerFormState extends State<HttpServerForm> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConfigIntField(
          label: l10n.listenPortLabel,
          initialValue: widget.config.port,
          onChanged: (v) => setState(() => widget.config.port = v),
        ),
        LanAddressHint(port: widget.config.port),
        const SizedBox(height: 8),
        Text(
          l10n.httpRoutesHelp,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
        ),
      ],
    );
  }
}

class WsServerForm extends StatefulWidget {
  final WsServerSinkConfig config;

  const WsServerForm({super.key, required this.config});

  @override
  State<WsServerForm> createState() => _WsServerFormState();
}

class _WsServerFormState extends State<WsServerForm> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConfigIntField(
          label: l10n.listenPortLabel,
          initialValue: widget.config.port,
          onChanged: (v) => setState(() => widget.config.port = v),
        ),
        ConfigTextField(
          label: l10n.payloadTemplateLabel,
          initialValue: widget.config.payloadTemplate,
          onChanged: (v) => widget.config.payloadTemplate = v,
        ),
        Text(l10n.templateHelp, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 8),
        LanAddressHint(port: widget.config.port, scheme: 'ws'),
      ],
    );
  }
}
