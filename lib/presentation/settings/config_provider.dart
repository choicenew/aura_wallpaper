import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/app_theme.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/user_config.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

extension UserConfigTheme on UserConfig {
  Color get accentColor => AppTheme.getThemeColor(themeColor);
}

class ConfigNotifier extends Notifier<UserConfig> {
  static const _configKey = 'user_config';

  @override
  UserConfig build() {
    loadConfig();
    return UserConfig(
      shadowId: const Uuid().v4().substring(0, 8).toUpperCase(),
    );
  }

  Future<void> loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final configJson = prefs.getString(_configKey);
    if (configJson != null) {
      try {
        state = UserConfig.fromJson(json.decode(configJson));
      } catch (e) {
        // Old format - clear and use defaults
        await prefs.remove(_configKey);
      }
    }
  }

  Future<void> _saveConfig() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_configKey, json.encode(state.toJson()));
  }

  void setGender(String gender) {
    state = state.copyWith(gender: gender);
    _saveConfig();
  }

  void setAge(int age) {
    state = state.copyWith(age: age);
    _saveConfig();
  }

  void toggleTherapyMode(bool enabled) {
    state = state.copyWith(enableTherapy: enabled);
    _saveConfig();
  }

  void toggleEcoMode(bool enabled) {
    state = state.copyWith(enableEcoMode: enabled);
    _saveConfig();
  }

  void toggleWeatherAccess(bool enabled) {
    state = state.copyWith(enableWeather: enabled);
    _saveConfig();
  }

  void toggleDND(bool enabled) {
    state = state.copyWith(enableDND: enabled);
    _saveConfig();
  }

  void setWallpaperAlignment(String alignment) {
    state = state.copyWith(wallpaperAlignment: alignment);
    _saveConfig();
  }

  void setRefreshInterval(int minutes) {
    state = state.copyWith(refreshIntervalMinutes: minutes);
    _saveConfig();
  }

  void setThemeMode(String mode) {
    state = state.copyWith(themeMode: mode);
    _saveConfig();
  }

  void setLayoutMode(String mode) {
    state = state.copyWith(layoutMode: mode);
    _saveConfig();
  }

  void setThemeColor(String color) {
    state = state.copyWith(themeColor: color);
    _saveConfig();
  }

  void setShadowId(String id) {
    state = state.copyWith(shadowId: id);
    _saveConfig();
  }

  void setAutoChangeHome(bool enabled) {
    state = state.copyWith(enableAutoChangeHome: enabled);
    _saveConfig();
  }

  void setAutoChangeLock(bool enabled) {
    state = state.copyWith(enableAutoChangeLock: enabled);
    _saveConfig();
  }

  void setHomeCollectionIds(List<String> ids) {
    state = state.copyWith(homeCollectionIds: ids);
    _saveConfig();
  }

  void setLockCollectionIds(List<String> ids) {
    state = state.copyWith(lockCollectionIds: ids);
    _saveConfig();
  }

  void setBackupCollections(bool enabled) {
    state = state.copyWith(backupCollections: enabled);
    _saveConfig();
  }

  void setBackupDownloads(bool enabled) {
    state = state.copyWith(backupDownloads: enabled);
    _saveConfig();
  }

  void setBackupCollectionIds(List<String> ids) {
    state = state.copyWith(backupCollectionIds: ids);
    _saveConfig();
  }

  void setHomeWallpaperSource(String source) {
    state = state.copyWith(homeWallpaperSource: source);
    _saveConfig();
  }

  void setLockWallpaperSource(String source) {
    state = state.copyWith(lockWallpaperSource: source);
    _saveConfig();
  }

  void setSeparateHomeLock(bool enabled) {
    state = state.copyWith(separateHomeLock: enabled);
    _saveConfig();
  }

  void setPreloadCount(int count) {
    state = state.copyWith(preloadCount: count);
    _saveConfig();
  }
}

final configProvider =
    NotifierProvider<ConfigNotifier, UserConfig>(ConfigNotifier.new);
