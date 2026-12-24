import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../models/registrar_models.dart';
import '../models/student_record.dart';
import '../models/sync_log_entry.dart';
import 'sqlite_platform_stub.dart'
    if (dart.library.io) 'sqlite_platform_io.dart' as platform_sqlite;

/// Offline-first SQLite database with automatic sqflite_common_ffi support
/// on Windows/Linux/test environments, partial unique indexes on active
/// roll_number & registration_number, tombstone soft deletes, crash recovery,
/// and a persistent web-preview store when launched in Chrome (`kIsWeb`).
class LocalDatabase {
  LocalDatabase({
    this.customPath,
    this.useFfi = false,
  });

  static const String _defaultDbName = 'veritas_reg_114.db';
  static const int _schemaVersion = 1;
  static const String _webStudentsKey = 'veritas_114_web_students_v1';
  static const String _webLogsKey = 'veritas_114_web_logs_v1';

  final String? customPath;
  final bool useFfi;
  final Uuid _uuid = const Uuid();

  Database? _database;

  // Web-preview local store (only used when kIsWeb == true).
  bool _webLoaded = false;
  final Map<String, StudentRecord> _webStudents = <String, StudentRecord>{};
  final List<SyncLogEntry> _webLogs = <SyncLogEntry>[];

  bool get isOpen => kIsWeb ? _webLoaded : (_database != null && _database!.isOpen);

  static void ensureInitializedForPlatform({bool forceFfi = false}) {
    if (kIsWeb) return;
    platform_sqlite.initSqlitePlatform(forceFfi: forceFfi);
  }

  Future<void> _ensureWebLoaded() async {
    if (_webLoaded) return;
    final prefs = await SharedPreferences.getInstance();
    final studentsRaw = prefs.getString(_webStudentsKey);
    if (studentsRaw != null && studentsRaw.isNotEmpty) {
      final list = jsonDecode(studentsRaw) as List<dynamic>;
      for (final item in list) {
        final rec = StudentRecord.fromSqliteMap(
          Map<String, Object?>.from(item as Map),
        );
        _webStudents[rec.id] = rec;
      }
    }
    final logsRaw = prefs.getString(_webLogsKey);
    if (logsRaw != null && logsRaw.isNotEmpty) {
      final list = jsonDecode(logsRaw) as List<dynamic>;
      for (final item in list) {
        _webLogs.add(
          SyncLogEntry.fromSqliteMap(Map<String, Object?>.from(item as Map)),
        );
      }
    }
    _webLoaded = true;
  }

  Future<void> _persistWeb() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _webStudentsKey,
      jsonEncode(_webStudents.values.map((e) => e.toSqliteMap()).toList()),
    );
    await prefs.setString(
      _webLogsKey,
      jsonEncode(_webLogs.map((e) => e.toSqliteMap()).toList()),
    );
  }

  Future<Database> open() async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    ensureInitializedForPlatform(forceFfi: useFfi);

    final String dbPath;
    if (customPath != null) {
      dbPath = customPath!;
    } else {
      final dbDir = await getDatabasesPath();
      dbPath = p.join(dbDir, _defaultDbName);
    }

    _database = await openDatabase(
      dbPath,
      version: _schemaVersion,
      onCreate: _onCreate,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
    return _database!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE students (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        roll_number TEXT NOT NULL,
        registration_number TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        department TEXT NOT NULL,
        semester INTEGER NOT NULL,
        address TEXT,
        gender TEXT,
        notes TEXT,
        version INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status TEXT NOT NULL,
        last_error TEXT,
        deleted_at TEXT
      )
    ''');

    await db.execute('''
      CREATE UNIQUE INDEX idx_students_active_roll_unique
      ON students (LOWER(roll_number))
      WHERE deleted_at IS NULL
    ''');

    await db.execute('''
      CREATE UNIQUE INDEX idx_students_active_reg_unique
      ON students (LOWER(registration_number))
      WHERE deleted_at IS NULL
    ''');

    await db.execute('''
      CREATE INDEX idx_students_sync_status
      ON students (sync_status)
    ''');

    await db.execute('''
      CREATE INDEX idx_students_updated_at
      ON students (updated_at DESC)
    ''');

    await db.execute('''
      CREATE TABLE sync_logs (
        id TEXT PRIMARY KEY,
        student_id TEXT,
        student_name TEXT,
        operation TEXT NOT NULL,
        status TEXT NOT NULL,
        message TEXT NOT NULL,
        timestamp TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_sync_logs_timestamp
      ON sync_logs (timestamp DESC)
    ''');
  }

  /// Crash/restart recovery: resets any row left in `syncing` back to `pending`
  /// so interrupted uploads are safely retried on next sync cycle.
  Future<int> recoverInterruptedSyncs() async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      var recovered = 0;
      for (final id in _webStudents.keys.toList()) {
        final s = _webStudents[id]!;
        if (s.syncStatus == SyncStatus.syncing) {
          _webStudents[id] = s.copyWith(syncStatus: SyncStatus.pending);
          recovered++;
        }
      }
      if (recovered > 0) {
        await insertSyncLog(
          SyncLogEntry(
            id: _uuid.v4(),
            operation: SyncOperation.update,
            status: SyncLogStatus.info,
            message:
                'Recovered $recovered interrupted syncing record(s) back to pending after restart.',
            timestamp: DateTime.now().toUtc(),
          ),
        );
        await _persistWeb();
      }
      return recovered;
    }

    final db = await open();
    final recoveredCount = await db.update(
      'students',
      <String, Object?>{'sync_status': SyncStatus.pending.dbValue},
      where: 'sync_status = ?',
      whereArgs: <Object?>[SyncStatus.syncing.dbValue],
    );
    if (recoveredCount > 0) {
      await insertSyncLog(
        SyncLogEntry(
          id: _uuid.v4(),
          operation: SyncOperation.update,
          status: SyncLogStatus.info,
          message:
              'Recovered $recoveredCount interrupted syncing record(s) back to pending after restart.',
          timestamp: DateTime.now().toUtc(),
        ),
      );
    }
    return recoveredCount;
  }

  Future<StudentRecord?> getStudentById(String id) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      return _webStudents[id];
    }
    final db = await open();
    final rows = await db.query(
      'students',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return StudentRecord.fromSqliteMap(rows.first);
  }

  Future<StudentRecord?> findDuplicateRollNumber(
    String rollNumber, {
    String? excludeId,
  }) async {
    final normalized = rollNumber.trim().toLowerCase();
    if (kIsWeb) {
      await _ensureWebLoaded();
      for (final s in _webStudents.values) {
        if (!s.isDeleted &&
            s.rollNumber.trim().toLowerCase() == normalized &&
            s.id != excludeId) {
          return s;
        }
      }
      return null;
    }
    final db = await open();
    final whereBuffer = StringBuffer(
      'LOWER(roll_number) = ? AND deleted_at IS NULL',
    );
    final args = <Object?>[normalized];
    if (excludeId != null) {
      whereBuffer.write(' AND id != ?');
      args.add(excludeId);
    }
    final rows = await db.query(
      'students',
      where: whereBuffer.toString(),
      whereArgs: args,
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return StudentRecord.fromSqliteMap(rows.first);
  }

  Future<StudentRecord?> findDuplicateRegistrationNumber(
    String registrationNumber, {
    String? excludeId,
  }) async {
    final normalized = registrationNumber.trim().toLowerCase();
    if (kIsWeb) {
      await _ensureWebLoaded();
      for (final s in _webStudents.values) {
        if (!s.isDeleted &&
            s.registrationNumber.trim().toLowerCase() == normalized &&
            s.id != excludeId) {
          return s;
        }
      }
      return null;
    }
    final db = await open();
    final whereBuffer = StringBuffer(
      'LOWER(registration_number) = ? AND deleted_at IS NULL',
    );
    final args = <Object?>[normalized];
    if (excludeId != null) {
      whereBuffer.write(' AND id != ?');
      args.add(excludeId);
    }
    final rows = await db.query(
      'students',
      where: whereBuffer.toString(),
      whereArgs: args,
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return StudentRecord.fromSqliteMap(rows.first);
  }

  Future<void> insertStudent(StudentRecord student) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      _webStudents[student.id] = student;
      await _persistWeb();
      return;
    }
    final db = await open();
    await db.insert(
      'students',
      student.toSqliteMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<void> updateStudent(StudentRecord student) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      _webStudents[student.id] = student;
      await _persistWeb();
      return;
    }
    final db = await open();
    await db.update(
      'students',
      student.toSqliteMap(),
      where: 'id = ?',
      whereArgs: <Object?>[student.id],
    );
  }

  Future<void> upsertStudent(StudentRecord student) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      _webStudents[student.id] = student;
      await _persistWeb();
      return;
    }
    final db = await open();
    await db.insert(
      'students',
      student.toSqliteMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateSyncState(
    String id,
    SyncStatus status, {
    String? lastError,
    bool clearError = false,
  }) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      final existing = _webStudents[id];
      if (existing != null) {
        _webStudents[id] = existing.copyWith(
          syncStatus: status,
          lastError: clearError ? null : (lastError ?? existing.lastError),
          clearLastError: clearError,
        );
        await _persistWeb();
      }
      return;
    }
    final db = await open();
    final values = <String, Object?>{'sync_status': status.dbValue};
    if (clearError) {
      values['last_error'] = null;
    } else if (lastError != null) {
      values['last_error'] = lastError;
    }
    await db.update(
      'students',
      values,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<List<StudentRecord>> getActiveStudents({StudentFilter? filter}) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      Iterable<StudentRecord> list =
          _webStudents.values.where((s) => !s.isDeleted);
      if (filter != null) {
        final q = filter.query.trim().toLowerCase();
        if (q.isNotEmpty) {
          list = list.where(
            (s) =>
                s.name.toLowerCase().contains(q) ||
                s.rollNumber.toLowerCase().contains(q) ||
                s.registrationNumber.toLowerCase().contains(q) ||
                s.email.toLowerCase().contains(q) ||
                s.department.toLowerCase().contains(q),
          );
        }
        if (filter.department != null && filter.department!.isNotEmpty) {
          list = list.where((s) => s.department == filter.department);
        }
        if (filter.semester != null) {
          list = list.where((s) => s.semester == filter.semester);
        }
        if (filter.syncStatus != null) {
          list = list.where((s) => s.syncStatus == filter.syncStatus);
        }
      }
      final result = list.toList();
      switch (filter?.sortBy ?? StudentSortOption.recentlyUpdated) {
        case StudentSortOption.nameAsc:
          result.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );
        case StudentSortOption.recentlyUpdated:
          result.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        case StudentSortOption.rollNumberAsc:
          result.sort(
            (a, b) => a.rollNumber
                .toLowerCase()
                .compareTo(b.rollNumber.toLowerCase()),
          );
        case StudentSortOption.semesterAsc:
          result.sort((a, b) {
            final cmp = a.semester.compareTo(b.semester);
            return cmp != 0
                ? cmp
                : a.name.toLowerCase().compareTo(b.name.toLowerCase());
          });
      }
      return result;
    }

    final db = await open();
    final whereClauses = <String>['deleted_at IS NULL'];
    final args = <Object?>[];

    if (filter != null) {
      final q = filter.query.trim().toLowerCase();
      if (q.isNotEmpty) {
        final pattern = '%$q%';
        whereClauses.add(
          '(LOWER(name) LIKE ? OR LOWER(roll_number) LIKE ? OR LOWER(registration_number) LIKE ? OR LOWER(email) LIKE ? OR LOWER(department) LIKE ?)',
        );
        args.addAll(<Object?>[pattern, pattern, pattern, pattern, pattern]);
      }
      if (filter.department != null && filter.department!.isNotEmpty) {
        whereClauses.add('department = ?');
        args.add(filter.department);
      }
      if (filter.semester != null) {
        whereClauses.add('semester = ?');
        args.add(filter.semester);
      }
      if (filter.syncStatus != null) {
        whereClauses.add('sync_status = ?');
        args.add(filter.syncStatus!.dbValue);
      }
    }

    final orderBy = switch (filter?.sortBy ?? StudentSortOption.recentlyUpdated) {
      StudentSortOption.nameAsc => 'LOWER(name) ASC',
      StudentSortOption.recentlyUpdated => 'updated_at DESC',
      StudentSortOption.rollNumberAsc => 'LOWER(roll_number) ASC',
      StudentSortOption.semesterAsc => 'semester ASC, LOWER(name) ASC',
    };

    final rows = await db.query(
      'students',
      where: whereClauses.join(' AND '),
      whereArgs: args,
      orderBy: orderBy,
    );
    return rows.map(StudentRecord.fromSqliteMap).toList();
  }

  Future<List<StudentRecord>> getAllStudentsIncludingDeleted() async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      final list = _webStudents.values.toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return list;
    }
    final db = await open();
    final rows = await db.query('students', orderBy: 'updated_at DESC');
    return rows.map(StudentRecord.fromSqliteMap).toList();
  }

  Future<List<StudentRecord>> getStudentsNeedingSync({
    bool failedOnly = false,
  }) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      final list = _webStudents.values.where((s) {
        if (failedOnly) return s.syncStatus == SyncStatus.failed;
        return s.syncStatus == SyncStatus.pending ||
            s.syncStatus == SyncStatus.failed;
      }).toList()
        ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
      return list;
    }
    final db = await open();
    final where = failedOnly
        ? 'sync_status = ?'
        : 'sync_status IN (?, ?)';
    final args = failedOnly
        ? <Object?>[SyncStatus.failed.dbValue]
        : <Object?>[SyncStatus.pending.dbValue, SyncStatus.failed.dbValue];

    final rows = await db.query(
      'students',
      where: where,
      whereArgs: args,
      orderBy: 'updated_at ASC',
    );
    return rows.map(StudentRecord.fromSqliteMap).toList();
  }

  Future<DashboardStats> getDashboardStats() async {
    final List<StudentRecord> all;
    final int totalLogs;
    if (kIsWeb) {
      await _ensureWebLoaded();
      all = _webStudents.values.toList();
      totalLogs = _webLogs.length;
    } else {
      final db = await open();
      final allRows = await db.query('students');
      all = allRows.map(StudentRecord.fromSqliteMap).toList();
      final logCountResult = await db.rawQuery(
        'SELECT COUNT(*) AS cnt FROM sync_logs',
      );
      totalLogs = (logCountResult.first['cnt'] as num?)?.toInt() ?? 0;
    }

    final sevenDaysAgo = DateTime.now().toUtc().subtract(
          const Duration(days: 7),
        );

    var activeStudents = 0;
    var recentlyAdded7d = 0;
    var pendingSyncs = 0;
    var syncingCount = 0;
    var syncedRecords = 0;
    var failedSyncs = 0;
    var tombstoneCount = 0;

    final departments = <String, int>{};
    final semesters = <int, int>{for (var s = 1; s <= 8; s++) s: 0};

    for (final student in all) {
      switch (student.syncStatus) {
        case SyncStatus.pending:
          pendingSyncs++;
        case SyncStatus.syncing:
          syncingCount++;
        case SyncStatus.synced:
          syncedRecords++;
        case SyncStatus.failed:
          failedSyncs++;
      }

      if (student.isDeleted) {
        tombstoneCount++;
        continue;
      }

      activeStudents++;
      if (!student.createdAt.isBefore(sevenDaysAgo)) {
        recentlyAdded7d++;
      }
      departments[student.department] =
          (departments[student.department] ?? 0) + 1;
      semesters[student.semester] = (semesters[student.semester] ?? 0) + 1;
    }

    return DashboardStats(
      totalStudents: activeStudents,
      activeStudents: activeStudents,
      recentlyAdded7d: recentlyAdded7d,
      totalDepartments: departments.length,
      pendingSyncs: pendingSyncs,
      syncingCount: syncingCount,
      syncedRecords: syncedRecords,
      failedSyncs: failedSyncs,
      tombstoneCount: tombstoneCount,
      totalLogs: totalLogs,
      semesterDistribution: semesters,
      departmentDistribution: departments,
    );
  }

  Future<void> insertSyncLog(SyncLogEntry entry) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      _webLogs.removeWhere((e) => e.id == entry.id);
      _webLogs.insert(0, entry);
      await _persistWeb();
      return;
    }
    final db = await open();
    await db.insert(
      'sync_logs',
      entry.toSqliteMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<SyncLogEntry>> getSyncLogs({
    SyncLogStatus? statusFilter,
    int limit = 200,
  }) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      final filtered = statusFilter == null
          ? _webLogs
          : _webLogs.where((e) => e.status == statusFilter);
      final sorted = filtered.toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return sorted.take(limit).toList();
    }
    final db = await open();
    final rows = await db.query(
      'sync_logs',
      where: statusFilter != null ? 'status = ?' : null,
      whereArgs: statusFilter != null ? <Object?>[statusFilter.dbValue] : null,
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return rows.map(SyncLogEntry.fromSqliteMap).toList();
  }

  Future<void> clearSyncLogs() async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      _webLogs.clear();
      await _persistWeb();
      return;
    }
    final db = await open();
    await db.delete('sync_logs');
  }

  Future<void> close() async {
    if (kIsWeb) return;
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }
    _database = null;
  }
}
