import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:veritas_reg_114/data/local/local_database.dart';
import 'package:veritas_reg_114/data/models/registrar_models.dart';
import 'package:veritas_reg_114/data/models/student_record.dart';
import 'package:veritas_reg_114/data/models/sync_log_entry.dart';
import 'package:veritas_reg_114/data/remote/student_cloud_data_source.dart';
import 'package:veritas_reg_114/data/repositories/student_repository.dart';
import 'package:veritas_reg_114/data/services/connectivity_service.dart';
import 'package:veritas_reg_114/data/services/preferences_service.dart';
import 'package:veritas_reg_114/data/services/sync_engine.dart';
import 'package:veritas_reg_114/features/dashboard/main_dashboard_screen.dart';
import 'package:veritas_reg_114/features/shell/app_shell_screen.dart';
import 'package:veritas_reg_114/features/students/add_student_screen.dart';
import 'package:veritas_reg_114/features/sync/sync_dashboard_screen.dart';
import 'package:veritas_reg_114/main.dart';
import 'package:veritas_reg_114/providers/registrar_providers.dart';

class FakeConnectivityMonitor implements ConnectivityMonitor {
  FakeConnectivityMonitor({bool initialOnline = true})
      : _online = initialOnline;

  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  bool _online;

  void setOnline(bool online) {
    _online = online;
    _controller.add(online);
  }

  @override
  Future<bool> hasNetworkInterface() async => _online;

  @override
  Stream<bool> get onConnectivityChanged => _controller.stream;

  Future<void> dispose() => _controller.close();
}

/// Deterministic in-memory cloud adapter simulating Supabase PostgreSQL
/// with configurable outages, per-record failures, and upsert counters.
class FakeCloudDataSource implements StudentCloudDataSource {
  FakeCloudDataSource({
    this.configured = true,
    this.unreachable = false,
  });

  final bool configured;
  bool unreachable;
  final Map<String, StudentRecord> store = <String, StudentRecord>{};
  final Set<String> failingRecordIds = <String>{};
  int upsertCallCount = 0;

  @override
  bool get isConfigured => configured;

  @override
  String get endpointLabel => 'fake-cloud.supabase.test';

  @override
  Future<bool> checkHealth() async => configured && !unreachable;

  @override
  Future<StudentRecord?> fetchById(String id) async {
    if (unreachable) {
      throw const CloudSyncException(
        'Simulated cloud outage',
        code: 'network_error',
        isNetworkError: true,
      );
    }
    return store[id];
  }

  @override
  Future<List<StudentRecord>> fetchAll() async {
    if (unreachable) {
      throw const CloudSyncException(
        'Simulated cloud outage',
        code: 'network_error',
        isNetworkError: true,
      );
    }
    return store.values.toList();
  }

  @override
  Future<StudentRecord> upsertStudent(StudentRecord student) async {
    upsertCallCount++;
    if (unreachable) {
      throw const CloudSyncException(
        'Simulated cloud outage during upsert',
        code: 'network_error',
        isNetworkError: true,
      );
    }
    if (failingRecordIds.contains(student.id)) {
      throw const CloudSyncException(
        'Simulated transient server failure for single record',
        code: '503',
      );
    }
    final stored = student.copyWith(
      syncStatus: SyncStatus.synced,
      clearLastError: true,
    );
    store[stored.id] = stored;
    return stored;
  }

  @override
  void dispose() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  LocalDatabase.ensureInitializedForPlatform(forceFfi: true);

  late Directory tempDir;
  var dbSequence = 0;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('veritas_reg_114_tests_');
  });

  tearDownAll(() async {
    if (await tempDir.exists()) {
      try {
        await tempDir.delete(recursive: true);
      } on FileSystemException {
        // Ignore transient Windows file handle release delay in temp dir.
      }
    }
  });

  String nextDbPath() => p.join(tempDir.path, 'test_db_${++dbSequence}.db');

  group('Offline-First SQLite CRUD, Search, Filter & Duplicate Guardrails', () {
    test(
      'add, view, search, filter, update, and soft-delete student record',
      () async {
        final db = LocalDatabase(customPath: nextDbPath(), useFfi: true);
        await db.open();
        final repo = StudentRepository(localDatabase: db);

        final ayesha = await repo.addStudent(
          name: 'Ayesha Siddiqui',
          rollNumber: 'FA24-BCS-101',
          registrationNumber: 'CIIT/FA24-BCS-101/LHR',
          email: 'ayesha@university.edu.pk',
          phone: '+923001112233',
          department: 'Computer Science',
          semester: 4,
          gender: 'Female',
          address: 'Model Town, Lahore',
          notes: 'Dean Honor List',
        );

        final bilal = await repo.addStudent(
          name: 'Bilal Ahmad',
          rollNumber: 'FA24-BSE-205',
          registrationNumber: 'CIIT/FA24-BSE-205/LHR',
          email: 'bilal@university.edu.pk',
          phone: '+923009998877',
          department: 'Software Engineering',
          semester: 6,
        );

        // View by ID
        final fetched = await repo.getById(ayesha.id);
        expect(fetched, isNotNull);
        expect(fetched!.name, 'Ayesha Siddiqui');
        expect(fetched.syncStatus, SyncStatus.pending);
        expect(fetched.version, 1);

        // Search by roll number & registration number
        final searchByRoll = await repo.listActiveStudents(
          filter: const StudentFilter(query: 'bcs-101'),
        );
        expect(searchByRoll.map((s) => s.id), <String>[ayesha.id]);

        // Filter by department & semester
        final filteredDept = await repo.listActiveStudents(
          filter: const StudentFilter(
            department: 'Software Engineering',
            semester: 6,
          ),
        );
        expect(filteredDept.map((s) => s.id), <String>[bilal.id]);

        // Update student -> increments version and keeps pending
        final updated = await repo.updateStudent(
          id: ayesha.id,
          name: 'Ayesha Siddiqui Khan',
          rollNumber: 'FA24-BCS-101',
          registrationNumber: 'CIIT/FA24-BCS-101/LHR',
          email: 'ayesha.khan@university.edu.pk',
          phone: '+923001112233',
          department: 'Computer Science',
          semester: 5,
        );
        expect(updated.version, 2);
        expect(updated.semester, 5);
        expect(updated.syncStatus, SyncStatus.pending);

        // Soft-delete student -> tombstone preserved, excluded from active list
        final tombstoned = await repo.softDeleteStudent(bilal.id);
        expect(tombstoned.isDeleted, isTrue);
        expect(tombstoned.deletedAt, isNotNull);
        expect(tombstoned.syncStatus, SyncStatus.pending);

        final activeAfterDelete = await repo.listActiveStudents();
        expect(activeAfterDelete.map((s) => s.id), <String>[ayesha.id]);

        final stats = await repo.getDashboardStats();
        expect(stats.activeStudents, 1);
        expect(stats.tombstoneCount, 1);
        expect(stats.pendingSyncs, 2);

        await db.close();
      },
    );

    test(
      'prevents duplicate roll number and duplicate registration number (case-insensitive)',
      () async {
        final db = LocalDatabase(customPath: nextDbPath(), useFfi: true);
        await db.open();
        final repo = StudentRepository(localDatabase: db);

        final first = await repo.addStudent(
          name: 'Harry',
          rollNumber: 'FA24-BCS-114',
          registrationNumber: 'CIIT/FA24-BCS-114/LHR',
          email: 'harry@university.edu.pk',
          phone: '+923001234567',
          department: 'Computer Science',
          semester: 4,
        );

        // Duplicate Roll Number (different casing)
        await expectLater(
          () => repo.addStudent(
            name: 'Duplicate Roll Student',
            rollNumber: 'fa24-bcs-114',
            registrationNumber: 'CIIT/FA24-BCS-999/LHR',
            email: 'dup1@university.edu.pk',
            phone: '+923001234568',
            department: 'Computer Science',
            semester: 4,
          ),
          throwsA(
            isA<DuplicateStudentException>().having(
              (e) => e.field,
              'field',
              DuplicateField.rollNumber,
            ),
          ),
        );

        // Duplicate Registration Number (different casing)
        await expectLater(
          () => repo.addStudent(
            name: 'Duplicate Reg Student',
            rollNumber: 'FA24-BCS-999',
            registrationNumber: 'ciit/fa24-bcs-114/lhr',
            email: 'dup2@university.edu.pk',
            phone: '+923001234569',
            department: 'Computer Science',
            semester: 4,
          ),
          throwsA(
            isA<DuplicateStudentException>().having(
              (e) => e.field,
              'field',
              DuplicateField.registrationNumber,
            ),
          ),
        );

        // Editing self with same roll & reg number succeeds
        final selfEdited = await repo.updateStudent(
          id: first.id,
          name: 'Harry Verified',
          rollNumber: 'FA24-BCS-114',
          registrationNumber: 'CIIT/FA24-BCS-114/LHR',
          email: 'harry@university.edu.pk',
          phone: '+923001234567',
          department: 'Computer Science',
          semester: 5,
        );
        expect(selfEdited.name, 'Harry Verified');

        await db.close();
      },
    );
  });

  group('Background Sync Engine, Recovery, Partial Failure & Conflict Safety', () {
    test(
      'offline CRUD stays pending and automatically syncs when internet reconnects',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final prefs = PreferencesService();
        final db = LocalDatabase(customPath: nextDbPath(), useFfi: true);
        await db.open();
        final repo = StudentRepository(localDatabase: db);
        final cloud = FakeCloudDataSource(unreachable: false);
        final connectivity = FakeConnectivityMonitor(initialOnline: false);

        final syncedCompleter = Completer<void>();
        late SyncEngine engine;
        engine = SyncEngine(
          localDatabase: db,
          cloudDataSource: cloud,
          connectivityMonitor: connectivity,
          preferencesService: prefs,
          onDataChanged: () async {
            if (cloud.store.length == 1 && !syncedCompleter.isCompleted) {
              syncedCompleter.complete();
            }
          },
        );
        await engine.start(autoSyncEnabled: true, retryIntervalSeconds: 300);

        // Create student while offline
        final student = await repo.addStudent(
          name: 'Offline Student',
          rollNumber: 'FA24-BCS-301',
          registrationNumber: 'CIIT/FA24-BCS-301/LHR',
          email: 'offline@university.edu.pk',
          phone: '+923004445566',
          department: 'Artificial Intelligence',
          semester: 3,
        );

        // Trigger auto-sync check while offline -> skipped, stays pending
        await engine.triggerAutoSyncIfEligible();
        final offlineRecord = await db.getStudentById(student.id);
        expect(offlineRecord!.syncStatus, SyncStatus.pending);
        expect(cloud.store.isEmpty, isTrue);

        // Reconnect internet -> automatic sync triggers and uploads to cloud
        connectivity.setOnline(true);
        await syncedCompleter.future.timeout(const Duration(seconds: 5));
        // Allow SQLite post-upsert state update to settle
        await Future<void>.delayed(const Duration(milliseconds: 80));

        final syncedRecord = await db.getStudentById(student.id);
        expect(syncedRecord!.syncStatus, SyncStatus.synced);
        expect(cloud.store.containsKey(student.id), isTrue);

        await engine.dispose();
        await connectivity.dispose();
        await db.close();
      },
    );

    test(
      'handles partial failure gracefully (4 synced, 1 failed) and recovers via Retry Failed Sync',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final prefs = PreferencesService();
        final db = LocalDatabase(customPath: nextDbPath(), useFfi: true);
        await db.open();
        final repo = StudentRepository(localDatabase: db);
        final cloud = FakeCloudDataSource();
        final connectivity = FakeConnectivityMonitor(initialOnline: true);

        final created = <StudentRecord>[];
        for (var i = 1; i <= 5; i++) {
          created.add(
            await repo.addStudent(
              name: 'Batch Student $i',
              rollNumber: 'FA24-BCS-40$i',
              registrationNumber: 'CIIT/FA24-BCS-40$i/LHR',
              email: 'batch$i@university.edu.pk',
              phone: '+92300555000$i',
              department: 'Computer Science',
              semester: i,
            ),
          );
        }

        // Force only record #3 to fail during first sync
        final failingId = created[2].id;
        cloud.failingRecordIds.add(failingId);

        final engine = SyncEngine(
          localDatabase: db,
          cloudDataSource: cloud,
          connectivityMonitor: connectivity,
          preferencesService: prefs,
        );
        await engine.start(autoSyncEnabled: false, retryIntervalSeconds: 300);

        final firstSummary = await engine.syncAll(reason: 'Batch sync');
        expect(firstSummary.uploaded, 4);
        expect(firstSummary.failed, 1);

        final failedRow = await db.getStudentById(failingId);
        expect(failedRow!.syncStatus, SyncStatus.failed);
        expect(failedRow.lastError, contains('Simulated transient server failure'));

        final statsAfterPartial = await db.getDashboardStats();
        expect(statsAfterPartial.syncedRecords, 4);
        expect(statsAfterPartial.failedSyncs, 1);

        // Fix cloud failure and run Retry Failed Sync
        cloud.failingRecordIds.clear();
        final retrySummary = await engine.retryFailedOnly();
        expect(retrySummary.uploaded, 1);
        expect(retrySummary.failed, 0);

        final recoveredRow = await db.getStudentById(failingId);
        expect(recoveredRow!.syncStatus, SyncStatus.synced);
        expect(recoveredRow.lastError, isNull);
        expect(cloud.store.length, 5);

        await engine.dispose();
        await connectivity.dispose();
        await db.close();
      },
    );

    test(
      'app restart recovery preserves pending & interrupted syncing records and syncs cleanly',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final dbPath = nextDbPath();

        // Session 1: Create 2 students, simulate crash while 1 is mid-sync (`syncing`)
        final dbSession1 = LocalDatabase(customPath: dbPath, useFfi: true);
        await dbSession1.open();
        final repo1 = StudentRepository(localDatabase: dbSession1);

        final sPending = await repo1.addStudent(
          name: 'Pending Before Crash',
          rollNumber: 'FA24-BCS-501',
          registrationNumber: 'CIIT/FA24-BCS-501/LHR',
          email: 'pending@university.edu.pk',
          phone: '+923006667701',
          department: 'Data Science',
          semester: 2,
        );
        final sInterrupted = await repo1.addStudent(
          name: 'Interrupted Syncing',
          rollNumber: 'FA24-BCS-502',
          registrationNumber: 'CIIT/FA24-BCS-502/LHR',
          email: 'interrupted@university.edu.pk',
          phone: '+923006667702',
          department: 'Data Science',
          semester: 2,
        );
        await dbSession1.updateSyncState(sInterrupted.id, SyncStatus.syncing);
        await dbSession1.close();

        // Session 2: Reopen same SQLite DB file and execute crash recovery
        final dbSession2 = LocalDatabase(customPath: dbPath, useFfi: true);
        await dbSession2.open();
        final recoveredCount = await dbSession2.recoverInterruptedSyncs();
        expect(recoveredCount, 1);

        final recoveredRow = await dbSession2.getStudentById(sInterrupted.id);
        expect(recoveredRow!.syncStatus, SyncStatus.pending);

        // Sync both after restart
        final cloud = FakeCloudDataSource();
        final connectivity = FakeConnectivityMonitor(initialOnline: true);
        final engine = SyncEngine(
          localDatabase: dbSession2,
          cloudDataSource: cloud,
          connectivityMonitor: connectivity,
          preferencesService: PreferencesService(),
        );
        await engine.start(autoSyncEnabled: false, retryIntervalSeconds: 300);

        final summary = await engine.syncAll(reason: 'Post-restart sync');
        expect(summary.uploaded, 2);
        expect(summary.failed, 0);
        expect(cloud.store.containsKey(sPending.id), isTrue);
        expect(cloud.store.containsKey(sInterrupted.id), isTrue);

        await engine.dispose();
        await connectivity.dispose();
        await dbSession2.close();
      },
    );

    test(
      'idempotency: repeated sync cycles do not duplicate records in cloud or local DB',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final db = LocalDatabase(customPath: nextDbPath(), useFfi: true);
        await db.open();
        final repo = StudentRepository(localDatabase: db);
        final cloud = FakeCloudDataSource();
        final connectivity = FakeConnectivityMonitor(initialOnline: true);

        await repo.addStudent(
          name: 'Idempotent Student',
          rollNumber: 'FA24-BCS-601',
          registrationNumber: 'CIIT/FA24-BCS-601/LHR',
          email: 'idem@university.edu.pk',
          phone: '+923007778801',
          department: 'Physics',
          semester: 1,
        );

        final engine = SyncEngine(
          localDatabase: db,
          cloudDataSource: cloud,
          connectivityMonitor: connectivity,
          preferencesService: PreferencesService(),
        );
        await engine.start(autoSyncEnabled: false, retryIntervalSeconds: 300);

        final first = await engine.syncAll(reason: 'Run 1');
        final second = await engine.syncAll(reason: 'Run 2');
        final third = await engine.syncAll(reason: 'Run 3');

        expect(first.uploaded, 1);
        expect(second.uploaded, 0);
        expect(third.uploaded, 0);
        expect(cloud.store.length, 1);
        expect(cloud.upsertCallCount, 1);

        final localActive = await db.getActiveStudents();
        expect(localActive.length, 1);

        await engine.dispose();
        await connectivity.dispose();
        await db.close();
      },
    );

    test(
      'conflict resolution preserves strictly newer remote revision without silent overwrite and logs conflict',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final db = LocalDatabase(customPath: nextDbPath(), useFfi: true);
        await db.open();
        final repo = StudentRepository(localDatabase: db);
        final cloud = FakeCloudDataSource();
        final connectivity = FakeConnectivityMonitor(initialOnline: true);

        final local = await repo.addStudent(
          name: 'Stale Local Name',
          rollNumber: 'FA24-BCS-701',
          registrationNumber: 'CIIT/FA24-BCS-701/LHR',
          email: 'stale@university.edu.pk',
          phone: '+923008889901',
          department: 'Mathematics',
          semester: 3,
        );

        // Seed a strictly newer remote revision for the same UUID
        final newerRemote = local.copyWith(
          name: 'Authoritative Cloud Name',
          semester: 4,
          version: 3,
          updatedAt: local.updatedAt.add(const Duration(minutes: 10)),
          syncStatus: SyncStatus.synced,
        );
        cloud.store[local.id] = newerRemote;

        final engine = SyncEngine(
          localDatabase: db,
          cloudDataSource: cloud,
          connectivityMonitor: connectivity,
          preferencesService: PreferencesService(),
        );
        await engine.start(autoSyncEnabled: false, retryIntervalSeconds: 300);

        final summary = await engine.syncAll(reason: 'Conflict test');
        expect(summary.conflictsResolved, 1);
        expect(summary.failed, 0);

        // Cloud record was NOT silently overwritten
        expect(cloud.store[local.id]!.name, 'Authoritative Cloud Name');
        expect(cloud.store[local.id]!.version, 3);

        // Local record adopted the newer remote revision and marked synced
        final localAfter = await db.getStudentById(local.id);
        expect(localAfter!.name, 'Authoritative Cloud Name');
        expect(localAfter.semester, 4);
        expect(localAfter.syncStatus, SyncStatus.synced);

        // Conflict audit log recorded
        final logs = await db.getSyncLogs();
        expect(
          logs.any((l) => l.operation == SyncOperation.conflict),
          isTrue,
        );

        await engine.dispose();
        await connectivity.dispose();
        await db.close();
      },
    );

    test(
      'soft-delete tombstone synchronizes to cloud with deleted_at preserved',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final db = LocalDatabase(customPath: nextDbPath(), useFfi: true);
        await db.open();
        final repo = StudentRepository(localDatabase: db);
        final cloud = FakeCloudDataSource();
        final connectivity = FakeConnectivityMonitor(initialOnline: true);

        final student = await repo.addStudent(
          name: 'To Be Archived',
          rollNumber: 'FA24-BCS-801',
          registrationNumber: 'CIIT/FA24-BCS-801/LHR',
          email: 'archive@university.edu.pk',
          phone: '+923001122334',
          department: 'Business Administration',
          semester: 7,
        );

        final engine = SyncEngine(
          localDatabase: db,
          cloudDataSource: cloud,
          connectivityMonitor: connectivity,
          preferencesService: PreferencesService(),
        );
        await engine.start(autoSyncEnabled: false, retryIntervalSeconds: 300);

        // Initial sync
        await engine.syncAll(reason: 'Initial upload');
        expect(cloud.store[student.id]!.isDeleted, isFalse);

        // Soft delete locally and sync tombstone
        await repo.softDeleteStudent(student.id);
        final deleteSync = await engine.syncAll(reason: 'Tombstone sync');
        expect(deleteSync.uploaded, 1);
        expect(deleteSync.failed, 0);

        expect(cloud.store[student.id]!.isDeleted, isTrue);
        expect(cloud.store[student.id]!.deletedAt, isNotNull);

        final localAfter = await db.getStudentById(student.id);
        expect(localAfter!.isDeleted, isTrue);
        expect(localAfter.syncStatus, SyncStatus.synced);

        await engine.dispose();
        await connectivity.dispose();
        await db.close();
      },
    );
  });

  group('Widget Rendering Tests (Dashboard, Add Student, Sync Center)', () {
    testWidgets(
      'renders MainDashboardScreen, AddStudentScreen, and SyncDashboardScreen cleanly',
      (tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'veritas_onboarding_completed': true,
          'veritas_auto_sync_enabled': false,
          'veritas_supabase_url': 'https://demo.supabase.co',
          'veritas_supabase_anon_key': 'public-demo-key',
        });

        final db = LocalDatabase(customPath: nextDbPath(), useFfi: true);
        final cloud = FakeCloudDataSource();
        final connectivity = FakeConnectivityMonitor(initialOnline: true);

        final container = ProviderContainer(
          overrides: <Override>[
            localDatabaseProvider.overrideWithValue(db),
            connectivityMonitorProvider.overrideWithValue(connectivity),
            cloudDataSourceFactoryProvider.overrideWithValue((_) => cloud),
          ],
        );

        try {
          await tester.runAsync(() async {
            await container
                .read(registrarControllerProvider.notifier)
                .initialize();
            await container
                .read(registrarControllerProvider.notifier)
                .addStudent(
                  name: 'Harry',
                  rollNumber: 'FA24-BCS-114',
                  registrationNumber: 'CIIT/FA24-BCS-114/LHR',
                  email: 'harry@comsats.edu.pk',
                  phone: '+923001234567',
                  department: 'Computer Science',
                  semester: 4,
                );
          });

          // 1. Render AppShellScreen / MainDashboardScreen
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: const VeritasRegApp(home: AppShellScreen()),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(MainDashboardScreen), findsOneWidget);
          expect(find.text('VeritasReg 114'), findsOneWidget);
          expect(find.text('Total Students'), findsOneWidget);

          // Scroll down to verify Semester Distribution chart and Recent Student Records
          final dashboardScrollable = find.byType(Scrollable).first;
          await tester.scrollUntilVisible(
            find.text('Semester Distribution'),
            250,
            scrollable: dashboardScrollable,
          );
          expect(find.text('Semester Distribution'), findsOneWidget);

          await tester.scrollUntilVisible(
            find.text('Harry'),
            250,
            scrollable: dashboardScrollable,
          );
          expect(find.text('Harry'), findsOneWidget);

          // Scroll back up to tap Quick Action: Add Student
          await tester.scrollUntilVisible(
            find.byKey(const Key('btn_dashboard_add_student')),
            -300,
            scrollable: dashboardScrollable,
          );

          // 2. Navigate to AddStudentScreen and verify key form inputs
          await tester.tap(find.byKey(const Key('btn_dashboard_add_student')));
          await tester.pumpAndSettle();
          expect(find.byType(AddStudentScreen), findsOneWidget);
          expect(find.byKey(const Key('field_student_name')), findsOneWidget);
          expect(find.byKey(const Key('field_roll_number')), findsOneWidget);
          expect(
            find.byKey(const Key('field_registration_number')),
            findsOneWidget,
          );

          // Return to shell and switch to Sync Center tab
          await tester.pageBack();
          await tester.pumpAndSettle();

          await tester.tap(find.text('Sync Center').last);
          await tester.pumpAndSettle();
          expect(find.byType(SyncDashboardScreen), findsOneWidget);
          await tester.scrollUntilVisible(
            find.byKey(const Key('btn_manual_sync_now')),
            200,
            scrollable: find.descendant(
              of: find.byType(SyncDashboardScreen),
              matching: find.byType(Scrollable),
            ).first,
          );
          expect(find.byKey(const Key('btn_manual_sync_now')), findsOneWidget);
          expect(
            find.byKey(const Key('btn_retry_failed_sync')),
            findsOneWidget,
          );
        } finally {
          await tester.runAsync(() async {
            container.dispose();
            await connectivity.dispose();
            await db.close();
          });
        }
      },
    );
  });
}
