import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:miband_heart_rate/core/log_buffer.dart';
import 'package:miband_heart_rate/models/heart_rate_sample.dart';
import 'package:miband_heart_rate/models/sink_config.dart';
import 'package:miband_heart_rate/models/sink_status.dart';
import 'package:miband_heart_rate/sinks/http_server_sink.dart';
import 'package:miband_heart_rate/sinks/osc_sink.dart';
import 'package:miband_heart_rate/sinks/ws_server_sink.dart';

HeartRateSample sampleOf(int bpm) => HeartRateSample(bpm: bpm, timestamp: DateTime.now());

void main() {
  final log = LogBuffer();

  test('HttpServerSink end-to-end on fixed port', () async {
    final sink = HttpServerSink(HttpServerSinkConfig(id: 't', port: 18030), log);
    await sink.start();
    expect(sink.status.value.state, SinkState.running);

    final client = HttpClient();
    try {
      // Widget page
      final pageRequest = await client.getUrl(Uri.parse('http://127.0.0.1:18030/'));
      final pageResponse = await pageRequest.close();
      expect(pageResponse.statusCode, 200);
      final pageBody = await pageResponse.transform(utf8.decoder).join();
      expect(pageBody, contains('heart-rate-number'));

      // /json with no data yet
      final emptyRequest = await client.getUrl(Uri.parse('http://127.0.0.1:18030/json'));
      final emptyResponse = await emptyRequest.close();
      expect(emptyResponse.statusCode, HttpStatus.noContent);
      await emptyResponse.drain<void>();

      // Long poll: request first, then push a sample.
      final pollRequest = await client.getUrl(Uri.parse('http://127.0.0.1:18030/heartrate'));
      final pollFuture = pollRequest.close();
      await Future.delayed(const Duration(milliseconds: 100));
      sink.onSample(sampleOf(72));
      final pollResponse = await pollFuture.timeout(const Duration(seconds: 3));
      expect(await pollResponse.transform(utf8.decoder).join(), '72');

      // /json now returns the sample
      final jsonRequest = await client.getUrl(Uri.parse('http://127.0.0.1:18030/json'));
      final jsonResponse = await jsonRequest.close();
      final jsonBody = jsonDecode(await jsonResponse.transform(utf8.decoder).join()) as Map<String, dynamic>;
      expect(jsonBody['bpm'], 72);
      expect(jsonBody['measured_at'], isNotEmpty);

      // 404
      final missingRequest = await client.getUrl(Uri.parse('http://127.0.0.1:18030/nope'));
      final missingResponse = await missingRequest.close();
      expect(missingResponse.statusCode, 404);
      await missingResponse.drain<void>();
    } finally {
      client.close(force: true);
      await sink.stop();
    }
  });

  test('WsServerSink broadcasts rendered template', () async {
    final sink = WsServerSink(
      WsServerSinkConfig(id: 't', port: 18031, payloadTemplate: '{"bpm":{{bpm}}}'),
      log,
    );
    await sink.start();
    expect(sink.status.value.state, SinkState.running);

    final socket = await WebSocket.connect('ws://127.0.0.1:18031');
    try {
      final firstMessage = socket.first;
      // Give the server a beat to register the client before broadcasting.
      await Future.delayed(const Duration(milliseconds: 100));
      sink.onSample(sampleOf(95));
      expect(await firstMessage.timeout(const Duration(seconds: 3)), '{"bpm":95}');
    } finally {
      await socket.close();
      await sink.stop();
    }
  });

  test('OscSink sends int and float mappings over UDP', () async {
    final receiver = await RawDatagramSocket.bind(InternetAddress.loopbackIPv4, 0);
    final received = <List<int>>[];
    final twoPackets = Completer<void>();
    receiver.listen((event) {
      if (event == RawSocketEvent.read) {
        final datagram = receiver.receive();
        if (datagram != null) {
          received.add(datagram.data);
          if (received.length >= 2 && !twoPackets.isCompleted) {
            twoPackets.complete();
          }
        }
      }
    });

    final sink = OscSink(
      OscSinkConfig(
        id: 't',
        host: '127.0.0.1',
        port: receiver.port,
        mappings: [
          OscParamMapping(address: '/avatar/parameters/HR', format: OscValueFormat.intRaw),
          OscParamMapping(address: '/avatar/parameters/FloatHR', format: OscValueFormat.floatCentered),
        ],
      ),
      log,
    );
    await sink.start();
    expect(sink.status.value.state, SinkState.running);

    sink.onSample(sampleOf(60));
    await twoPackets.future.timeout(const Duration(seconds: 3));

    final intPacket = received[0];
    final address = utf8.decode(intPacket.takeWhile((b) => b != 0).toList());
    expect(address, '/avatar/parameters/HR');
    // ",i" then 60 big-endian in the last 4 bytes.
    expect(intPacket.sublist(intPacket.length - 4), [0, 0, 0, 60]);

    final floatPacket = received[1];
    final floatAddress = utf8.decode(floatPacket.takeWhile((b) => b != 0).toList());
    expect(floatAddress, '/avatar/parameters/FloatHR');

    await sink.stop();
    receiver.close();
  });

  test('OscSink reports error for empty host', () async {
    final sink = OscSink(OscSinkConfig(id: 't', host: ''), log);
    await sink.start();
    expect(sink.status.value.state, SinkState.error);
  });
}
