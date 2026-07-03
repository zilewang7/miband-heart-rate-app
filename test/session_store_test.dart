import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:miband_heart_rate/models/hr_session.dart';
import 'package:miband_heart_rate/services/session_store.dart';

void main() {
  late Directory tempDir;
  late SessionStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hr_sessions');
    store = SessionStore(tempDir);
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  DateTime ms(int value) => DateTime.fromMillisecondsSinceEpoch(value);

  Future<String> writeSession(int startMs, List<(int, int)> samples, {bool closed = true}) async {
    final writer = await store.startSession(start: ms(startMs), device: 'Band');
    for (final (ts, bpm) in samples) {
      writer.add(HrPoint(ts, bpm));
    }
    if (closed) {
      await writer.close();
    } else {
      await writer.flush();
      // Simulate a killed app: the sink is abandoned without a footer.
    }
    return writer.id;
  }

  group('write and list', () {
    test('closed session round-trips meta, samples and footer stats', () async {
      final id = await writeSession(1000, [(1000, 70), (2000, 74), (3000, 78)]);

      final summaries = await store.listSummaries();
      expect(summaries, hasLength(1));
      final summary = summaries.single;
      expect(summary.id, id);
      expect(summary.device, 'Band');
      expect(summary.start, ms(1000));
      expect(summary.end, ms(3000));
      expect(summary.stats.count, 3);
      expect(summary.stats.avg, 74);

      final points = await store.readPoints(id);
      expect(points.map((p) => p.bpm), [70, 74, 78]);
    });

    test('session without samples is deleted on close', () async {
      await writeSession(1000, []);
      expect(await store.listSummaries(), isEmpty);
    });

    test('summaries are sorted newest first', () async {
      await writeSession(1000, [(1000, 70)]);
      await writeSession(99000, [(99000, 80)]);
      final summaries = await store.listSummaries();
      expect(summaries.map((s) => s.start), [ms(99000), ms(1000)]);
    });

    test('corrupted half-written line is skipped', () async {
      final id = await writeSession(1000, [(1000, 70), (2000, 74)], closed: false);
      final file = File('${tempDir.path}/$id.jsonl');
      await file.writeAsString('[3000,7', mode: FileMode.append);

      final points = await store.readPoints(id);
      expect(points.map((p) => p.bpm), [70, 74]);
    });
  });

  group('recover', () {
    test('unclosed session gets a footer from its last sample', () async {
      final id = await writeSession(1000, [(1000, 70), (5000, 90)], closed: false);

      await store.recover();

      final summaries = await store.listSummaries();
      expect(summaries.single.end, ms(5000));
      expect(summaries.single.stats.count, 2);
      // Footer is now persisted: truncating samples must not change the summary.
      final content = await File('${tempDir.path}/$id.jsonl').readAsString();
      expect(content.trim().split('\n').last, contains('"type":"end"'));
    });

    test('unclosed session without samples is removed', () async {
      await writeSession(1000, [], closed: false);
      await store.recover();
      expect(await store.listSummaries(), isEmpty);
      expect(await tempDir.list().toList(), isEmpty);
    });

    test('unpaired forwarding start is closed with the latest session end', () async {
      await writeSession(1000, [(1000, 70), (60000, 80)]);
      await store.appendSpanStart(ms(2000), 'Quest');

      await store.recover();

      final spans = await store.readSpans();
      expect(spans, hasLength(1));
      expect(spans.single.start, ms(2000));
      expect(spans.single.end, ms(60000));
      expect(spans.single.profile, 'Quest');
    });
  });

  group('spans', () {
    test('start/stop events pair up in order', () async {
      await store.appendSpanStart(ms(1000), 'A');
      await store.appendSpanStop(ms(2000));
      await store.appendSpanStart(ms(3000), 'B');
      await store.appendSpanStop(ms(4000));

      final spans = await store.readSpans();
      expect(spans.map((s) => s.profile), ['A', 'B']);
    });

    test('running span is closed with openEnd', () async {
      await store.appendSpanStart(ms(1000), 'A');
      final spans = await store.readSpans(openEnd: ms(9000));
      expect(spans.single.end, ms(9000));
    });
  });

  group('merge', () {
    test('merges adjacent sessions within the gap limit', () async {
      final earlier = await writeSession(1000, [(1000, 70), (2000, 72)]);
      final later = await writeSession(120000, [(120000, 80), (121000, 82)]);

      await store.merge(earlier, later);

      final summaries = await store.listSummaries();
      expect(summaries, hasLength(1));
      final merged = summaries.single;
      expect(merged.id, earlier);
      expect(merged.start, ms(1000));
      expect(merged.end, ms(121000));
      expect(merged.stats.count, 4);
      // The hole between the two recordings is preserved in the stats.
      expect(merged.stats.gapMs, 118000);

      final points = await store.readPoints(earlier);
      expect(points.map((p) => p.ts), [1000, 2000, 120000, 121000]);
    });

    test('rejects merge across more than the gap limit', () async {
      final earlier = await writeSession(1000, [(1000, 70)]);
      final later = await writeSession(1000000, [(1000000, 80)]);
      expect(() => store.merge(earlier, later), throwsStateError);
    });

    test('rejects wrong order', () async {
      final earlier = await writeSession(1000, [(1000, 70)]);
      final later = await writeSession(120000, [(120000, 80)]);
      expect(() => store.merge(later, earlier), throwsStateError);
    });
  });

  group('delete', () {
    test('deleteSession removes one file, deleteAll clears the directory', () async {
      final first = await writeSession(1000, [(1000, 70)]);
      await writeSession(99000, [(99000, 80)]);

      await store.deleteSession(first);
      expect(await store.listSummaries(), hasLength(1));

      await store.deleteAll();
      expect(await store.listSummaries(), isEmpty);
    });
  });
}
