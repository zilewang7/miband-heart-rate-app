import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/sink_config.dart';
import '../../services/mdns_discovery.dart';
import 'form_fields.dart';

class OscForm extends StatefulWidget {
  final OscSinkConfig config;

  const OscForm({super.key, required this.config});

  @override
  State<OscForm> createState() => _OscFormState();
}

class _OscFormState extends State<OscForm> {
  late final TextEditingController _hostController;

  @override
  void initState() {
    super.initState();
    _hostController = TextEditingController(text: widget.config.host);
  }

  @override
  void dispose() {
    _hostController.dispose();
    super.dispose();
  }

  Future<void> _discover() async {
    final target = await showDialog<DiscoveredOscTarget>(
      context: context,
      builder: (_) => const _DiscoveryDialog(),
    );
    if (target != null) {
      setState(() {
        widget.config.host = target.host;
        widget.config.port = target.port;
        _hostController.text = target.host;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _hostController,
                decoration: InputDecoration(
                  labelText: l10n.targetAddressLabel,
                  hintText: l10n.targetAddressHint,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (v) => config.host = v.trim(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: l10n.discoverTooltip,
              onPressed: _discover,
              icon: const Icon(Icons.radar),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ConfigIntField(label: l10n.portLabel, initialValue: config.port, onChanged: (v) => config.port = v),
        ConfigIntField(
          label: l10n.throttleLabel,
          initialValue: config.throttleMs,
          onChanged: (v) => config.throttleMs = v,
        ),
        const SizedBox(height: 8),
        Text(l10n.paramMappings, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          l10n.paramMappingsHint,
          style: TextStyle(color: Theme.of(context).colorScheme.outline, fontSize: 12),
        ),
        const SizedBox(height: 8),
        for (final (index, mapping) in config.mappings.indexed)
          _MappingCard(
            key: ObjectKey(mapping),
            mapping: mapping,
            onDelete: config.mappings.length <= 1 ? null : () => setState(() => config.mappings.removeAt(index)),
          ),
        OutlinedButton.icon(
          onPressed: () => setState(() {
            config.mappings.add(OscParamMapping(address: '/avatar/parameters/HR', format: OscValueFormat.intRaw));
          }),
          icon: const Icon(Icons.add),
          label: Text(l10n.addParam),
        ),
      ],
    );
  }
}

class _MappingCard extends StatefulWidget {
  final OscParamMapping mapping;
  final VoidCallback? onDelete;

  const _MappingCard({super.key, required this.mapping, this.onDelete});

  @override
  State<_MappingCard> createState() => _MappingCardState();
}

class _MappingCardState extends State<_MappingCard> {
  String _formatName(AppLocalizations l10n, OscValueFormat format) {
    return switch (format) {
      OscValueFormat.intRaw => l10n.formatIntRaw,
      OscValueFormat.floatRaw => l10n.formatFloatRaw,
      OscValueFormat.floatNormalized => l10n.formatFloatNormalized,
      OscValueFormat.floatCentered => l10n.formatFloatCentered,
      OscValueFormat.boolAbove => l10n.formatBoolAbove,
    };
  }

  @override
  Widget build(BuildContext context) {
    final mapping = widget.mapping;
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: mapping.address,
                    decoration: InputDecoration(labelText: l10n.oscAddressLabel, isDense: true),
                    onChanged: (v) => mapping.address = v.trim(),
                  ),
                ),
                if (widget.onDelete != null)
                  IconButton(icon: const Icon(Icons.delete_outline), onPressed: widget.onDelete),
              ],
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<OscValueFormat>(
              initialValue: mapping.format,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.valueFormatLabel, isDense: true),
              items: [
                for (final format in OscValueFormat.values)
                  DropdownMenuItem(
                    value: format,
                    child: Text(_formatName(l10n, format), style: const TextStyle(fontSize: 14)),
                  ),
              ],
              onChanged: (v) {
                if (v != null) {
                  setState(() => mapping.format = v);
                }
              },
            ),
            if (mapping.format == OscValueFormat.floatNormalized) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: mapping.min.toStringAsFixed(0),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l10n.minBpmLabel, isDense: true),
                      onChanged: (v) => mapping.min = double.tryParse(v) ?? mapping.min,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      initialValue: mapping.max.toStringAsFixed(0),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l10n.maxBpmLabel, isDense: true),
                      onChanged: (v) => mapping.max = double.tryParse(v) ?? mapping.max,
                    ),
                  ),
                ],
              ),
            ],
            if (mapping.format == OscValueFormat.boolAbove) ...[
              const SizedBox(height: 8),
              TextFormField(
                initialValue: mapping.threshold.toString(),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.thresholdLabel, isDense: true),
                onChanged: (v) => mapping.threshold = int.tryParse(v) ?? mapping.threshold,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DiscoveryDialog extends StatefulWidget {
  const _DiscoveryDialog();

  @override
  State<_DiscoveryDialog> createState() => _DiscoveryDialogState();
}

class _DiscoveryDialogState extends State<_DiscoveryDialog> {
  final MdnsOscDiscovery _discovery = MdnsOscDiscovery();

  @override
  void initState() {
    super.initState();
    _discovery.addListener(_onUpdate);
    _discovery.start();
  }

  void _onUpdate() => setState(() {});

  @override
  void dispose() {
    _discovery.removeListener(_onUpdate);
    _discovery.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final targets = _discovery.targets;
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Row(
        children: [
          Text(l10n.discoveryTitle),
          const SizedBox(width: 12),
          const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: targets.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.discoverySearching),
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final target in targets)
                    ListTile(
                      title: Text(target.name),
                      subtitle: Text('${target.host}:${target.port}'),
                      enabled: target.host.isNotEmpty,
                      onTap: () => Navigator.pop(context, target),
                    ),
                ],
              ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancelAction)),
      ],
    );
  }
}
