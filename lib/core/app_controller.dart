import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import '../l10n/system_l10n.dart';
import '../models/heart_rate_sample.dart';
import '../models/profile.dart';
import '../services/foreground_service.dart';
import '../services/profile_store.dart';
import '../services/session_recorder.dart';
import '../services/session_store.dart';
import '../sinks/heart_rate_sink.dart';
import '../sinks/sink_factory.dart';
import 'ble_heart_rate_source.dart';
import 'heart_rate_hub.dart';
import 'heart_rate_source.dart';
import 'log_buffer.dart';
import 'mock_heart_rate_source.dart';

/// Owns profiles, the connection (source) and the forwarding (sinks).
///
/// Connection and forwarding have independent lifecycles: the connection is
/// on by default (persisted) and feeds the UI and the session recorder;
/// forwarding only creates/destroys sinks. The foreground service runs while
/// either is active.
///
/// Data flow: source → [HeartRateHub] (UI) + [SessionRecorder] + every sink.
class AppController extends ChangeNotifier {
  final HeartRateHub hub;
  final LogBuffer log;
  final SessionStore sessionStore;
  final ProfileStore _store;
  final SessionRecorder _recorder;

  AppController(this.hub, this.log, this._store, this.sessionStore)
      : _recorder = SessionRecorder(store: sessionStore, log: log) {
    _profiles = _store.readProfiles();
    final lastId = _store.readLastProfileId();
    _activeProfileId = _profiles.any((p) => p.id == lastId) ? lastId : _profiles.firstOrNull?.id;
    _boundDevice = _store.readBoundDevice();
    _useMock = _store.readUseMock();
    _connectionEnabled = _store.readConnectionEnabled();
  }

  List<Profile> _profiles = [];
  String? _activeProfileId;
  BoundDevice? _boundDevice;
  bool _useMock = false;
  bool _connectionEnabled = true;

  bool _forwarding = false;
  HeartRateSource? _source;
  List<HeartRateSink> _sinks = [];
  DateTime _lastNotificationUpdate = DateTime.fromMillisecondsSinceEpoch(0);

  List<Profile> get profiles => List.unmodifiable(_profiles);
  Profile? get activeProfile => _profiles.where((p) => p.id == _activeProfileId).firstOrNull;
  BoundDevice? get boundDevice => _boundDevice;
  bool get useMock => _useMock;
  bool get connectionEnabled => _connectionEnabled;
  bool get isForwarding => _forwarding;
  List<HeartRateSink> get sinks => List.unmodifiable(_sinks);

  /// Called once on app start: heals records left by an abnormal exit and
  /// brings the connection up if the user left it enabled.
  Future<void> init() async {
    try {
      await sessionStore.recover();
    } catch (e) {
      log.add('REC', 'Session recovery failed: $e', isError: true);
    }
    if (_connectionEnabled) {
      await _startSource();
      await _syncForegroundService();
    }
  }

  // ---- Connection lifecycle ----

  Future<void> setConnectionEnabled(bool value) async {
    _connectionEnabled = value;
    await _store.writeConnectionEnabled(value);
    notifyListeners();

    if (value) {
      await _startSource();
    } else {
      await _stopSource();
    }
    await _syncForegroundService();
  }

  Future<void> _startSource() async {
    if (_source != null) return;

    if (!_useMock && !await ensureBlePermissions()) {
      log.add('BLE', 'Missing Bluetooth permissions, cannot connect', isError: true);
      hub.setSourceState(SourceState.noPermission, null);
      return;
    }

    final source = _useMock
        ? MockHeartRateSource()
        : BleHeartRateSource(log: log, deviceId: _boundDevice?.id, deviceName: _boundDevice?.name);
    _source = source;
    await source.start(onSample: _onSample, onState: _onSourceState);
    notifyListeners();
  }

  Future<void> _stopSource() async {
    final source = _source;
    _source = null;
    await source?.stop();
    await _recorder.dispose();
    hub.reset();
    notifyListeners();
  }

  /// Re-request permissions after the user granted them in settings.
  Future<void> retryConnection() async {
    if (!_connectionEnabled || _source != null) return;
    await _startSource();
    await _syncForegroundService();
  }

  // ---- Forwarding lifecycle ----

  /// Starts sinks for the active profile. Returns false when no enabled
  /// channel is ready to run (all missing configuration).
  Future<bool> startForwarding() async {
    if (_forwarding) return true;
    final profile = activeProfile;
    if (profile == null) return false;

    final startable = profile.sinks.where((c) => c.enabled && c.validationIssue() == null).toList();
    if (startable.isEmpty) return false;

    _forwarding = true;
    notifyListeners();

    _sinks = [for (final config in startable) createSink(config, log)];
    for (final sink in _sinks) {
      await sink.start();
    }
    await sessionStore.appendSpanStart(DateTime.now(), profile.name);
    await _syncForegroundService();

    log.add('APP', 'Forwarding started (${profile.name}, ${_sinks.length} channels)');
    notifyListeners();
    return true;
  }

  Future<void> stopForwarding() async {
    if (!_forwarding) return;
    _forwarding = false;

    for (final sink in _sinks) {
      await sink.stop();
    }
    _sinks = [];

    await sessionStore.appendSpanStop(DateTime.now());
    await _syncForegroundService();
    log.add('APP', 'Forwarding stopped');
    notifyListeners();
  }

  // ---- Sample and state fan-out ----

  void _onSample(HeartRateSample sample) {
    hub.push(sample);
    _recorder.onSample(sample);
    for (final sink in _sinks) {
      sink.onSample(sample);
    }

    final now = DateTime.now();
    if (now.difference(_lastNotificationUpdate).inSeconds >= 3) {
      _lastNotificationUpdate = now;
      unawaited(ForegroundServiceManager.updateText(_notificationText(bpm: sample.bpm)));
    }
  }

  void _onSourceState(SourceState state, String? detail) {
    hub.setSourceState(state, detail);
    _recorder.onSourceState(state, detail);
    unawaited(ForegroundServiceManager.updateText(_notificationText(bpm: hub.latest?.bpm)));
  }

  // ---- Foreground service ----

  Future<void> _syncForegroundService() async {
    if (_connectionEnabled || _forwarding) {
      await ForegroundServiceManager.start(text: _notificationText(bpm: hub.latest?.bpm));
    } else {
      await ForegroundServiceManager.stop();
    }
  }

  String _notificationText({int? bpm}) {
    final l10n = systemL10n();
    final connection = switch (hub.sourceState) {
      SourceState.connected => bpm != null ? l10n.notifBpm(bpm) : l10n.stateConnected,
      SourceState.scanning || SourceState.connecting || SourceState.reconnecting => l10n.notifSearching,
      SourceState.noPermission => l10n.stateNoPermission,
      SourceState.stopped => l10n.stateStopped,
    };
    final forwarding = _forwarding ? l10n.notifForwarding(_sinks.length) : l10n.notifNotForwarding;
    return '$connection · $forwarding';
  }

  // ---- Profile management ----

  Future<void> selectProfile(String id) async {
    if (_activeProfileId == id) return;
    _activeProfileId = id;
    await _store.writeLastProfileId(id);
    notifyListeners();

    if (_forwarding) {
      await _swapSinks();
    }
  }

  /// Hot-swap sinks to the (possibly edited) active profile while running.
  Future<void> _swapSinks() async {
    final profile = activeProfile;
    if (profile == null) return;

    for (final sink in _sinks) {
      await sink.stop();
    }
    final startable = profile.sinks.where((c) => c.enabled && c.validationIssue() == null).toList();
    _sinks = [for (final config in startable) createSink(config, log)];
    for (final sink in _sinks) {
      await sink.start();
    }
    // A new profile means a new forwarding span in the history.
    await sessionStore.appendSpanStop(DateTime.now());
    await sessionStore.appendSpanStart(DateTime.now(), profile.name);
    log.add('APP', 'Applied profile "${profile.name}" (${_sinks.length} channels)');
    notifyListeners();
  }

  Future<void> addProfile(Profile profile, {bool select = true}) async {
    _profiles.add(profile);
    await _store.writeProfiles(_profiles);
    if (select) {
      await selectProfile(profile.id);
    } else {
      notifyListeners();
    }
  }

  /// Persists edits to an existing profile and re-applies it when active.
  Future<void> updateProfile(Profile profile) async {
    final index = _profiles.indexWhere((p) => p.id == profile.id);
    if (index < 0) return;
    _profiles[index] = profile;
    await _store.writeProfiles(_profiles);
    notifyListeners();

    if (_forwarding && profile.id == _activeProfileId) {
      await _swapSinks();
    }
  }

  Future<void> deleteProfile(String id) async {
    _profiles.removeWhere((p) => p.id == id);
    if (_activeProfileId == id) {
      _activeProfileId = _profiles.firstOrNull?.id;
      if (_forwarding) {
        if (_activeProfileId == null) {
          await stopForwarding();
        } else {
          await _swapSinks();
        }
      }
    }
    await _store.writeProfiles(_profiles);
    notifyListeners();
  }

  // ---- Global settings ----

  Future<void> bindDevice(BoundDevice? device) async {
    _boundDevice = device;
    await _store.writeBoundDevice(device);
    log.add('APP', device == null ? 'Device unbound' : 'Bound ${device.name.isEmpty ? device.id : device.name}');
    notifyListeners();
  }

  Future<void> setUseMock(bool value) async {
    if (_useMock == value) return;
    _useMock = value;
    await _store.writeUseMock(value);
    notifyListeners();

    // Restart the source so the change takes effect immediately.
    if (_connectionEnabled) {
      await _stopSource();
      await _startSource();
      await _syncForegroundService();
    }
  }

  Future<bool> ensureBlePermissions() async {
    if (!Platform.isAndroid) return true;
    final statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.notification,
    ].request();
    return statuses[Permission.bluetoothScan]!.isGranted && statuses[Permission.bluetoothConnect]!.isGranted;
  }
}
