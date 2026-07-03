import 'package:flutter/material.dart';

import '../../core/heart_rate_source.dart';
import '../../l10n/app_localizations.dart';

/// Big bpm number with a heart icon that beats at the actual heart rate.
class HeartDisplay extends StatefulWidget {
  final int? bpm;
  final SourceState sourceState;
  final String? sourceDetail;

  const HeartDisplay({super.key, required this.bpm, required this.sourceState, this.sourceDetail});

  @override
  State<HeartDisplay> createState() => _HeartDisplayState();
}

class _HeartDisplayState extends State<HeartDisplay> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _syncSpeed();
  }

  @override
  void didUpdateWidget(HeartDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncSpeed();
  }

  void _syncSpeed() {
    final bpm = widget.bpm;
    if (bpm != null && bpm > 0) {
      _controller.duration = Duration(milliseconds: 60000 ~/ bpm);
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _stateText {
    final l10n = AppLocalizations.of(context);
    return switch (widget.sourceState) {
      SourceState.stopped => l10n.stateStopped,
      SourceState.scanning => l10n.stateScanning,
      SourceState.connecting => l10n.stateConnecting,
      SourceState.connected => widget.sourceDetail ?? l10n.stateConnected,
      SourceState.reconnecting => l10n.stateReconnecting,
      SourceState.noPermission => l10n.stateNoPermission,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: Tween(begin: 0.85, end: 1.1).animate(
                CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
              ),
              child: const Icon(Icons.favorite, color: Color(0xFFF20044), size: 56),
            ),
            const SizedBox(width: 16),
            Text(
              widget.bpm?.toString() ?? '--',
              style: theme.textTheme.displayLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Text('bpm', style: theme.textTheme.titleMedium),
            ),
          ],
        ),
        Text(_stateText, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline)),
      ],
    );
  }
}
