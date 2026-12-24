import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../local/local_database.dart';
import '../models/registrar_models.dart';
import '../models/student_record.dart';
import '../models/sync_log_entry.dart';

enum DuplicateField { rollNumber, registrationNumber }

class DuplicateStudentException implements Exception {
  const DuplicateStudentException({
    required this.field,
    required this.message,
  });

  final DuplicateField field;
  final String message;

  @override
  String toString() => message;
}

class StudentValidationException implements Exception {
  const StudentValidationException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Offline-first student repository.
/// Every mutation persists immediately to local SQLite with sync_status = pending
/// and writes an audit entry to sync_logs before returning.
class StudentRepository {
  StudentRepository({
    required LocalDatabase localDatabase,
    Uuid? uuid,
  })  : _db = localDatabase,
        _uuid = uuid ?? const Uuid();

  final LocalDatabase _db;
  final Uuid _uuid;

  Future<List<StudentRecord>> listActiveStudents({StudentFilter? filter}) {
    return _db.getActiveStudents(filter: filter);
  }

  Future<StudentRecord?> getById(String id) {
    return _db.getStudentById(id);
  }

  Future<DashboardStats> getDashboardStats() {
    return _db.getDashboardStats();
  }

  Future<List<SyncLogEntry>> getSyncLogs({SyncLogStatus? statusFilter}) {
    return _db.getSyncLogs(statusFilter: statusFilter);
  }

  Future<void> clearSyncLogs() => _db.clearSyncLogs();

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
    final cleanName = name.trim();
    final cleanRoll = rollNumber.trim();
    final cleanReg = registrationNumber.trim();
    final cleanEmail = email.trim();
    final cleanPhone = phone.trim();
    final cleanDept = department.trim();

    _validateFields(
      name: cleanName,
      rollNumber: cleanRoll,
      registrationNumber: cleanReg,
      email: cleanEmail,
      phone: cleanPhone,
      department: cleanDept,
      semester: semester,
    );

    final dupRoll = await _db.findDuplicateRollNumber(cleanRoll);
    if (dupRoll != null) {
      throw DuplicateStudentException(
        field: DuplicateField.rollNumber,
        message:
            'Roll Number "$cleanRoll" is already assigned to ${dupRoll.name}.',
      );
    }

    final dupReg = await _db.findDuplicateRegistrationNumber(cleanReg);
    if (dupReg != null) {
      throw DuplicateStudentException(
        field: DuplicateField.registrationNumber,
        message:
            'Registration Number "$cleanReg" is already assigned to ${dupReg.name}.',
      );
    }

    final nowUtc = DateTime.now().toUtc();
    final record = StudentRecord(
      id: _uuid.v4(),
      name: cleanName,
      rollNumber: cleanRoll,
      registrationNumber: cleanReg,
      email: cleanEmail,
      phone: cleanPhone,
      department: cleanDept,
      semester: semester,
      address: _nullIfBlank(address),
      gender: _nullIfBlank(gender),
      notes: _nullIfBlank(notes),
      version: 1,
      createdAt: nowUtc,
      updatedAt: nowUtc,
      syncStatus: SyncStatus.pending,
      lastError: null,
      deletedAt: null,
    );

    try {
      await _db.insertStudent(record);
    } on DatabaseException catch (e) {
      _rethrowConstraintIfNeeded(e, cleanRoll, cleanReg);
    }

    await _db.insertSyncLog(
      SyncLogEntry(
        id: _uuid.v4(),
        studentId: record.id,
        studentName: record.name,
        operation: SyncOperation.create,
        status: SyncLogStatus.info,
        message:
            'Enrolled locally (${record.rollNumber}); queued as pending for cloud sync.',
        timestamp: nowUtc,
      ),
    );

    return record;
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
    final existing = await _db.getStudentById(id);
    if (existing == null || existing.isDeleted) {
      throw const StudentValidationException(
        'Student record not found or already deleted.',
      );
    }

    final cleanName = name.trim();
    final cleanRoll = rollNumber.trim();
    final cleanReg = registrationNumber.trim();
    final cleanEmail = email.trim();
    final cleanPhone = phone.trim();
    final cleanDept = department.trim();

    _validateFields(
      name: cleanName,
      rollNumber: cleanRoll,
      registrationNumber: cleanReg,
      email: cleanEmail,
      phone: cleanPhone,
      department: cleanDept,
      semester: semester,
    );

    final dupRoll = await _db.findDuplicateRollNumber(
      cleanRoll,
      excludeId: id,
    );
    if (dupRoll != null) {
      throw DuplicateStudentException(
        field: DuplicateField.rollNumber,
        message:
            'Roll Number "$cleanRoll" is already assigned to ${dupRoll.name}.',
      );
    }

    final dupReg = await _db.findDuplicateRegistrationNumber(
      cleanReg,
      excludeId: id,
    );
    if (dupReg != null) {
      throw DuplicateStudentException(
        field: DuplicateField.registrationNumber,
        message:
            'Registration Number "$cleanReg" is already assigned to ${dupReg.name}.',
      );
    }

    final nowUtc = _nextTimestampUtc(existing.updatedAt);
    final updated = existing.copyWith(
      name: cleanName,
      rollNumber: cleanRoll,
      registrationNumber: cleanReg,
      email: cleanEmail,
      phone: cleanPhone,
      department: cleanDept,
      semester: semester,
      address: _nullIfBlank(address),
      clearAddress: _nullIfBlank(address) == null,
      gender: _nullIfBlank(gender),
      clearGender: _nullIfBlank(gender) == null,
      notes: _nullIfBlank(notes),
      clearNotes: _nullIfBlank(notes) == null,
      version: existing.version + 1,
      updatedAt: nowUtc,
      syncStatus: SyncStatus.pending,
      clearLastError: true,
    );

    try {
      await _db.updateStudent(updated);
    } on DatabaseException catch (e) {
      _rethrowConstraintIfNeeded(e, cleanRoll, cleanReg);
    }

    await _db.insertSyncLog(
      SyncLogEntry(
        id: _uuid.v4(),
        studentId: updated.id,
        studentName: updated.name,
        operation: SyncOperation.update,
        status: SyncLogStatus.info,
        message:
            'Updated locally to v${updated.version}; queued as pending for cloud sync.',
        timestamp: nowUtc,
      ),
    );

    return updated;
  }

  Future<StudentRecord> softDeleteStudent(String id) async {
    final existing = await _db.getStudentById(id);
    if (existing == null) {
      throw const StudentValidationException('Student record not found.');
    }

    final nowUtc = _nextTimestampUtc(existing.updatedAt);
    final tombstoned = existing.copyWith(
      version: existing.version + 1,
      updatedAt: nowUtc,
      deletedAt: nowUtc,
      syncStatus: SyncStatus.pending,
      clearLastError: true,
    );

    await _db.updateStudent(tombstoned);

    await _db.insertSyncLog(
      SyncLogEntry(
        id: _uuid.v4(),
        studentId: tombstoned.id,
        studentName: tombstoned.name,
        operation: SyncOperation.delete,
        status: SyncLogStatus.info,
        message:
            'Soft-deleted locally (tombstone v${tombstoned.version}); queued for cloud sync.',
        timestamp: nowUtc,
      ),
    );

    return tombstoned;
  }

  DateTime _nextTimestampUtc(DateTime previous) {
    final now = DateTime.now().toUtc();
    if (!now.isAfter(previous)) {
      return previous.add(const Duration(milliseconds: 1));
    }
    return now;
  }

  String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  void _validateFields({
    required String name,
    required String rollNumber,
    required String registrationNumber,
    required String email,
    required String phone,
    required String department,
    required int semester,
  }) {
    if (name.length < 2) {
      throw const StudentValidationException(
        'Full name must be at least 2 characters.',
      );
    }
    if (rollNumber.isEmpty) {
      throw const StudentValidationException('Roll Number is required.');
    }
    if (registrationNumber.isEmpty) {
      throw const StudentValidationException(
        'Registration Number is required.',
      );
    }
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(email)) {
      throw const StudentValidationException('Enter a valid email address.');
    }
    if (phone.replaceAll(RegExp(r'[^0-9+]'), '').length < 7) {
      throw const StudentValidationException('Enter a valid phone number.');
    }
    if (department.isEmpty) {
      throw const StudentValidationException('Department is required.');
    }
    if (semester < 1 || semester > 8) {
      throw const StudentValidationException(
        'Semester must be between 1 and 8.',
      );
    }
  }

  Never _rethrowConstraintIfNeeded(
    DatabaseException error,
    String rollNumber,
    String registrationNumber,
  ) {
    final msg = error.toString().toLowerCase();
    if (msg.contains('roll_number')) {
      throw DuplicateStudentException(
        field: DuplicateField.rollNumber,
        message: 'Roll Number "$rollNumber" already exists in active records.',
      );
    }
    if (msg.contains('registration_number')) {
      throw DuplicateStudentException(
        field: DuplicateField.registrationNumber,
        message:
            'Registration Number "$registrationNumber" already exists in active records.',
      );
    }
    throw error;
  }
}
