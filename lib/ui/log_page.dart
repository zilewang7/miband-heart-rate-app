import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/log_buffer.dart';
import '../l10n/app_localizations.dart';

class LogPage extends StatelessWidget {
  const LogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final log = context.watch<LogBuffer>();
    final entries = log.entries.reversed.toList();
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.logTitle),
        actions: [
          IconButton(tooltip: l10n.clearTooltip, icon: const Icon(Icons.delete_sweep_outlined), onPressed: log.clear),
        ],
      ),
      body: entries.isEmpty
          ? Center(child: Text(l10n.noLogs))
          : ListView.builder(
              reverse: true,
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                final time = entry.time;
                final timeText = '${time.hour.toString().padLeft(2, '0')}:'
                    '${time.minute.toString().padLeft(2, '0')}:'
                    '${time.second.toString().padLeft(2, '0')}';
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '$timeText [${entry.tag}] ',
                          style: TextStyle(color: Theme.of(context).colorScheme.outline),
                        ),
                        TextSpan(
                          text: entry.message,
                          style: entry.isError ? const TextStyle(color: Colors.red) : null,
                        ),
                      ],
                    ),
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                );
              },
            ),
    );
  }
}
