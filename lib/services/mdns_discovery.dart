import 'dart:async';

import 'package:bonsoir/bonsoir.dart';
import 'package:flutter/foundation.dart';

class DiscoveredOscTarget {
  final String name;
  final String host;
  final int port;

  const DiscoveredOscTarget({required this.name, required this.host, required this.port});
}

/// Browses `_osc._udp` services on the LAN. HeartBeatQuest (and other OSC
/// receivers) advertise themselves this way, so users can pick a target
/// without typing an IP.
class MdnsOscDiscovery extends ChangeNotifier {
  BonsoirDiscovery? _discovery;
  StreamSubscription? _subscription;
  final Map<String, DiscoveredOscTarget> _targets = {};
  bool _running = false;

  List<DiscoveredOscTarget> get targets => _targets.values.toList();
  bool get isRunning => _running;

  Future<void> start() async {
    if (_running) return;
    _running = true;
    _targets.clear();
    notifyListeners();

    final discovery = BonsoirDiscovery(type: '_osc._udp');
    _discovery = discovery;
    await discovery.initialize();

    _subscription = discovery.eventStream!.listen((event) {
      switch (event) {
        case BonsoirDiscoveryServiceFoundEvent():
          event.service.resolve(discovery.serviceResolver);
        case BonsoirDiscoveryServiceResolvedEvent():
          final service = event.service;
          final host = service.hostAddresses.firstOrNull ?? service.hostname ?? '';
          _targets[service.name] = DiscoveredOscTarget(
            name: service.name,
            host: host,
            port: service.port,
          );
          notifyListeners();
        case BonsoirDiscoveryServiceLostEvent():
          _targets.remove(event.service.name);
          notifyListeners();
        default:
          break;
      }
    });

    await discovery.start();
  }

  Future<void> stopDiscovery() async {
    _running = false;
    await _subscription?.cancel();
    _subscription = null;
    await _discovery?.stop();
    _discovery = null;
  }

  @override
  void dispose() {
    stopDiscovery();
    super.dispose();
  }
}
