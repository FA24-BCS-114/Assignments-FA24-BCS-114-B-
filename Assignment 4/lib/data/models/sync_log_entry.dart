enum SyncOperation {
  create('create', 'Create'),
  update('update', 'Update'),
  delete('delete', 'Soft Delete'),
  pull('pull', 'Cloud Pull'),
  conflict('conflict', 'Conflict Resolved');

  const SyncOperation(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static SyncOperation fromString(String? raw) {
    switch (raw?.toLowerCase().trim()) {
      case 'update':
        return SyncOperation.update;
      case 'delete':
        return SyncOperation.delete;
      case 'pull':
        return SyncOperation.pull;
      case 'conflict':
        return SyncOperation.conflict;
      case 'create':
      default:
        return SyncOperation.create;
    }
  }
}

enum SyncLogStatus {
  success('success', 'Success'),
  failed('failed', 'Failed'),
  info('info', 'Info');

  const SyncLogStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static SyncLogStatus fromString(String? raw) {
    switch (raw?.toLowerCase().trim()) {
      case 'success':
        return SyncLogStatus.success;
      case 'failed':
        return SyncLogStatus.failed;
      case 'info':
      default:
        return SyncLogStatus.info;
    }
  }
}

class SyncLogEntry {
  const SyncLogEntry({
    required this.id,
    this.studentId,
    this.studentName,
    required this.operation,
    required this.status,
    required this.message,
    required this.timestamp,
  });

  final String id;
  final String? studentId;
  final String? studentName;
  final SyncOperation operation;
  final SyncLogStatus status;
  final String message;
  final DateTime timestamp;

  Map<String, Object?> toSqliteMap() {
    return <String, Object?>{
      'id': id,
      'student_id': studentId,
      'student_name': studentName,
      'operation': operation.dbValue,
      'status': status.dbValue,
      'message': message,
      'timestamp': timestamp.toUtc().toIso8601String(),
    };
  }

  factory SyncLogEntry.fromSqliteMap(Map<String, Object?> map) {
    return SyncLogEntry(
      id: map['id']! as String,
      studentId: map['student_id'] as String?,
      studentName: map['student_name'] as String?,
      operation: SyncOperation.fromString(map['operation'] as String?),
      status: SyncLogStatus.fromString(map['status'] as String?),
      message: map['message'] as String? ?? '',
      timestamp: DateTime.parse(map['timestamp']! as String).toUtc(),
    );
  }
}
