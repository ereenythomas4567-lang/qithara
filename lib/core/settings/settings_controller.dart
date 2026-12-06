import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide user settings backed by SharedPreferences.
/// Sign-in is optional by design: no settings depend on an account.
class SettingsController extends AsyncNotifier<SettingsState> {
  late SharedPreferences _prefs;

  static const String _keyLocale = 'locale';
  static const String _keyTheme = 'themeMode';
  static const String _keyNotificationsEnabled = 'notificationsEnabled';
  static const String _keyEnabledTopics = 'enabledTopics';
  static const String _keyDownloadOverWifiOnly = 'downloadOverWifiOnly';

  @override
  Future<SettingsState> build() async {
    _prefs = await SharedPreferences.getInstance();
    return _load();
  }

  SettingsState _load() {
    final String locale = _prefs.getString(_keyLocale) ?? 'ar';
    final String theme = _prefs.getString(_keyTheme) ?? 'system';
    return SettingsState(
      locale: Locale(locale),
      themeMode: ThemeMode.values.firstWhere(
        (ThemeMode m) => m.name == theme,
        orElse: () => ThemeMode.system,
      ),
      notificationsEnabled: _prefs.getBool(_keyNotificationsEnabled) ?? true,
      enabledTopics:
          (_prefs.getStringList(_keyEnabledTopics) ??
                  <String>['news', 'new_hymns'])
              .toSet(),
      downloadOverWifiOnly: _prefs.getBool(_keyDownloadOverWifiOnly) ?? true,
    );
  }

  Future<void> setLocale(Locale locale) async {
    state = AsyncData(state.value!.copyWith(locale: locale));
    await _prefs.setString(_keyLocale, locale.languageCode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = AsyncData(state.value!.copyWith(themeMode: mode));
    await _prefs.setString(_keyTheme, mode.name);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    state = AsyncData(state.value!.copyWith(notificationsEnabled: value));
    await _prefs.setBool(_keyNotificationsEnabled, value);
  }

  Future<void> toggleTopic(String topic) async {
    final Set<String> topics = Set<String>.from(state.value!.enabledTopics);
    if (!topics.add(topic)) topics.remove(topic);
    state = AsyncData(state.value!.copyWith(enabledTopics: topics));
    await _prefs.setStringList(_keyEnabledTopics, topics.toList());
  }

  Future<void> setDownloadOverWifiOnly(bool value) async {
    state = AsyncData(state.value!.copyWith(downloadOverWifiOnly: value));
    await _prefs.setBool(_keyDownloadOverWifiOnly, value);
  }
}

class SettingsState {
  const SettingsState({
    this.locale = const Locale('ar'),
    this.themeMode = ThemeMode.system,
    this.notificationsEnabled = true,
    this.enabledTopics = const <String>{'news', 'new_hymns'},
    this.downloadOverWifiOnly = true,
  });

  final Locale locale;
  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final Set<String> enabledTopics;
  final bool downloadOverWifiOnly;

  SettingsState copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    bool? notificationsEnabled,
    Set<String>? enabledTopics,
    bool? downloadOverWifiOnly,
  }) =>
      SettingsState(
        locale: locale ?? this.locale,
        themeMode: themeMode ?? this.themeMode,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        enabledTopics: enabledTopics ?? this.enabledTopics,
        downloadOverWifiOnly: downloadOverWifiOnly ?? this.downloadOverWifiOnly,
      );
}

final AsyncNotifierProvider<SettingsController, SettingsState> settingsProvider =
    AsyncNotifierProvider<SettingsController, SettingsState>(
        SettingsController.new);
