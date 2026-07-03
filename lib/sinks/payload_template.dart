import '../models/heart_rate_sample.dart';

/// Renders a payload template against a sample.
///
/// Placeholders: {{bpm}} beats per minute, {{ts}} unix milliseconds,
/// {{iso}} ISO-8601 timestamp.
String renderPayloadTemplate(String template, HeartRateSample sample) {
  return template
      .replaceAll('{{bpm}}', sample.bpm.toString())
      .replaceAll('{{ts}}', sample.timestamp.millisecondsSinceEpoch.toString())
      .replaceAll('{{iso}}', sample.timestamp.toUtc().toIso8601String());
}
