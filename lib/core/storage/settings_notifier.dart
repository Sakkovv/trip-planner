import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier._(
    this._prefs, {
    required this._isDarkMode,
    required this._defaultRegion,
    this._avatarPath,
    this._debugHostOverride,
  });

  static const _darkKey = 'settings_dark_mode';
  static const _regionKey = 'settings_default_region';
  static const _avatarKey = 'settings_avatar_path';
  static const _hostKey = 'settings_debug_host';

  final SharedPreferences _prefs;
  bool _isDarkMode;
  String _defaultRegion;
  String? _avatarPath;
  String? _debugHostOverride;

  bool get isDarkMode => _isDarkMode;
  String get defaultRegion => _defaultRegion;
  String? get avatarPath => _avatarPath;
  String? get debugHostOverride => kDebugMode ? _debugHostOverride : null;

  static Future<SettingsNotifier> load([SharedPreferences? prefs]) async {
    final instance = prefs ?? await SharedPreferences.getInstance();
    return SettingsNotifier._(
      instance,
      isDarkMode: instance.getBool(_darkKey) ?? false,
      defaultRegion: instance.getString(_regionKey) ?? 'All',
      avatarPath: instance.getString(_avatarKey),
      debugHostOverride: instance.getString(_hostKey),
    );
  }

  Future<void> setDarkMode(bool value) async {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
    await _prefs.setBool(_darkKey, value);
  }

  Future<void> setDefaultRegion(String value) async {
    if (_defaultRegion == value) return;
    _defaultRegion = value;
    notifyListeners();
    await _prefs.setString(_regionKey, value);
  }

  Future<void> setAvatarPath(String? path) async {
    _avatarPath = path;
    notifyListeners();
    if (path == null) {
      await _prefs.remove(_avatarKey);
    } else {
      await _prefs.setString(_avatarKey, path);
    }
  }

  Future<void> setDebugHostOverride(String? host) async {
    if (!kDebugMode) return;
    _debugHostOverride = (host == null || host.trim().isEmpty)
        ? null
        : host.trim();
    notifyListeners();
    if (_debugHostOverride == null) {
      await _prefs.remove(_hostKey);
    } else {
      await _prefs.setString(_hostKey, _debugHostOverride!);
    }
  }
}
