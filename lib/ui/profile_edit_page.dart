import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/app_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/profile.dart';
import '../models/sink_config.dart';
import 'sink_edit_page.dart';
import 'widgets/sink_status_list.dart';

/// Edits a working copy of the profile; changes persist on the save button.
class ProfileEditPage extends StatefulWidget {
  final String profileId;

  const ProfileEditPage({super.key, required this.profileId});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  Profile? _draft;
  late TextEditingController _nameController;

  AppLocalizations get _l10n => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    final original = context
        .read<AppController>()
        .profiles
        .where((p) => p.id == widget.profileId)
        .firstOrNull;
    _draft = original?.clone();
    _nameController = TextEditingController(text: _draft?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final draft = _draft;
    if (draft == null) return;
    draft.name = _nameController.text.trim().isEmpty ? draft.name : _nameController.text.trim();
    await context.read<AppController>().updateProfile(draft);
    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _addSink() async {
    final draft = _draft;
    if (draft == null) return;
    final l10n = _l10n;
    final config = await showModalBottomSheet<SinkConfig>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(l10n.addChannel, style: const TextStyle(fontWeight: FontWeight.bold))),
            ListTile(
              leading: const Icon(Icons.sports_esports),
              title: const Text('OSC'),
              subtitle: Text(l10n.oscSheetSubtitle),
              onTap: () => Navigator.pop(context, OscSinkConfig(id: newConfigId())),
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(l10n.sinkKindHttpServer),
              subtitle: Text(l10n.httpServerSheetSubtitle),
              onTap: () =>
                  Navigator.pop(context, HttpServerSinkConfig(id: newConfigId(), label: l10n.sinkKindHttpServer)),
            ),
            ListTile(
              leading: const Icon(Icons.swap_horiz),
              title: Text(l10n.sinkKindWsServer),
              subtitle: Text(l10n.wsServerSheetSubtitle),
              onTap: () =>
                  Navigator.pop(context, WsServerSinkConfig(id: newConfigId(), label: l10n.sinkKindWsServer)),
            ),
            ListTile(
              leading: const Icon(Icons.publish),
              title: Text(l10n.sinkKindHttpPush),
              subtitle: Text(l10n.httpPushSheetSubtitle),
              onTap: () =>
                  Navigator.pop(context, HttpPushSinkConfig(id: newConfigId(), label: l10n.sinkKindHttpPush)),
            ),
            ListTile(
              leading: const Icon(Icons.hub),
              title: const Text('MQTT'),
              subtitle: Text(l10n.mqttSheetSubtitle),
              onTap: () => Navigator.pop(context, MqttSinkConfig(id: newConfigId())),
            ),
          ],
        ),
      ),
    );
    if (config == null || !mounted) return;

    final edited = await Navigator.push<SinkConfig>(
      context,
      MaterialPageRoute(builder: (_) => SinkEditPage(config: config)),
    );
    if (edited != null) {
      setState(() => draft.sinks.add(edited));
    }
  }

  Future<void> _editSink(int index) async {
    final draft = _draft;
    if (draft == null) return;
    final edited = await Navigator.push<SinkConfig>(
      context,
      MaterialPageRoute(builder: (_) => SinkEditPage(config: draft.sinks[index].clone())),
    );
    if (edited != null) {
      setState(() => draft.sinks[index] = edited);
    }
  }

  Future<void> _onMenu(String action) async {
    final controller = context.read<AppController>();
    final draft = _draft;
    if (draft == null) return;
    final l10n = _l10n;
    switch (action) {
      case 'duplicate':
        final copy = draft.clone(newId: newConfigId(), newName: l10n.profileCopyName(draft.name));
        for (final sink in copy.sinks) {
          sink.id = newConfigId();
        }
        await controller.addProfile(copy, select: false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.duplicatedSnack)));
        }
      case 'export':
        await Clipboard.setData(ClipboardData(text: jsonEncode(draft.toJson())));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.exportedSnack)));
        }
      case 'import':
        final data = await Clipboard.getData(Clipboard.kTextPlain);
        try {
          final imported = Profile.fromJson(jsonDecode(data?.text ?? '') as Map<String, dynamic>);
          imported.id = draft.id;
          setState(() {
            _draft = imported;
            _nameController.text = imported.name;
          });
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.importFailedSnack)));
          }
        }
      case 'delete':
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.deleteProfileDialogTitle(draft.name)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancelAction)),
              FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.deleteAction)),
            ],
          ),
        );
        if (confirmed == true) {
          await controller.deleteProfile(draft.id);
          if (mounted) {
            Navigator.pop(context);
          }
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = _draft;
    final l10n = AppLocalizations.of(context);
    if (draft == null) {
      return Scaffold(body: Center(child: Text(l10n.profileNotFound)));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.editProfileTitle),
        actions: [
          PopupMenuButton<String>(
            onSelected: _onMenu,
            itemBuilder: (context) => [
              PopupMenuItem(value: 'duplicate', child: Text(l10n.duplicateMenu)),
              PopupMenuItem(value: 'export', child: Text(l10n.exportMenu)),
              PopupMenuItem(value: 'import', child: Text(l10n.importMenu)),
              PopupMenuItem(value: 'delete', child: Text(l10n.deleteMenu)),
            ],
          ),
          IconButton(tooltip: l10n.saveTooltip, icon: const Icon(Icons.check), onPressed: _save),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(labelText: l10n.profileNameLabel, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          Text(l10n.outputChannels, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final (index, sink) in draft.sinks.indexed)
            Card(
              child: ListTile(
                leading: Icon(sinkKindIcon(sink)),
                title: Text(sink.label),
                subtitle: Text(
                  '${sinkKindName(l10n, sink)} · ${sinkSummary(l10n, sink)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => _editSink(index),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: sink.enabled,
                      onChanged: (v) => setState(() => sink.enabled = v),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => setState(() => draft.sinks.removeAt(index)),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _addSink,
            icon: const Icon(Icons.add),
            label: Text(l10n.addChannel),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.saveHint,
            style: TextStyle(color: Theme.of(context).colorScheme.outline),
          ),
        ],
      ),
    );
  }
}
