import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../models/heart_rate_sample.dart';
import 'heart_rate_source.dart';
import 'hr_parser.dart';
import 'log_buffer.dart';

final heartRateServiceGuid = Guid('180D');
final heartRateMeasurementGuid = Guid('2A37');

/// Connects to a standard BLE heart rate device and keeps the connection
/// alive until [stop] is called, reconnecting with exponential backoff.
///
/// Mi Band exposes this service when heart rate broadcast is enabled on the band.
class BleHeartRateSource implements HeartRateSource {
  /// Remote id of the bound device; may not match after the band rotates
  /// its random address, so [deviceName] is used as a fallback match.
  final String? deviceId;

  /// Advertised name of the bound device.
  final String? deviceName;

  final LogBuffer log;

  BleHeartRateSource({required this.log, this.deviceId, this.deviceName});

  bool _stopped = true;
  BluetoothDevice? _device;
  final List<StreamSubscription> _subscriptions = [];
  Completer<String>? _disconnectWaiter;
  void Function(HeartRateSample)? _onSample;
  void Function(SourceState, String?)? _onState;
  int _retrySeconds = 2;

  @override
  Future<void> start({
    required void Function(HeartRateSample sample) onSample,
    required void Function(SourceState state, String? detail) onState,
  }) async {
    _onSample = onSample;
    _onState = onState;
    _stopped = false;
    _retrySeconds = 2;
    unawaited(_runLoop());
  }

  /// Single owner of the connect → subscribe → wait-for-disconnect cycle.
  /// Listeners only feed [_disconnectWaiter]; they never start another loop,
  /// so reconnect loops cannot multiply.
  Future<void> _runLoop() async {
    while (!_stopped) {
      try {
        await _connectAndForward();
        if (_stopped) return;
        // Came back from a disconnect: retry with fresh backoff after a
        // short pause so a flapping device cannot spin the loop.
        _retrySeconds = 2;
        await Future.delayed(const Duration(seconds: 1));
      } catch (e) {
        if (_stopped) return;
        log.add('BLE', 'Connect failed: $e, retrying in ${_retrySeconds}s', isError: true);
        _onState?.call(SourceState.reconnecting, '$e');
        await Future.delayed(Duration(seconds: _retrySeconds));
        _retrySeconds = (_retrySeconds * 2).clamp(2, 30);
      } finally {
        _cancelSubscriptions();
      }
    }
  }

  /// Connects, subscribes to heart rate notifications and returns when the
  /// device disconnects (or the source is stopped).
  Future<void> _connectAndForward() async {
    await FlutterBluePlus.adapterState.where((s) => s == BluetoothAdapterState.on).first;

    final device = await _findDevice();
    if (_stopped) return;
    _device = device;

    _onState?.call(SourceState.connecting, device.platformName);
    log.add('BLE', 'Connecting to ${device.platformName} (${device.remoteId})');

    await device.connect(timeout: const Duration(seconds: 15));

    // Subscribe only after connect: the stream replays the current state to
    // new listeners, so subscribing earlier would immediately see
    // `disconnected` and trigger a bogus reconnect.
    final waiter = Completer<String>();
    _disconnectWaiter = waiter;
    final connectionSub = device.connectionState
        .where((state) => state == BluetoothConnectionState.disconnected)
        .listen((_) {
      if (!waiter.isCompleted) {
        waiter.complete(device.disconnectReason?.description ?? 'unknown');
      }
    });
    _subscriptions.add(connectionSub);

    try {
      final services = await device.discoverServices();
      final hrService = services.where((s) => s.serviceUuid == heartRateServiceGuid).firstOrNull;
      if (hrService == null) {
        throw StateError('No heart rate service (0x180D) on device');
      }
      final hrCharacteristic =
          hrService.characteristics.where((c) => c.characteristicUuid == heartRateMeasurementGuid).firstOrNull;
      if (hrCharacteristic == null) {
        throw StateError('No heart rate measurement characteristic (0x2A37)');
      }

      final valueSub = hrCharacteristic.onValueReceived.listen((data) {
        final sample = parseHeartRateMeasurement(data, DateTime.now());
        if (sample != null) {
          _onSample?.call(sample);
        }
      });
      _subscriptions.add(valueSub);

      await hrCharacteristic.setNotifyValue(true);
      _onState?.call(SourceState.connected, device.platformName);
      log.add('BLE', 'Subscribed to heart rate notifications');
    } catch (e) {
      try {
        await device.disconnect();
      } catch (_) {
        // Best effort; the retry cycle handles the rest.
      }
      rethrow;
    }

    final reason = await waiter.future;
    if (_stopped) return;
    log.add('BLE', 'Disconnected: $reason', isError: true);
    _onState?.call(SourceState.reconnecting, reason);
  }

  /// Always scans instead of connecting by stored id: the band advertises
  /// with a rotating random address, so the id from a previous session may
  /// no longer exist. Matches by id first, then by advertised name.
  Future<BluetoothDevice> _findDevice() async {
    _onState?.call(SourceState.scanning, null);
    log.add('BLE', 'Scanning for heart rate devices (0x180D)…');

    final boundId = deviceId;
    final boundName = deviceName;
    final hasBinding = boundId != null && boundId.isNotEmpty;

    final completer = Completer<BluetoothDevice>();
    final scanSub = FlutterBluePlus.onScanResults.listen((results) {
      if (completer.isCompleted) return;
      for (final result in results) {
        final idMatches = hasBinding && result.device.remoteId.str == boundId;
        final nameMatches = hasBinding &&
            boundName != null &&
            boundName.isNotEmpty &&
            result.device.platformName == boundName;
        if (!hasBinding || idMatches || nameMatches) {
          completer.complete(result.device);
          return;
        }
      }
    });

    try {
      await FlutterBluePlus.startScan(withServices: [heartRateServiceGuid]);
      return await completer.future.timeout(
        const Duration(seconds: 60),
        onTimeout: () => throw TimeoutException('No heart rate device found within 60s; make sure heart rate broadcast is enabled'),
      );
    } finally {
      await scanSub.cancel();
      await FlutterBluePlus.stopScan();
    }
  }

  void _cancelSubscriptions() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
  }

  @override
  Future<void> stop() async {
    _stopped = true;
    _cancelSubscriptions();
    final waiter = _disconnectWaiter;
    if (waiter != null && !waiter.isCompleted) {
      waiter.complete('stopped');
    }
    _disconnectWaiter = null;
    final device = _device;
    _device = null;
    if (device != null) {
      try {
        await device.disconnect();
      } catch (_) {
        // Already disconnected.
      }
    }
    _onState?.call(SourceState.stopped, null);
  }
}
