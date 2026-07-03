import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_controller.dart';
import '../core/session_math.dart';
import '../l10n/app_localizations.dart';
import '../models/hr_session.dart';
import '../services/session_store.dart';
import 'session_detail_page.dart';

String formatDateTime(DateTime time) {
  String pad(int v) => v.toString().padLeft(2, '0');
  return '${time.year}-${pad(time.month)}-${pad(time.day)} ${pad(time.hour)}:${pad(time.minute)}';
}

String formatDuration(AppLocalizations l10n, Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes % 60;
  final seconds = duration.inSeconds % 60;
  if (hours > 0) return l10n.durationHoursMinutes(hours, minutes);
  if (minutes > 0) return l10n.durationMinutes(minutes);
  return l10n.durationSeconds(seconds);
}

/// Recorded sessions, newest first. Adjacent sessions with a gap of at most
/// ten minutes offer a merge action between their cards.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<SessionSummary>? _summaries;
  List<ForwardSpan> _spans = [];
  bool _showMergeActions = false;

  SessionStore get _store => context.read<AppController>().sessionStore;

  AppLocalizations get _l10n => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final store = _store;
    final openEnd = context.read<AppController>().isForwarding ? DateTime.now() : null;
    final summaries = await store.listSummaries();
    final spans = await store.readSpans(openEnd: openEnd);
    if (!mounted) return;
    setState(() {
      _summaries = summaries;
      _spans = spans;
    });
  }

  bool _hasForwarding(SessionSummary summary) {
    return clipSpans(_spans, summary.start, summary.end).isNotEmpty;
  }

  static bool _canMerge(SessionSummary earlier, SessionSummary later) {
    final gap = later.start.difference(earlier.end);
    return !gap.isNegative && gap <= SessionStore.mergeGapLimit;
  }

  void _toggleMergeActions() {
    final list = _summaries ?? [];
    final hasMergeable = [
      for (var i = 0; i + 1 < list.length; i++) _canMerge(list[i + 1], list[i]),
    ].any((v) => v);
    if (!_showMergeActions && !hasMergeable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_l10n.noMergeableSnack)),
      );
      return;
    }
    setState(() => _showMergeActions = !_showMergeActions);
  }

  Future<void> _merge(SessionSummary earlier, SessionSummary later) async {
    final l10n = _l10n;
    final gap = later.start.difference(earlier.end);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.mergeDialogTitle),
        content: Text(
          l10n.mergeDialogBody(
            formatDateTime(later.start),
            formatDateTime(earlier.start),
            formatDuration(l10n, gap),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancelAction)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.mergeAction)),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _store.merge(earlier.id, later.id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.mergeFailedSnack('$e'))));
      }
    }
    await _reload();
  }

  Future<void> _delete(SessionSummary summary) async {
    final l10n = _l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteRecordDialogTitle),
        content: Text(l10n.deleteRecordDialogBody(
          formatDateTime(summary.start),
          formatDuration(l10n, summary.duration),
        )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancelAction)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.deleteAction)),
        ],
      ),
    );
    if (confirmed != true) return;
    await _store.deleteSession(summary.id);
    await _reload();
  }

  Future<void> _deleteAll() async {
    final l10n = _l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.clearAllDialogTitle),
        content: Text(l10n.clearAllDialogBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancelAction)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.clearAction)),
        ],
      ),
    );
    if (confirmed != true) return;
    await _store.deleteAll();
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final summaries = _summaries;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.historyTitle),
        actions: [
          IconButton(
            tooltip: l10n.showMergeTooltip,
            isSelected: _showMergeActions,
            icon: const Icon(Icons.merge),
            onPressed: summaries == null ? null : _toggleMergeActions,
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'clear') {
                _deleteAll();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'clear', child: Text(l10n.clearAllMenu)),
            ],
          ),
        ],
      ),
      body: switch (summaries) {
        null => const Center(child: CircularProgressIndicator()),
        [] => Center(
            child: Text(l10n.noRecordsHint, style: TextStyle(color: Theme.of(context).colorScheme.outline)),
          ),
        final list => RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final summary = list[index];
                // List is newest-first; the next item is the earlier session.
                final earlier = index + 1 < list.length ? list[index + 1] : null;
                return Column(
                  children: [
                    _SessionCard(
                      summary: summary,
                      hasForwarding: _hasForwarding(summary),
                      onDelete: () => _delete(summary),
                      onChanged: _reload,
                    ),
                    if (_showMergeActions && earlier != null && _canMerge(earlier, summary))
                      _MergeDivider(
                        gap: summary.start.difference(earlier.end),
                        onMerge: () => _merge(earlier, summary),
                      ),
                  ],
                );
              },
            ),
          ),
      },
    );
  }
}

class _SessionCard extends StatelessWidget {
  final SessionSummary summary;
  final bool hasForwarding;
  final VoidCallback onDelete;
  final VoidCallback onChanged;

  const _SessionCard({
    required this.summary,
    required this.hasForwarding,
    required this.onDelete,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final stats = summary.stats;
    final gapNote = stats.gapMs > sessionGapThresholdMs
        ? ' · ${l10n.gapNote(formatDuration(l10n, Duration(milliseconds: stats.gapMs)))}'
        : '';
    return Card(
      child: ListTile(
        leading: const Icon(Icons.monitor_heart_outlined, color: Color(0xFFF20044)),
        title: Row(
          children: [
            Expanded(child: Text(formatDateTime(summary.start))),
            if (hasForwarding)
              Tooltip(
                message: l10n.hasForwardingTooltip,
                child: Icon(Icons.podcasts, size: 16, color: theme.colorScheme.primary),
              ),
          ],
        ),
        subtitle: Text(
          '${formatDuration(l10n, summary.duration)}$gapNote\n'
          '${l10n.statsLine(stats.avg, stats.max, stats.min)}'
          '${summary.device.isEmpty ? '' : ' · ${summary.device}'}',
          style: theme.textTheme.bodySmall,
        ),
        isThreeLine: true,
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => SessionDetailPage(summary: summary)),
          );
          onChanged();
        },
        onLongPress: onDelete,
      ),
    );
  }
}

class _MergeDivider extends StatelessWidget {
  final Duration gap;
  final VoidCallback onMerge;

  const _MergeDivider({required this.gap, required this.onMerge});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ActionChip(
        avatar: const Icon(Icons.merge, size: 16),
        label: Text(
          l10n.mergeChip(formatDuration(l10n, gap)),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        onPressed: onMerge,
      ),
    );
  }
}
