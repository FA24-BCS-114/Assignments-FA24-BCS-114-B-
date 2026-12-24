import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Indicates where the active Supabase credentials originated.
enum SupabaseConfigSource {
  dartDefine,
  localOverride,
  unconfigured,
}

/// Immutable description of the active Supabase connection settings.
class SupabaseConnectionInfo {
  const SupabaseConnectionInfo({
    required this.url,
    required this.anonKey,
    required this.source,
    required this.isInitialized,
    this.initializationError,
  });

  final String url;
  final String anonKey;
  final SupabaseConfigSource source;
  final bool isInitialized;
  final String? initializationError;

  bool get isConfigured =>
      SupabaseConfig.isValidSupabaseUrl(url) &&
      SupabaseConfig.isValidAnonKey(anonKey);

  bool get isReady => isConfigured && isInitialized;

  String get maskedHost {
    if (url.isEmpty) return 'Not configured';
    final uri = Uri.tryParse(url);
    return uri?.host.isNotEmpty == true ? uri!.host : url;
  }

  String get sourceLabel {
    switch (source) {
      case SupabaseConfigSource.dartDefine:
        return 'Compile-time (--dart-define)';
      case SupabaseConfigSource.localOverride:
        return 'Local device configuration';
      case SupabaseConfigSource.unconfigured:
        return 'Not connected';
    }
  }

  SupabaseConnectionInfo copyWith({
    String? url,
    String? anonKey,
    SupabaseConfigSource? source,
    bool? isInitialized,
    String? initializationError,
    bool clearError = false,
  }) {
    return SupabaseConnectionInfo(
      url: url ?? this.url,
      anonKey: anonKey ?? this.anonKey,
      source: source ?? this.source,
      isInitialized: isInitialized ?? this.isInitialized,
      initializationError: clearError
          ? null
          : (initializationError ?? this.initializationError),
    );
  }
}

/// Manages Supabase credentials safely without ever hardcoding secrets.
///
/// Resolution order:
/// 1. Optional local runtime override stored in [SharedPreferences]
/// 2. Compile-time `--dart-define=SUPABASE_URL=...` & `SUPABASE_ANON_KEY=...`
class SupabaseConfig {
  SupabaseConfig._();

  static const String _envUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );
  static const String _envAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  /// Deep-link redirect URL configured in AndroidManifest.xml and Supabase Auth.
  static const String authRedirectUrl =
      'pk.edu.comsats.fa24bcs114.vaultid://auth-callback';

  static const String _prefUrlKey = 'vault_id_114_supabase_url';
  static const String _prefAnonKey = 'vault_id_114_supabase_anon_key';

  static bool _sdkInitialized = false;

  static SupabaseConnectionInfo _current = const SupabaseConnectionInfo(
    url: _envUrl,
    anonKey: _envAnonKey,
    source: SupabaseConfigSource.unconfigured,
    isInitialized: false,
  );

  static SupabaseConnectionInfo get current => _current;

  static bool get hasCompileTimeConfig =>
      isValidSupabaseUrl(_envUrl) && isValidAnonKey(_envAnonKey);

  static bool isValidSupabaseUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    if (trimmed.contains('YOUR-PROJECT-REF') || trimmed.contains('example')) {
      return false;
    }
    final uri = Uri.tryParse(trimmed);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.host.contains('.');
  }

  static bool isValidAnonKey(String value) {
    final trimmed = value.trim();
    if (trimmed.length < 20) return false;
    if (trimmed.contains('YOUR_PUBLIC_SUPABASE_ANON_KEY')) return false;
    // Prevent accidental pasting of private service-role keys.
    if (trimmed.toLowerCase().contains('service_role')) return false;
    return true;
  }

  /// Loads saved local configuration (if any) or falls back to `--dart-define`,
  /// then initializes [Supabase] when valid credentials are present.
  static Future<SupabaseConnectionInfo> loadAndInitialize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = (prefs.getString(_prefUrlKey) ?? '').trim();
    final savedAnon = (prefs.getString(_prefAnonKey) ?? '').trim();

    String resolvedUrl = '';
    String resolvedAnon = '';
    SupabaseConfigSource source = SupabaseConfigSource.unconfigured;

    if (isValidSupabaseUrl(savedUrl) && isValidAnonKey(savedAnon)) {
      resolvedUrl = savedUrl;
      resolvedAnon = savedAnon;
      source = SupabaseConfigSource.localOverride;
    } else if (hasCompileTimeConfig) {
      resolvedUrl = _envUrl.trim();
      resolvedAnon = _envAnonKey.trim();
      source = SupabaseConfigSource.dartDefine;
    }

    if (source == SupabaseConfigSource.unconfigured) {
      _current = const SupabaseConnectionInfo(
        url: '',
        anonKey: '',
        source: SupabaseConfigSource.unconfigured,
        isInitialized: false,
      );
      return _current;
    }

    return _initializeSdk(
      url: resolvedUrl,
      anonKey: resolvedAnon,
      source: source,
    );
  }

  /// Saves a runtime Supabase connection in [SharedPreferences] and connects.
  static Future<SupabaseConnectionInfo> saveAndConnect({
    required String url,
    required String anonKey,
  }) async {
    final cleanUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
    final cleanAnon = anonKey.trim();

    if (!isValidSupabaseUrl(cleanUrl)) {
      throw const FormatException(
        'Enter a valid HTTPS Supabase Project URL (e.g. https://xyz.supabase.co).',
      );
    }
    if (!isValidAnonKey(cleanAnon)) {
      throw const FormatException(
        'Enter a valid public Supabase anon key (never use a service_role key).',
      );
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefUrlKey, cleanUrl);
    await prefs.setString(_prefAnonKey, cleanAnon);

    return _initializeSdk(
      url: cleanUrl,
      anonKey: cleanAnon,
      source: SupabaseConfigSource.localOverride,
    );
  }

  /// Clears any local runtime override and reverts to `--dart-define` if set.
  static Future<SupabaseConnectionInfo> clearLocalOverride() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefUrlKey);
    await prefs.remove(_prefAnonKey);

    if (_sdkInitialized) {
      try {
        await Supabase.instance.dispose();
      } catch (_) {
        // Ignore disposal errors when switching environments.
      }
      _sdkInitialized = false;
    }

    return loadAndInitialize();
  }

  static Future<SupabaseConnectionInfo> _initializeSdk({
    required String url,
    required String anonKey,
    required SupabaseConfigSource source,
  }) async {
    try {
      if (_sdkInitialized) {
        await Supabase.instance.dispose();
        _sdkInitialized = false;
      }

      await Supabase.initialize(
        url: url,
        publishableKey: anonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      _sdkInitialized = true;
      _current = SupabaseConnectionInfo(
        url: url,
        anonKey: anonKey,
        source: source,
        isInitialized: true,
      );
    } catch (error) {
      _sdkInitialized = false;
      _current = SupabaseConnectionInfo(
        url: url,
        anonKey: anonKey,
        source: source,
        isInitialized: false,
        initializationError: error.toString(),
      );
    }
    return _current;
  }

  /// Returns the active [SupabaseClient] if initialized, otherwise `null`.
  static SupabaseClient? get clientOrNull {
    if (!_sdkInitialized) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }
}
