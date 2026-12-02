import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/hive_boxes.dart';
import '../services/biometric_service.dart';

// ─── Theme ───────────────────────────────────────────────────────────────────

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(_load()) {
    // keep in sync
  }

  static ThemeMode _load() {
    final raw = settingsBox.get(AppConstants.keyThemeMode, defaultValue: 'system') as String;
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await settingsBox.put(AppConstants.keyThemeMode, value);
  }

  void toggle() {
    if (state == ThemeMode.light) {
      setThemeMode(ThemeMode.dark);
    } else {
      setThemeMode(ThemeMode.light);
    }
  }
}

// ─── Biometric ───────────────────────────────────────────────────────────────

final biometricEnabledProvider =
    StateNotifierProvider<BiometricEnabledNotifier, bool>((ref) {
  return BiometricEnabledNotifier();
});

class BiometricEnabledNotifier extends StateNotifier<bool> {
  BiometricEnabledNotifier() : super(false) {
    _load();
  }

  Future<void> _load() async {
    state = await BiometricService.instance.isEnabled;
  }

  Future<void> setEnabled(bool value) async {
    // Require successful auth before enabling
    if (value) {
      final ok = await BiometricService.instance.authenticate(
        reason: 'Confirm biometrics to enable lock',
      );
      if (!ok) return;
    }
    await BiometricService.instance.setEnabled(value);
    state = value;
  }
}
