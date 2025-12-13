import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- 1. STATE ---
class SettingsState {
  final ThemeMode themeMode;

  SettingsState({this.themeMode = ThemeMode.system});

  // Helper untuk duplikasi state
  SettingsState copyWith({ThemeMode? themeMode}) {
    return SettingsState(themeMode: themeMode ?? this.themeMode);
  }
}

// --- 2. CONTROLLER ---
class SettingsController extends StateNotifier<SettingsState> {
  SettingsController() : super(SettingsState()) {
    _loadSettings();
  }

  // Load status Dark Mode dari memori HP
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('is_dark_mode');

    if (isDark != null) {
      state = SettingsState(
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      );
    }
  }

  // Fungsi untuk user mengganti tema
  Future<void> toggleTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark_mode', isDark);

    state = state.copyWith(
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
    );
  }
}

// --- 3. PROVIDER GLOBAL ---
final settingsProvider =
    StateNotifierProvider<SettingsController, SettingsState>((ref) {
      return SettingsController();
    });
