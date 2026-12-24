enum SyncStatus {
  pending('pending', 'Pending'),
  syncing('syncing', 'Syncing'),
  synced('synced', 'Synced'),
  failed('failed', 'Failed');

  const SyncStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static SyncStatus fromString(String? raw) {
    switch (raw?.toLowerCase().trim()) {
      case 'synced':
        return SyncStatus.synced;
      case 'syncing':
        return SyncStatus.syncing;
      case 'failed':
        return SyncStatus.failed;
      case 'pending':
      default:
        return SyncStatus.pending;
    }
  }
}

class StudentRecord {
  const StudentRecord({
    required this.id,
    required this.name,
    required this.rollNumber,
    required this.registrationNumber,
    required this.email,
    required this.phone,
    required this.department,
    required this.semester,
    this.address,
    this.gender,
    this.notes,
    this.version = 1,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = SyncStatus.pending,
    this.lastError,
    this.deletedAt,
  });

  final String id;
  final String name;
  final String rollNumber;
  final String registrationNumber;
  final String email;
  final String phone;
  final String department;
  final int semester;
  final String? address;
  final String? gender;
  final String? notes;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SyncStatus syncStatus;
  final String? lastError;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((segment) => segment.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'VR';
    if (parts.length == 1) {
      final word = parts.first;
      return word.length >= 2
          ? word.substring(0, 2).toUpperCase()
          : word.toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  /// Checks whether academic/profile fields or tombstone state differ from another record.
  bool hasContentDifference(StudentRecord other) {
    return name != other.name ||
        rollNumber != other.rollNumber ||
        registrationNumber != other.registrationNumber ||
        email != other.email ||
        phone != other.phone ||
        department != other.department ||
        semester != other.semester ||
        (address ?? '') != (other.address ?? '') ||
        (gender ?? '') != (other.gender ?? '') ||
        (notes ?? '') != (other.notes ?? '') ||
        (deletedAt?.toUtc().toIso8601String() ?? '') !=
            (other.deletedAt?.toUtc().toIso8601String() ?? '');
  }

  StudentRecord copyWith({
    String? id,
    String? name,
    String? rollNumber,
    String? registrationNumber,
    String? email,
    String? phone,
    String? department,
    int? semester,
    String? address,
    bool clearAddress = false,
    String? gender,
    bool clearGender = false,
    String? notes,
    bool clearNotes = false,
    int? version,
    DateTime? createdAt,
    DateTime? updatedAt,
    SyncStatus? syncStatus,
    String? lastError,
    bool clearLastError = false,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return StudentRecord(
      id: id ?? this.id,
      name: name ?? this.name,
      rollNumber: rollNumber ?? this.rollNumber,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      semester: semester ?? this.semester,
      address: clearAddress ? null : (address ?? this.address),
      gender: clearGender ? null : (gender ?? this.gender),
      notes: clearNotes ? null : (notes ?? this.notes),
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      lastError: clearLastError ? null : (lastError ?? this.lastError),
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }

  Map<String, Object?> toSqliteMap() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'roll_number': rollNumber,
      'registration_number': registrationNumber,
      'email': email,
      'phone': phone,
      'department': department,
      'semester': semester,
      'address': address,
      'gender': gender,
      'notes': notes,
      'version': version,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      'sync_status': syncStatus.dbValue,
      'last_error': lastError,
      'deleted_at': deletedAt?.toUtc().toIso8601String(),
    };
  }

  factory StudentRecord.fromSqliteMap(Map<String, Object?> map) {
    return StudentRecord(
      id: map['id']! as String,
      name: map['name']! as String,
      rollNumber: map['roll_number']! as String,
      registrationNumber: map['registration_number']! as String,
      email: map['email']! as String,
      phone: map['phone']! as String,
      department: map['department']! as String,
      semester: (map['semester']! as num).toInt(),
      address: map['address'] as String?,
      gender: map['gender'] as String?,
      notes: map['notes'] as String?,
      version: (map['version'] as num?)?.toInt() ?? 1,
      createdAt: DateTime.parse(map['created_at']! as String).toUtc(),
      updatedAt: DateTime.parse(map['updated_at']! as String).toUtc(),
      syncStatus: SyncStatus.fromString(map['sync_status'] as String?),
      lastError: map['last_error'] as String?,
      deletedAt: map['deleted_at'] != null
          ? DateTime.parse(map['deleted_at']! as String).toUtc()
          : null,
    );
  }

  Map<String, dynamic> toCloudMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'roll_number': rollNumber,
      'registration_number': registrationNumber,
      'email': email,
      'phone': phone,
      'department': department,
      'semester': semester,
      'address': address,
      'gender': gender,
      'notes': notes,
      'version': version,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      'deleted_at': deletedAt?.toUtc().toIso8601String(),
    };
  }

  factory StudentRecord.fromCloudMap(Map<String, dynamic> map) {
    return StudentRecord(
      id: map['id'].toString(),
      name: map['name']?.toString() ?? '',
      rollNumber: map['roll_number']?.toString() ?? '',
      registrationNumber: map['registration_number']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      department: map['department']?.toString() ?? 'Computer Science',
      semester: (map['semester'] as num?)?.toInt() ?? 1,
      address: map['address'] as String?,
      gender: map['gender'] as String?,
      notes: map['notes'] as String?,
      version: (map['version'] as num?)?.toInt() ?? 1,
      createdAt: DateTime.parse(map['created_at'].toString()).toUtc(),
      updatedAt: DateTime.parse(map['updated_at'].toString()).toUtc(),
      syncStatus: SyncStatus.synced,
      lastError: null,
      deletedAt: map['deleted_at'] != null
          ? DateTime.parse(map['deleted_at'].toString()).toUtc()
          : null,
    );
  }
}
