import 'package:shared_preferences/shared_preferences.dart';

import '../models/registrar_models.dart';

/// Reads compile-time --dart-define Supabase config and persists user-configured
/// cloud settings & app preferences in SharedPreferences.
/// Never hardcodes any private Supabase keys.
class PreferencesService {
  PreferencesService({SharedPreferences? sharedPreferences})
      : _prefs = sharedPreferences;

  static const String _envSupabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );
  static const String _envSupabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static const String _kSupabaseUrl = 'veritas_supabase_url';
  static const String _kSupabaseAnonKey = 'veritas_supabase_anon_key';
  static const String _kOnboardingCompleted = 'veritas_onboarding_completed';
  static const String _kAutoSyncEnabled = 'veritas_auto_sync_enabled';
  static const String _kRetryIntervalSeconds = 'veritas_retry_interval_seconds';
  static const String _kLastSyncAt = 'veritas_last_sync_at';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _ensurePrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<CloudConfig> loadCloudConfig() async {
    final prefs = await _ensurePrefs();
    final savedUrl = (prefs.getString(_kSupabaseUrl) ?? '').trim();
    final savedKey = (prefs.getString(_kSupabaseAnonKey) ?? '').trim();

    if (savedUrl.isNotEmpty && savedKey.isNotEmpty) {
      return CloudConfig(
        url: savedUrl,
        anonKey: savedKey,
        source: CloudConfigSource.preferences,
      );
    }

    final envUrl = _envSupabaseUrl.trim();
    final envKey = _envSupabaseAnonKey.trim();
    if (envUrl.isNotEmpty && envKey.isNotEmpty) {
      return CloudConfig(
        url: envUrl,
        anonKey: envKey,
        source: CloudConfigSource.dartDefine,
      );
    }

    return const CloudConfig(source: CloudConfigSource.unconfigured);
  }

  Future<CloudConfig> saveCloudConfig({
    required String url,
    required String anonKey,
  }) async {
    final prefs = await _ensurePrefs();
    final trimmedUrl = url.trim();
    final trimmedKey = anonKey.trim();
    await prefs.setString(_kSupabaseUrl, trimmedUrl);
    await prefs.setString(_kSupabaseAnonKey, trimmedKey);
    return loadCloudConfig();
  }

  Future<CloudConfig> clearSavedCloudConfig() async {
    final prefs = await _ensurePrefs();
    await prefs.remove(_kSupabaseUrl);
    await prefs.remove(_kSupabaseAnonKey);
    return loadCloudConfig();
  }

  Future<AppPreferences> loadAppPreferences() async {
    final prefs = await _ensurePrefs();
    final lastSyncIso = prefs.getString(_kLastSyncAt);
    return AppPreferences(
      onboardingCompleted: prefs.getBool(_kOnboardingCompleted) ?? false,
      autoSyncEnabled: prefs.getBool(_kAutoSyncEnabled) ?? true,
      retryIntervalSeconds: prefs.getInt(_kRetryIntervalSeconds) ?? 60,
      lastSyncAt: lastSyncIso != null
          ? DateTime.tryParse(lastSyncIso)?.toUtc()
          : null,
    );
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool(_kOnboardingCompleted, completed);
  }

  Future<void> setAutoSyncEnabled(bool enabled) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool(_kAutoSyncEnabled, enabled);
  }

  Future<void> setRetryIntervalSeconds(int seconds) async {
    final prefs = await _ensurePrefs();
    await prefs.setInt(_kRetryIntervalSeconds, seconds);
  }

  Future<void> setLastSyncAt(DateTime timestampUtc) async {
    final prefs = await _ensurePrefs();
    await prefs.setString(_kLastSyncAt, timestampUtc.toUtc().toIso8601String());
  }
}
