class AppConstants {
  AppConstants._();

  // ─── Branding ────────────────────────────────────────────────────────────
  static const String appName = 'Seven Years';
  static const String appTagline = 'Faith • Connection • Forever';

  // ─── Matching ────────────────────────────────────────────────────────────
  static const int maxPhotosPerProfile = 6;
  static const int minAge = 18;
  static const int maxAge = 55;

  // ─── Prayer ──────────────────────────────────────────────────────────────
  static const int prayerFeedPageSize = 20;

  // ─── Local storage keys ──────────────────────────────────────────────────
  static const String hiveBoxSettings = 'app_settings';
  static const String hiveBoxCache = 'app_cache';
  static const String hiveBoxPrayers = 'prayers';
  static const String keyBiometricEnabled = 'biometric_enabled';
  static const String keyThemeMode = 'app_theme_mode';
  static const String keyOnboardingDone = 'onboarding_done';
}
