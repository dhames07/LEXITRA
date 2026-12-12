import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/progress.dart';

class ProgressStore {
  static const String _key = 'lexitra.progress.v1';
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  Future<ProgressData> load() async {
    try {
      final String? raw = await _preferences.getString(_key);
      if (raw == null || raw.isEmpty) return const ProgressData();
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return ProgressData.fromJson(decoded);
      return const ProgressData();
    } on Object {
      // If local data is malformed or the platform store is unavailable, start
      // safely with a fresh local profile instead of crashing at launch.
      return const ProgressData();
    }
  }

  Future<void> save(ProgressData progress) async {
    await _preferences.setString(_key, jsonEncode(progress.toJson()));
  }

  Future<void> clear() async => _preferences.remove(_key);
}
