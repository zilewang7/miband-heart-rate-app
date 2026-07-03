import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/profile.dart';

class BoundDevice {
  final String id;
  final String name;

  const BoundDevice({required this.id, required this.name});
}

/// Persistence for profiles and global settings via shared_preferences.
class ProfileStore {
  static const _profilesKey = 'profiles';
  static const _lastProfileIdKey = 'lastProfileId';
  static const _deviceIdKey = 'boundDeviceId';
  static const _deviceNameKey = 'boundDeviceName';
  static const _useMockKey = 'useMockSource';
  static const _connectionEnabledKey = 'connectionEnabled';

  final SharedPreferences _prefs;

  ProfileStore(this._prefs);

  static Future<ProfileStore> load() async {
    return ProfileStore(await SharedPreferences.getInstance());
  }

  List<Profile> readProfiles() {
    final raw = _prefs.getString(_profilesKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return [for (final item in list) Profile.fromJson(item as Map<String, dynamic>)];
  }

  Future<void> writeProfiles(List<Profile> profiles) async {
    await _prefs.setString(_profilesKey, jsonEncode([for (final p in profiles) p.toJson()]));
  }

  String? readLastProfileId() => _prefs.getString(_lastProfileIdKey);

  Future<void> writeLastProfileId(String id) async {
    await _prefs.setString(_lastProfileIdKey, id);
  }

  BoundDevice? readBoundDevice() {
    final id = _prefs.getString(_deviceIdKey);
    if (id == null || id.isEmpty) return null;
    return BoundDevice(id: id, name: _prefs.getString(_deviceNameKey) ?? '');
  }

  Future<void> writeBoundDevice(BoundDevice? device) async {
    if (device == null) {
      await _prefs.remove(_deviceIdKey);
      await _prefs.remove(_deviceNameKey);
    } else {
      await _prefs.setString(_deviceIdKey, device.id);
      await _prefs.setString(_deviceNameKey, device.name);
    }
  }

  bool readUseMock() => _prefs.getBool(_useMockKey) ?? false;

  Future<void> writeUseMock(bool value) async {
    await _prefs.setBool(_useMockKey, value);
  }

  bool readConnectionEnabled() => _prefs.getBool(_connectionEnabledKey) ?? true;

  Future<void> writeConnectionEnabled(bool value) async {
    await _prefs.setBool(_connectionEnabledKey, value);
  }
}
