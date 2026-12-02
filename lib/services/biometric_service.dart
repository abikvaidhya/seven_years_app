import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/hive_boxes.dart';

class BiometricService {
  BiometricService._();

  static final BiometricService instance = BiometricService._();

  final LocalAuthentication _localAuth = LocalAuthentication();

  // final FlutterSecureStorage _secure = const FlutterSecureStorage();

  bool _isAvailable = false;

  bool get isAvailable => _isAvailable;

  Future<void> init() async {
    try {
      _isAvailable = await _localAuth.canCheckBiometrics ||
          await _localAuth.isDeviceSupported();
    } catch (e) {
      debugPrint('Biometric init error: $e');
      _isAvailable = false;
    }
  }

  Future<bool> get isEnabled async {
    return settingsBox.get(AppConstants.keyBiometricEnabled,
        defaultValue: false) as bool;
  }

  Future<void> setEnabled(bool value) async {
    await settingsBox.put(AppConstants.keyBiometricEnabled, value);
  }

  /// Authenticates the user with biometrics.
  /// Returns true if successful or if biometrics are not required / unavailable.
  Future<bool> authenticate({
    String reason = 'Unlock Seven Years',
  }) async {
    if (!_isAvailable) return true;

    final enabled = await isEnabled;
    if (!enabled) return true;

    try {
      return await _localAuth.authenticate(
          localizedReason: reason, biometricOnly: false);
    } catch (e) {
      debugPrint('Biometric auth error: $e');
      return false;
    }
  }

  Future<List<BiometricType>> availableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (_) {
      return [];
    }
  }
}
