import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_controller.dart';
import '../core/heart_rate_hub.dart';
import '../core/heart_rate_source.dart';
import '../l10n/app_localizations.dart';
import '../models/profile.dart';
import '../models/sink_config.dart';
import '../services/profile_templates.dart';
import 'device_page.dart';
import 'history_page.dart';
import 'log_page.dart';
import 'profile_edit_page.dart';
import 'sink_edit_page.dart';
import 'widgets/heart_display.dart';
import 'widgets/hr_chart.dart';
import 'widgets/sink_status_list.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _toggleForwarding(BuildContext context, AppController controller) async {
    final l10n = AppLocalizations.of(context);
    if (controller.isForwarding) {
      await controller.stopForwarding();
      return;
    }
    final started = await controller.startForwarding();
    if (!started && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.noStartableSinks)),
      );
    }
  }

  /// Opens the sink edit page directly for a "needs configuration" row.
  Future<void> _configureSink(BuildContext context, AppController controller, SinkConfig config) async {
    final profile = controller.activeProfile;
    if (profile == null) return;
    final edited = await Navigator.push<SinkConfig>(
      context,
      MaterialPageRoute(builder: (_) => SinkEditPage(config: config.clone())),
    );
    if (edited == null) return;
    final updated = profile.clone();
    final index = updated.sinks.indexWhere((s) => s.id == config.id);
    if (index < 0) return;
    updated.sinks[index] = edited;
    await controller.updateProfile(updated);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final hub = context.watch<HeartRateHub>();
    final profile = controller.activeProfile;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: l10n.historyTooltip,
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryPage())),
          ),
          IconButton(
            tooltip: l10n.deviceTooltip,
            icon: const Icon(Icons.bluetooth),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DevicePage())),
          ),
          IconButton(
            tooltip: l10n.logTooltip,
            icon: const Icon(Icons.article_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LogPage())),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'mock') {
                controller.setUseMock(!controller.useMock);
              }
            },
            itemBuilder: (context) => [
              CheckedPopupMenuItem(value: 'mock', checked: controller.useMock, child: Text(l10n.useMockSource)),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          HeartDisplay(bpm: hub.latest?.bpm, sourceState: hub.sourceState, sourceDetail: hub.sourceDetail),
          Center(child: _ConnectionButton(controller: controller, sourceState: hub.sourceState)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
              child: HrChart(history: hub.history),
            ),
          ),
          const SizedBox(height: 16),
          _ProfileSelector(controller: controller),
          if (profile != null)
            Card(
              margin: const EdgeInsets.only(top: 8),
              child: SinkStatusList(
                configs: profile.sinks,
                runningSinks: controller.sinks,
                onConfigureTap: (config) => _configureSink(context, controller, config),
              ),
            ),
          const SizedBox(height: 96),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: profile == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _toggleForwarding(context, controller),
              backgroundColor: controller.isForwarding ? theme.colorScheme.errorContainer : null,
              foregroundColor: controller.isForwarding ? theme.colorScheme.onErrorContainer : null,
              icon: Icon(controller.isForwarding ? Icons.stop : Icons.play_arrow),
              label: Text(controller.isForwarding ? l10n.stopForwarding : l10n.startForwarding),
            ),
    );
  }
}

/// Text action under the heart display: close / reconnect / retry permission.
class _ConnectionButton extends StatelessWidget {
  final AppController controller;
  final SourceState sourceState;

  const _ConnectionButton({required this.controller, required this.sourceState});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!controller.connectionEnabled) {
      return TextButton.icon(
        onPressed: () => controller.setConnectionEnabled(true),
        icon: const Icon(Icons.bluetooth, size: 18),
        label: Text(l10n.reconnect),
      );
    }
    if (sourceState == SourceState.noPermission) {
      return TextButton.icon(
        onPressed: () => controller.retryConnection(),
        icon: const Icon(Icons.lock_open, size: 18),
        label: Text(l10n.retryPermission),
      );
    }
    return TextButton.icon(
      onPressed: () => controller.setConnectionEnabled(false),
      icon: const Icon(Icons.bluetooth_disabled, size: 18),
      label: Text(l10n.closeConnection),
      style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.outline),
    );
  }
}

class _ProfileSelector extends StatelessWidget {
  final AppController controller;

  const _ProfileSelector({required this.controller});

  Future<void> _createProfile(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final template = await showModalBottomSheet<ProfileTemplate?>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(l10n.newProfileSheetTitle, style: const TextStyle(fontWeight: FontWeight.bold))),
            for (final template in profileTemplates)
              ListTile(
                leading: const Icon(Icons.dashboard_customize_outlined),
                title: Text(template.name(l10n)),
                subtitle: Text(template.description(l10n)),
                onTap: () => Navigator.pop(context, template),
              ),
            ListTile(
              leading: const Icon(Icons.add),
              title: Text(l10n.blankProfile),
              onTap: () => Navigator.pop(context, null),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;

    final profile = template?.build(l10n) ?? Profile(id: newConfigId(), name: l10n.newProfileDefaultName);
    await controller.addProfile(profile);
    if (!context.mounted) return;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileEditPage(profileId: profile.id)));
  }

  @override
  Widget build(BuildContext context) {
    final profiles = controller.profiles;
    final active = controller.activeProfile;
    final l10n = AppLocalizations.of(context);

    if (profiles.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(l10n.noProfilesHint),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => _createProfile(context),
                icon: const Icon(Icons.add),
                label: Text(l10n.createFromTemplate),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: DropdownMenu<String>(
            expandedInsets: EdgeInsets.zero,
            label: Text(l10n.profileLabel),
            initialSelection: active?.id,
            dropdownMenuEntries: [
              for (final profile in profiles) DropdownMenuEntry(value: profile.id, label: profile.name),
            ],
            onSelected: (id) {
              if (id != null) {
                controller.selectProfile(id);
              }
            },
          ),
        ),
        IconButton(
          tooltip: l10n.editProfileTooltip,
          icon: const Icon(Icons.edit_outlined),
          onPressed: active == null
              ? null
              : () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ProfileEditPage(profileId: active.id)),
                  ),
        ),
        IconButton(
          tooltip: l10n.newProfileTooltip,
          icon: const Icon(Icons.add),
          onPressed: () => _createProfile(context),
        ),
      ],
    );
  }
}
