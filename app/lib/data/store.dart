/// 端末の中にデータを保存する。
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models.dart';
import '../domain/presets.dart';

/// 初めて開いたときの設定。ビルド時に `--dart-define-from-file` で家族ごとの
/// 設定ファイル（family_env.json）を渡すと、その値から始まる。
/// 上限額を渡さなければ、区分ごとの初期値（presets.dart）から始まる。
Profile initialProfile() {
  final category = MemberCategory.parse(
      const String.fromEnvironment('CATEGORY', defaultValue: 'university'));
  final (target, sub) = defaultLimitsFor(category);
  return Profile(
    name: const String.fromEnvironment('MEMBER_NAME', defaultValue: 'わたし'),
    category: category,
    targetLimit:
        int.tryParse(const String.fromEnvironment('TARGET_LIMIT')) ?? target,
    subLimit: int.tryParse(const String.fromEnvironment('SUB_LIMIT')) ?? sub,
    recipient: const String.fromEnvironment('RECIPIENT'),
  );
}

/// 保存先。テストでは差し替える。
abstract class DataStore {
  Future<AppData> load();
  Future<void> save(AppData data);
}

class PrefsDataStore implements DataStore {
  PrefsDataStore([SharedPreferencesAsync? prefs])
      : _prefs = prefs ?? SharedPreferencesAsync();

  static const _key = 'app_data_v1';
  final SharedPreferencesAsync _prefs;

  @override
  Future<AppData> load() async {
    final raw = await _prefs.getString(_key);
    if (raw == null) return AppData(profile: initialProfile());
    try {
      return AppData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return AppData(profile: initialProfile());
    }
  }

  @override
  Future<void> save(AppData data) =>
      _prefs.setString(_key, jsonEncode(data.toJson()));
}

class MemoryDataStore implements DataStore {
  MemoryDataStore([AppData? initial]) : _data = initial;
  AppData? _data;

  @override
  Future<AppData> load() async => _data ?? AppData(profile: initialProfile());

  @override
  Future<void> save(AppData data) async => _data = data;
}
