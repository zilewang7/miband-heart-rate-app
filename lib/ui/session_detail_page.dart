import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_controller.dart';
import '../core/session_math.dart';
import '../l10n/app_localizations.dart';
import '../models/hr_session.dart';
import 'history_page.dart';

/// Full chart and forwarding spans of one recorded session. Gaps (no data)
/// break the line and are shaded grey. Selecting a forwarding span switches
/// the stats bar to that interval and highlights it on the chart.
class SessionDetailPage extends StatefulWidget {
  final SessionSummary summary;

  const SessionDetailPage({super.key, required this.summary});

  @override
  State<SessionDetailPage> createState() => _SessionDetailPageState();
}

class _SessionDetailPageState extends State<SessionDetailPage> {
  List<HrPoint>? _points;
  List<ForwardSpan> _spans = [];
  int? _selectedSpanIndex;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final controller = context.read<AppController>();
    final store = controller.sessionStore;
    final openEnd = controller.isForwarding ? DateTime.now() : null;
    final points = await store.readPoints(widget.summary.id);
    final spans = await store.readSpans(openEnd: openEnd);
    if (!mounted) return;
    setState(() {
      _points = points;
      _spans = clipSpans(spans, widget.summary.start, widget.summary.end);
    });
  }

  List<HrPoint> _pointsIn(ForwardSpan span) {
    final startMs = span.start.millisecondsSinceEpoch;
    final endMs = span.end.millisecondsSinceEpoch;
    return [
      for (final p in _points ?? <HrPoint>[])
        if (p.ts >= startMs && p.ts <= endMs) p,
    ];
  }

  void _toggleSpan(int index) {
    setState(() {
      _selectedSpanIndex = _selectedSpanIndex == index ? null : index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final points = _points;
    final selectedIndex = _selectedSpanIndex;
    final selectedSpan =
        (selectedIndex != null && selectedIndex < _spans.length) ? _spans[selectedIndex] : null;
    final l10n = AppLocalizations.of(context);

    final stats = selectedSpan == null ? summary.stats : computeStats(_pointsIn(selectedSpan));
    final duration =
        selectedSpan == null ? summary.duration : selectedSpan.end.difference(selectedSpan.start);

    return Scaffold(
      appBar: AppBar(title: Text(formatDateTime(summary.start))),
      // Header (stats + chart) stays fixed and only the span list scrolls in
      // the remaining space. When the viewport is too short for the header
      // itself (small window / landscape), fall back to whole-page scrolling.
      body: points == null
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final header = Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StatsBar(stats: stats, duration: duration),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
                          child: _SessionChart(points: points, window: selectedSpan, start: summary.start),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_spans.isNotEmpty)
                        Text(l10n.spansTitle, style: Theme.of(context).textTheme.titleMedium)
                      else
                        Text(l10n.noSpans, style: TextStyle(color: Theme.of(context).colorScheme.outline)),
                      const SizedBox(height: 8),
                    ],
                  ),
                );
                final spanList = ListView.builder(
                  shrinkWrap: constraints.maxHeight < _minFixedHeaderHeight,
                  physics: constraints.maxHeight < _minFixedHeaderHeight
                      ? const NeverScrollableScrollPhysics()
                      : null,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: _spans.length,
                  itemBuilder: (context, index) => _SpanTile(
                    span: _spans[index],
                    selected: index == selectedIndex,
                    onTap: () => _toggleSpan(index),
                  ),
                );
                if (constraints.maxHeight < _minFixedHeaderHeight) {
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [header, spanList],
                    ),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [header, Expanded(child: spanList)],
                );
              },
            ),
    );
  }
}

/// Below this viewport height the fixed header would leave no usable room
/// for the span list, so the whole page scrolls instead.
const double _minFixedHeaderHeight = 480;

String _timeRange(ForwardSpan span) {
  return '${formatDateTime(span.start).substring(11)} - ${formatDateTime(span.end).substring(11)}';
}

class _StatsBar extends StatelessWidget {
  final SessionStats stats;
  final Duration duration;

  const _StatsBar({required this.stats, required this.duration});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      (l10n.statDuration, formatDuration(l10n, duration)),
      (l10n.statAvg, '${stats.avg} bpm'),
      (l10n.statMax, '${stats.max} bpm'),
      (l10n.statMin, '${stats.min} bpm'),
      if (stats.gapMs > sessionGapThresholdMs)
        (l10n.statGap, formatDuration(l10n, Duration(milliseconds: stats.gapMs))),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          spacing: 24,
          runSpacing: 8,
          children: [
            for (final (label, value) in items)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  Text(value, style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _SessionChart extends StatelessWidget {
  static const _maxPointsTotal = 600;

  final List<HrPoint> points;

  /// When set, the chart zooms to this forwarding span: only its samples are
  /// drawn and both axes fit the interval. Null shows the whole session.
  final ForwardSpan? window;

  final DateTime start;

  const _SessionChart({required this.points, required this.window, required this.start});

  double _minutes(int ts) => (ts - start.millisecondsSinceEpoch) / 60000;

  @override
  Widget build(BuildContext context) {
    // Points inside the selected window drive the axis bounds; the line data
    // itself always covers the whole session so selecting a span animates as
    // a smooth zoom instead of swapping the curve.
    final visiblePoints = switch (window) {
      null => points,
      final w => [
          for (final p in points)
            if (p.ts >= w.start.millisecondsSinceEpoch && p.ts <= w.end.millisecondsSinceEpoch) p,
        ],
    };
    if (visiblePoints.length < 2) {
      return SizedBox(
        height: 220,
        child: Center(child: Text(AppLocalizations.of(context).tooFewSamples)),
      );
    }

    final theme = Theme.of(context);
    final segments = splitByGaps(points);
    final lineBars = <LineChartBarData>[];
    for (final segment in segments) {
      final budget =
          (_maxPointsTotal * segment.length / points.length).round().clamp(2, _maxPointsTotal);
      final reduced = downsample(segment, budget);
      lineBars.add(LineChartBarData(
        spots: [for (final p in reduced) FlSpot(_minutes(p.ts), p.bpm.toDouble())],
        color: const Color(0xFFF20044),
        barWidth: 2,
        dotData: const FlDotData(show: false),
        isCurved: false,
        belowBarData: BarAreaData(show: true, color: const Color(0x18F20044)),
      ));
    }

    // Grey bands mark holes between visible segments.
    final annotations = <VerticalRangeAnnotation>[];
    for (var i = 1; i < segments.length; i++) {
      annotations.add(VerticalRangeAnnotation(
        x1: _minutes(segments[i - 1].last.ts),
        x2: _minutes(segments[i].first.ts),
        color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
      ));
    }

    final bpmValues = visiblePoints.map((p) => p.bpm);
    final minY = (bpmValues.reduce((a, b) => a < b ? a : b) - 10).toDouble();
    final maxY = (bpmValues.reduce((a, b) => a > b ? a : b) + 10).toDouble();
    final windowRange = window;
    final minX = windowRange == null ? 0.0 : _minutes(windowRange.start.millisecondsSinceEpoch);
    final maxX = windowRange == null
        ? _minutes(points.last.ts)
        : _minutes(windowRange.end.millisecondsSinceEpoch);
    final totalMinutes = maxX - minX;

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          minX: minX,
          maxX: maxX <= minX ? minX + 1 : maxX,
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: (totalMinutes / 4).ceilToDouble().clamp(1, 600),
                maxIncluded: false,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text('${value.round()}m', style: theme.textTheme.bodySmall),
                ),
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                interval: ((maxY - minY) / 3).ceilToDouble().clamp(1, 100),
                minIncluded: false,
                maxIncluded: false,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text('${value.round()}', style: theme.textTheme.bodySmall),
                ),
              ),
            ),
          ),
          gridData: const FlGridData(drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          // Data covers the whole session even when zoomed to a span; clip
          // everything outside the animated axis range.
          clipData: const FlClipData.all(),
          lineTouchData: const LineTouchData(enabled: false),
          rangeAnnotations: RangeAnnotations(verticalRangeAnnotations: annotations),
          lineBarsData: lineBars,
        ),
        // Animate axis changes so selecting a span zooms smoothly.
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      ),
    );
  }
}

class _SpanTile extends StatelessWidget {
  final ForwardSpan span;
  final bool selected;
  final VoidCallback onTap;

  const _SpanTile({required this.span, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Card(
      color: selected ? theme.colorScheme.primaryContainer : null,
      child: ListTile(
        dense: true,
        selected: selected,
        leading: Icon(Icons.podcasts, color: theme.colorScheme.primary),
        title: Text(span.profile.isEmpty ? l10n.defaultSpanName : span.profile),
        subtitle: Text('${_timeRange(span)} · ${formatDuration(l10n, span.end.difference(span.start))}'),
        trailing: selected ? const Icon(Icons.check_circle, size: 18) : null,
        onTap: onTap,
      ),
    );
  }
}
