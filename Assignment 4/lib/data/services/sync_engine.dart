import 'dart:async';

import 'package:uuid/uuid.dart';

import '../local/local_database.dart';
import '../models/registrar_models.dart';
import '../models/student_record.dart';
import '../models/sync_log_entry.dart';
import '../remote/student_cloud_data_source.dart';
import 'connectivity_service.dart';
import 'preferences_service.dart';

/// Background & on-demand bidirectional synchronization engine.
///
/// Conflict Resolution Policy (Version + UTC Timestamp Last-Write-Wins without silent overwrite):
/// Before pushing a local pending/failed record, the engine checks the remote
/// record by UUID `id`. If the remote record exists and differs from the local
/// record:
///   - If remote `updated_at` > local `updated_at`, OR timestamps match and
///     remote `version` > local `version`: the remote record is strictly newer.
///     We preserve the remote record locally (preventing silent overwrite) and
///     record a `'conflict'` audit entry in `sync_logs`.
///   - Otherwise: the local record is newer. We ensure `version` is strictly
///     monotonic (`max(local.version, remote.version + 1)`), upload via
///     idempotent UUID `upsert`, and record a `'conflict'` audit entry.
class SyncEngine {
  SyncEngine({
    required LocalDatabase localDatabase,
    required StudentCloudDataSource cloudDataSource,
    required ConnectivityMonitor connectivityMonitor,
    required PreferencesService preferencesService,
    this.onDataChanged,
    Uuid? uuid,
  })  : _db = localDatabase,
        _cloud = cloudDataSource,
        _connectivity = connectivityMonitor,
        _preferences = preferencesService,
        _uuid = uuid ?? const Uuid();

  final LocalDatabase _db;
  StudentCloudDataSource _cloud;
  final ConnectivityMonitor _connectivity;
  final PreferencesService _preferences;
  final VoidCallback? onDataChanged;
  final Uuid _uuid;

  StreamSubscription<bool>? _connectivitySub;
  Timer? _retryTimer;
  Future<SyncCycleSummary>? _activeSyncFuture;

  bool _autoSyncEnabled = true;
  int _retryIntervalSeconds = 60;
  bool _isOnline = false;
  bool _started = false;

  bool get isSyncing => _activeSyncFuture != null;
  bool get isOnline => _isOnline;
  StudentCloudDataSource get cloudDataSource => _cloud;

  Future<void> start({
    required bool autoSyncEnabled,
    required int retryIntervalSeconds,
  }) async {
    _autoSyncEnabled = autoSyncEnabled;
    _retryIntervalSeconds = retryIntervalSeconds;
    _isOnline = await _connectivity.hasNetworkInterface();

    if (!_started) {
      _started = true;
      _connectivitySub = _connectivity.onConnectivityChanged.listen((online) {
        final wasOffline = !_isOnline;
        _isOnline = online;
        onDataChanged?.call();

        if (online && _autoSyncEnabled && _cloud.isConfigured) {
          final reason = wasOffline
              ? 'Automatic sync triggered on internet reconnect'
              : 'Automatic sync on connectivity update';
          unawaited(syncAll(reason: reason, silentIfOffline: true));
        }
      });
    }

    _restartPeriodicTimer();
  }

  void updateCloudDataSource(StudentCloudDataSource nextCloud) {
    if (!identical(_cloud, nextCloud)) {
      _cloud.dispose();
      _cloud = nextCloud;
      onDataChanged?.call();
    }
  }

  void updateSyncPreferences({
    required bool autoSyncEnabled,
    required int retryIntervalSeconds,
  }) {
    _autoSyncEnabled = autoSyncEnabled;
    _retryIntervalSeconds = retryIntervalSeconds;
    _restartPeriodicTimer();
  }

  void _restartPeriodicTimer() {
    _retryTimer?.cancel();
    _retryTimer = null;
    if (!_autoSyncEnabled || _retryIntervalSeconds <= 0) return;

    _retryTimer = Timer.periodic(
      Duration(seconds: _retryIntervalSeconds),
      (_) async {
        if (!_autoSyncEnabled || !_cloud.isConfigured || isSyncing) return;
        final online = await _connectivity.hasNetworkInterface();
        _isOnline = online;
        if (!online) return;

        final dirty = await _db.getStudentsNeedingSync();
        if (dirty.isNotEmpty) {
          await syncAll(
            reason: 'Scheduled background retry',
            silentIfOffline: true,
          );
        }
      },
    );
  }

  /// Triggers an automatic background sync after local CRUD only if auto-sync is
  /// enabled, cloud is configured, and a network interface is available.
  /// When offline, records remain safely in `pending` state without false failure.
  Future<SyncCycleSummary?> triggerAutoSyncIfEligible({
    String reason = 'Background auto-sync',
  }) async {
    if (!_autoSyncEnabled || !_cloud.isConfigured) {
      return null;
    }
    final online = await _connectivity.hasNetworkInterface();
    _isOnline = online;
    if (!online) {
      onDataChanged?.call();
      return null;
    }
    return syncAll(reason: reason, silentIfOffline: true);
  }

  Future<SyncCycleSummary> retryFailedOnly({
    String reason = 'Retry failed records',
  }) {
    return _runCoalesced(failedOnly: true, reason: reason, silentIfOffline: false);
  }

  Future<SyncCycleSummary> syncAll({
    String reason = 'Manual sync',
    bool silentIfOffline = false,
  }) {
    return _runCoalesced(
      failedOnly: false,
      reason: reason,
      silentIfOffline: silentIfOffline,
    );
  }

  Future<SyncCycleSummary> _runCoalesced({
    required bool failedOnly,
    required String reason,
    required bool silentIfOffline,
  }) {
    if (_activeSyncFuture != null) {
      return _activeSyncFuture!;
    }
    final future = _executeSyncCycle(
      failedOnly: failedOnly,
      reason: reason,
      silentIfOffline: silentIfOffline,
    );
    _activeSyncFuture = future;
    onDataChanged?.call();

    return future.whenComplete(() {
      _activeSyncFuture = null;
      onDataChanged?.call();
    });
  }

  Future<SyncCycleSummary> _executeSyncCycle({
    required bool failedOnly,
    required String reason,
    required bool silentIfOffline,
  }) async {
    final nowUtc = DateTime.now().toUtc();

    if (!_cloud.isConfigured) {
      if (!silentIfOffline) {
        await _log(
          operation: SyncOperation.update,
          status: SyncLogStatus.info,
          message:
              '$reason skipped: Supabase cloud endpoint is not configured yet.',
        );
      }
      return SyncCycleSummary(
        skippedReason: 'Cloud endpoint not configured',
        completedAt: nowUtc,
      );
    }

    final hasInterface = await _connectivity.hasNetworkInterface();
    _isOnline = hasInterface;

    if (!hasInterface && silentIfOffline) {
      return SyncCycleSummary(
        skippedReason: 'Device offline; pending records preserved locally',
        completedAt: nowUtc,
      );
    }

    var uploaded = 0;
    var pulled = 0;
    var conflictsResolved = 0;
    var failed = 0;

    // 1. Push phase: upload each dirty local record independently so partial
    // failures never prevent healthy records from syncing.
    final dirtyRecords = await _db.getStudentsNeedingSync(
      failedOnly: failedOnly,
    );

    for (final local in dirtyRecords) {
      try {
        await _db.updateSyncState(local.id, SyncStatus.syncing);
        onDataChanged?.call();

        final remote = await _cloud.fetchById(local.id);

        if (remote != null && local.hasContentDifference(remote)) {
          final remoteIsStrictlyNewer = remote.updatedAt.isAfter(local.updatedAt) ||
              (remote.updatedAt.isAtSameMomentAs(local.updatedAt) &&
                  remote.version > local.version);

          if (remoteIsStrictlyNewer) {
            // Preserve newer remote version instead of silently overwriting it.
            final resolvedLocal = remote.copyWith(
              syncStatus: SyncStatus.synced,
              clearLastError: true,
            );
            await _db.upsertStudent(resolvedLocal);
            conflictsResolved++;

            await _log(
              studentId: resolvedLocal.id,
              studentName: resolvedLocal.name,
              operation: SyncOperation.conflict,
              status: SyncLogStatus.info,
              message:
                  'Conflict resolved (Remote Wins): cloud v${remote.version} (${remote.updatedAt.toIso8601String()}) '
                  'was newer than local v${local.version} (${local.updatedAt.toIso8601String()}). '
                  'Preserved newer cloud record without silent overwrite.',
            );
            continue;
          } else {
            // Local is newer; ensure monotonic version before upserting.
            final nextVersion = local.version <= remote.version
                ? remote.version + 1
                : local.version;
            final toUpload = local.copyWith(version: nextVersion);
            final savedRemote = await _cloud.upsertStudent(toUpload);
            await _db.upsertStudent(
              savedRemote.copyWith(
                syncStatus: SyncStatus.synced,
                clearLastError: true,
              ),
            );
            conflictsResolved++;
            uploaded++;

            await _log(
              studentId: savedRemote.id,
              studentName: savedRemote.name,
              operation: SyncOperation.conflict,
              status: SyncLogStatus.success,
              message:
                  'Conflict resolved (Local Wins): uploaded local v${savedRemote.version} over older cloud v${remote.version}.',
            );
            continue;
          }
        }

        // No conflict (new record or identical content): idempotent UUID upsert.
        final savedRemote = await _cloud.upsertStudent(local);
        await _db.upsertStudent(
          savedRemote.copyWith(
            syncStatus: SyncStatus.synced,
            clearLastError: true,
          ),
        );
        uploaded++;

        final op = local.isDeleted
            ? SyncOperation.delete
            : (local.version == 1 ? SyncOperation.create : SyncOperation.update);

        await _log(
          studentId: savedRemote.id,
          studentName: savedRemote.name,
          operation: op,
          status: SyncLogStatus.success,
          message: local.isDeleted
              ? 'Synced soft-delete tombstone (v${savedRemote.version}) to cloud.'
              : 'Synced ${savedRemote.rollNumber} (v${savedRemote.version}) to cloud.',
        );
      } catch (e) {
        failed++;
        final errorMessage = e is CloudSyncException ? e.message : e.toString();
        await _db.updateSyncState(
          local.id,
          SyncStatus.failed,
          lastError: errorMessage,
        );
        await _log(
          studentId: local.id,
          studentName: local.name,
          operation: local.isDeleted
              ? SyncOperation.delete
              : (local.version == 1
                  ? SyncOperation.create
                  : SyncOperation.update),
          status: SyncLogStatus.failed,
          message: 'Sync failed for ${local.rollNumber}: $errorMessage',
        );
      }
    }

    // 2. Pull phase: retrieve records created/updated on other devices.
    if (!failedOnly) {
      try {
        final remoteRecords = await _cloud.fetchAll();
        for (final remote in remoteRecords) {
          final existingLocal = await _db.getStudentById(remote.id);

          if (existingLocal == null) {
            // Guard against active roll/registration collision with an unsynced local student.
            if (!remote.isDeleted) {
              final rollConflict = await _db.findDuplicateRollNumber(
                remote.rollNumber,
              );
              final regConflict = await _db.findDuplicateRegistrationNumber(
                remote.registrationNumber,
              );
              if (rollConflict != null || regConflict != null) {
                await _log(
                  studentId: remote.id,
                  studentName: remote.name,
                  operation: SyncOperation.conflict,
                  status: SyncLogStatus.failed,
                  message:
                      'Skipped pulling ${remote.rollNumber} because an active local record uses the same Roll or Registration Number.',
                );
                continue;
              }
            }

            await _db.upsertStudent(
              remote.copyWith(
                syncStatus: SyncStatus.synced,
                clearLastError: true,
              ),
            );
            pulled++;
            await _log(
              studentId: remote.id,
              studentName: remote.name,
              operation: SyncOperation.pull,
              status: SyncLogStatus.success,
              message:
                  'Pulled cloud record ${remote.rollNumber} (v${remote.version}).',
            );
          } else if (existingLocal.syncStatus == SyncStatus.synced &&
              (remote.updatedAt.isAfter(existingLocal.updatedAt) ||
                  remote.version > existingLocal.version ||
                  remote.hasContentDifference(existingLocal))) {
            await _db.upsertStudent(
              remote.copyWith(
                syncStatus: SyncStatus.synced,
                clearLastError: true,
              ),
            );
            pulled++;
          }
        }
      } catch (e) {
        final errorMessage = e is CloudSyncException ? e.message : e.toString();
        await _log(
          operation: SyncOperation.pull,
          status: SyncLogStatus.failed,
          message: 'Cloud pull failed: $errorMessage',
        );
      }
    }

    final completedAt = DateTime.now().toUtc();
    if (failed == 0) {
      await _preferences.setLastSyncAt(completedAt);
    }

    onDataChanged?.call();

    return SyncCycleSummary(
      uploaded: uploaded,
      pulled: pulled,
      conflictsResolved: conflictsResolved,
      failed: failed,
      completedAt: completedAt,
    );
  }

  Future<void> _log({
    String? studentId,
    String? studentName,
    required SyncOperation operation,
    required SyncLogStatus status,
    required String message,
  }) {
    return _db.insertSyncLog(
      SyncLogEntry(
        id: _uuid.v4(),
        studentId: studentId,
        studentName: studentName,
        operation: operation,
        status: status,
        message: message,
        timestamp: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> dispose() async {
    await _connectivitySub?.cancel();
    _retryTimer?.cancel();
    _cloud.dispose();
  }
}

typedef VoidCallback = void Function();
