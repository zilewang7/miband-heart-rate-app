import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:provider/provider.dart';

import '../core/app_controller.dart';
import '../core/ble_heart_rate_source.dart';
import '../l10n/app_localizations.dart';
import '../services/profile_store.dart';

class DevicePage extends StatefulWidget {
  const DevicePage({super.key});

  @override
  State<DevicePage> createState() => _DevicePageState();
}

class _DevicePageState extends State<DevicePage> {
  final Map<String, ScanResult> _results = {};
  bool _scanning = false;
  StreamSubscription? _scanSub;

  @override
  void dispose() {
    _scanSub?.cancel();
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  Future<void> _toggleScan() async {
    final l10n = AppLocalizations.of(context);
    if (_scanning) {
      await FlutterBluePlus.stopScan();
      setState(() => _scanning = false);
      return;
    }

    final controller = context.read<AppController>();
    if (!await controller.ensureBlePermissions()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.needBlePermission)));
      }
      return;
    }

    setState(() {
      _results.clear();
      _scanning = true;
    });

    _scanSub ??= FlutterBluePlus.onScanResults.listen((results) {
      if (!mounted) return;
      setState(() {
        for (final result in results) {
          _results[result.device.remoteId.str] = result;
        }
      });
    });

    try {
      await FlutterBluePlus.adapterState.where((s) => s == BluetoothAdapterState.on).first.timeout(
            const Duration(seconds: 5),
            onTimeout: () => throw TimeoutException(l10n.bluetoothOff),
          );
      await FlutterBluePlus.startScan(
        withServices: [heartRateServiceGuid],
        timeout: const Duration(seconds: 20),
      );
      await FlutterBluePlus.isScanning.where((v) => v == false).first;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.scanFailedSnack('$e'))));
      }
    } finally {
      if (mounted) {
        setState(() => _scanning = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final bound = controller.boundDevice;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.devicePageTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.prerequisiteTitle, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(l10n.prerequisiteBody),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (bound != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.watch, color: Colors.green),
                title: Text(bound.name.isEmpty ? l10n.unknownDeviceName : bound.name),
                subtitle: Text(bound.id),
                trailing: TextButton(
                  onPressed: () => controller.bindDevice(null),
                  child: Text(l10n.unbindAction),
                ),
              ),
            )
          else
            Card(
              child: ListTile(
                leading: const Icon(Icons.watch_off_outlined),
                title: Text(l10n.noBoundDevice),
                subtitle: Text(l10n.noBoundDeviceHint),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _toggleScan,
            icon: _scanning
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.bluetooth_searching),
            label: Text(_scanning ? l10n.scanningAction : l10n.scanAction),
          ),
          const SizedBox(height: 8),
          for (final result in _results.values)
            Card(
              child: ListTile(
                leading: const Icon(Icons.monitor_heart_outlined),
                title: Text(
                  result.device.platformName.isEmpty ? l10n.unknownDeviceName : result.device.platformName,
                ),
                subtitle: Text(l10n.deviceSignal(result.device.remoteId.str, result.rssi)),
                trailing: Text(l10n.bindAction),
                onTap: () async {
                  await controller.bindDevice(
                    BoundDevice(id: result.device.remoteId.str, name: result.device.platformName),
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.boundSnack)));
                  }
                },
              ),
            ),
          if (_results.isEmpty && !_scanning)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.emptyScanHint,
                style: TextStyle(color: Theme.of(context).colorScheme.outline),
              ),
            ),
        ],
      ),
    );
  }
}
