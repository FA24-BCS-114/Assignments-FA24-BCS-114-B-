import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local/local_database.dart';
import '../data/models/registrar_models.dart';
import '../data/models/student_record.dart';
import '../data/models/sync_log_entry.dart';
import '../data/remote/student_cloud_data_source.dart';
import '../data/repositories/student_repository.dart';
import '../data/services/connectivity_service.dart';
import '../data/services/preferences_service.dart';
import '../data/services/sync_engine.dart';

typedef CloudDataSourceFactory = StudentCloudDataSource Function(
  CloudConfig config,
);

StudentCloudDataSource defaultCloudDataSourceFactory(CloudConfig config) {
  if (!config.isConfigured) {
    return const UnconfiguredCloudDataSource();
  }
  return SupabaseStudentRemoteDataSource(
    url: config.url,
    anonKey: config.anonKey,
  );
}

final localDatabaseProvider = Provider<LocalDatabase>((ref) {
  final db = LocalDatabase();
  ref.onDispose(() {
    unawaited(db.close());
  });
  return db;
});

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  return PreferencesService();
});

final connectivityMonitorProvider = Provider<ConnectivityMonitor>((ref) {
  return DeviceConnectivityMonitor();
});

final cloudDataSourceFactoryProvider = Provider<CloudDataSourceFactory>((ref) {
  return defaultCloudDataSourceFactory;
});

final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  return StudentRepository(localDatabase: ref.watch(localDatabaseProvider));
});

class RegistrarState {
  const RegistrarState({
    this.initialized = false,
    this.recoveredSyncCount = 0,
    this.students = const <StudentRecord>[],
    this.recentStudents = const <StudentRecord>[],
    this.stats = const DashboardStats(),
    this.syncLogs = const <SyncLogEntry>[],
    this.cloudConfig = const CloudConfig(),
    this.preferences = const AppPreferences(),
    this.isOnline = false,
    this.isSyncing = false,
    this.selectedTabIndex = 0,
    this.lastSyncSummary,
    this.statusMessage,
  });

  final bool initialized;
  final int recoveredSyncCount;
  final List<StudentRecord> students;
  final List<StudentRecord> recentStudents;
  final DashboardStats stats;
  final List<SyncLogEntry> syncLogs;
  final CloudConfig cloudConfig;
  final AppPreferences preferences;
  final bool isOnline;
  final bool isSyncing;
  final int selectedTabIndex;
  final SyncCycleSummary? lastSyncSummary;
  final String? statusMessage;

  RegistrarState copyWith({
    bool? initialized,
    int? recoveredSyncCount,
    List<StudentRecord>? students,
    List<StudentRecord>? recentStudents,
    DashboardStats? stats,
    List<SyncLogEntry>? syncLogs,
    CloudConfig? cloudConfig,
    AppPreferences? preferences,
    bool? isOnline,
    bool? isSyncing,
    int? selectedTabIndex,
    SyncCycleSummary? lastSyncSummary,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return RegistrarState(
      initialized: initialized ?? this.initialized,
      recoveredSyncCount: recoveredSyncCount ?? this.recoveredSyncCount,
      students: students ?? this.students,
      recentStudents: recentStudents ?? this.recentStudents,
      stats: stats ?? this.stats,
      syncLogs: syncLogs ?? this.syncLogs,
      cloudConfig: cloudConfig ?? this.cloudConfig,
      preferences: preferences ?? this.preferences,
      isOnline: isOnline ?? this.isOnline,
      isSyncing: isSyncing ?? this.isSyncing,
      selectedTabIndex: selectedTabIndex ?? this.selectedTabIndex,
      lastSyncSummary: lastSyncSummary ?? this.lastSyncSummary,
      statusMessage:
          clearStatusMessage ? null : (statusMessage ?? this.statusMessage),
    );
  }
}

class RegistrarController extends StateNotifier<RegistrarState> {
  RegistrarController({
    required LocalDatabase localDatabase,
    required StudentRepository repository,
    required PreferencesService preferencesService,
    required ConnectivityMonitor connectivityMonitor,
    required CloudDataSourceFactory cloudFactory,
  })  : _db = localDatabase,
        _repository = repository,
        _preferences = preferencesService,
        _connectivity = connectivityMonitor,
        _cloudFactory = cloudFactory,
        super(const RegistrarState());

  final LocalDatabase _db;
  final StudentRepository _repository;
  final PreferencesService _preferences;
  final ConnectivityMonitor _connectivity;
  final CloudDataSourceFactory _cloudFactory;

  SyncEngine? _syncEngine;
  bool _initializing = false;

  SyncEngine? get syncEngine => _syncEngine;

  Future<void> initialize() async {
    if (state.initialized || _initializing) return;
    _initializing = true;

    try {
      if (!kIsWeb) {
        await _db.open();
      }
      final recovered = await _db.recoverInterruptedSyncs();
      final cloudConfig = await _preferences.loadCloudConfig();
      final appPrefs = await _preferences.loadAppPreferences();
      final cloudSource = _cloudFactory(cloudConfig);

      _syncEngine = SyncEngine(
        localDatabase: _db,
        cloudDataSource: cloudSource,
        connectivityMonitor: _connectivity,
        preferencesService: _preferences,
        onDataChanged: () {
          if (mounted) {
            unawaited(refreshAll());
          }
        },
      );

      await _syncEngine!.start(
        autoSyncEnabled: appPrefs.autoSyncEnabled,
        retryIntervalSeconds: appPrefs.retryIntervalSeconds,
      );

      state = state.copyWith(
        initialized: true,
        recoveredSyncCount: recovered,
        cloudConfig: cloudConfig,
        preferences: appPrefs,
        isOnline: _syncEngine!.isOnline,
        isSyncing: _syncEngine!.isSyncing,
      );

      await refreshAll();

      // Kick off non-blocking startup sync if eligible and pending items exist.
      if (appPrefs.autoSyncEnabled &&
          cloudConfig.isConfigured &&
          _syncEngine!.isOnline) {
        unawaited(
          _syncEngine!.triggerAutoSyncIfEligible(
            reason: 'Startup sync check',
          ),
        );
      }
    } finally {
      _initializing = false;
    }
  }

  void setSelectedTab(int index) {
    if (index == state.selectedTabIndex) return;
    state = state.copyWith(selectedTabIndex: index);
  }

  Future<void> refreshAll() async {
    if (!mounted) return;
    final students = await _repository.listActiveStudents(
      filter: const StudentFilter(sortBy: StudentSortOption.recentlyUpdated),
    );
    final stats = await _repository.getDashboardStats();
    final logs = await _repository.getSyncLogs();
    final prefs = await _preferences.loadAppPreferences();
    if (!mounted) return;

    state = state.copyWith(
      students: students,
      recentStudents: students.take(6).toList(),
      stats: stats,
      syncLogs: logs,
      preferences: prefs,
      isOnline: _syncEngine?.isOnline ?? state.isOnline,
      isSyncing: _syncEngine?.isSyncing ?? false,
    );
  }

  Future<StudentRecord> addStudent({
    required String name,
    required String rollNumber,
    required String registrationNumber,
    required String email,
    required String phone,
    required String department,
    required int semester,
    String? address,
    String? gender,
    String? notes,
  }) async {
    final created = await _repository.addStudent(
      name: name,
      rollNumber: rollNumber,
      registrationNumber: registrationNumber,
      email: email,
      phone: phone,
      department: department,
      semester: semester,
      address: address,
      gender: gender,
      notes: notes,
    );
    await refreshAll();
    unawaited(
      _syncEngine?.triggerAutoSyncIfEligible(
        reason: 'Auto-sync after enrollment',
      ),
    );
    return created;
  }

  Future<StudentRecord> updateStudent({
    required String id,
    required String name,
    required String rollNumber,
    required String registrationNumber,
    required String email,
    required String phone,
    required String department,
    required int semester,
    String? address,
    String? gender,
    String? notes,
  }) async {
    final updated = await _repository.updateStudent(
      id: id,
      name: name,
      rollNumber: rollNumber,
      registrationNumber: registrationNumber,
      email: email,
      phone: phone,
      department: department,
      semester: semester,
      address: address,
      gender: gender,
      notes: notes,
    );
    await refreshAll();
    unawaited(
      _syncEngine?.triggerAutoSyncIfEligible(
        reason: 'Auto-sync after edit',
      ),
    );
    return updated;
  }

  Future<StudentRecord> deleteStudent(String id) async {
    final deleted = await _repository.softDeleteStudent(id);
    await refreshAll();
    unawaited(
      _syncEngine?.triggerAutoSyncIfEligible(
        reason: 'Auto-sync after soft delete',
      ),
    );
    return deleted;
  }

  Future<SyncCycleSummary> syncNow({String reason = 'Manual sync'}) async {
    final engine = _syncEngine;
    if (engine == null) {
      return SyncCycleSummary(
        skippedReason: 'Sync engine not initialized',
        completedAt: DateTime.now().toUtc(),
      );
    }
    final summary = await engine.syncAll(reason: reason);
    await refreshAll();
    if (mounted) {
      state = state.copyWith(lastSyncSummary: summary);
    }
    return summary;
  }

  Future<SyncCycleSummary> retryFailedSyncs() async {
    final engine = _syncEngine;
    if (engine == null) {
      return SyncCycleSummary(
        skippedReason: 'Sync engine not initialized',
        completedAt: DateTime.now().toUtc(),
      );
    }
    final summary = await engine.retryFailedOnly(
      reason: 'Manual retry of failed records',
    );
    await refreshAll();
    if (mounted) {
      state = state.copyWith(lastSyncSummary: summary);
    }
    return summary;
  }

  Future<void> clearSyncLogs() async {
    await _repository.clearSyncLogs();
    await refreshAll();
  }

  Future<bool> testCloudConnection({
    required String url,
    required String anonKey,
  }) async {
    final probeConfig = CloudConfig(
      url: url.trim(),
      anonKey: anonKey.trim(),
      source: CloudConfigSource.preferences,
    );
    if (!probeConfig.isConfigured) return false;
    final probe = _cloudFactory(probeConfig);
    try {
      return await probe.checkHealth();
    } finally {
      probe.dispose();
    }
  }

  Future<void> saveCloudConfiguration({
    required String url,
    required String anonKey,
  }) async {
    final nextConfig = await _preferences.saveCloudConfig(
      url: url,
      anonKey: anonKey,
    );
    final nextCloud = _cloudFactory(nextConfig);
    _syncEngine?.updateCloudDataSource(nextCloud);
    if (mounted) {
      state = state.copyWith(cloudConfig: nextConfig);
    }
    await refreshAll();
    if (state.preferences.autoSyncEnabled && nextConfig.isConfigured) {
      unawaited(
        _syncEngine?.triggerAutoSyncIfEligible(
          reason: 'Auto-sync after cloud configuration',
        ),
      );
    }
  }

  Future<void> clearCloudConfiguration() async {
    final nextConfig = await _preferences.clearSavedCloudConfig();
    final nextCloud = _cloudFactory(nextConfig);
    _syncEngine?.updateCloudDataSource(nextCloud);
    if (mounted) {
      state = state.copyWith(cloudConfig: nextConfig);
    }
    await refreshAll();
  }

  Future<void> setAutoSyncEnabled(bool enabled) async {
    await _preferences.setAutoSyncEnabled(enabled);
    final nextPrefs = state.preferences.copyWith(autoSyncEnabled: enabled);
    _syncEngine?.updateSyncPreferences(
      autoSyncEnabled: enabled,
      retryIntervalSeconds: nextPrefs.retryIntervalSeconds,
    );
    if (mounted) {
      state = state.copyWith(preferences: nextPrefs);
    }
  }

  Future<void> setRetryIntervalSeconds(int seconds) async {
    await _preferences.setRetryIntervalSeconds(seconds);
    final nextPrefs = state.preferences.copyWith(retryIntervalSeconds: seconds);
    _syncEngine?.updateSyncPreferences(
      autoSyncEnabled: nextPrefs.autoSyncEnabled,
      retryIntervalSeconds: seconds,
    );
    if (mounted) {
      state = state.copyWith(preferences: nextPrefs);
    }
  }

  Future<void> completeOnboarding() async {
    await _preferences.setOnboardingCompleted(true);
    if (mounted) {
      state = state.copyWith(
        preferences: state.preferences.copyWith(onboardingCompleted: true),
      );
    }
  }

  Future<void> resetOnboarding() async {
    await _preferences.setOnboardingCompleted(false);
    if (mounted) {
      state = state.copyWith(
        preferences: state.preferences.copyWith(onboardingCompleted: false),
      );
    }
  }

  @override
  void dispose() {
    unawaited(_syncEngine?.dispose());
    super.dispose();
  }
}

final registrarControllerProvider =
    StateNotifierProvider<RegistrarController, RegistrarState>((ref) {
  return RegistrarController(
    localDatabase: ref.watch(localDatabaseProvider),
    repository: ref.watch(studentRepositoryProvider),
    preferencesService: ref.watch(preferencesServiceProvider),
    connectivityMonitor: ref.watch(connectivityMonitorProvider),
    cloudFactory: ref.watch(cloudDataSourceFactoryProvider),
  );
});
