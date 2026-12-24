import 'student_record.dart';

enum StudentSortOption {
  nameAsc('Name (A–Z)'),
  recentlyUpdated('Recently Updated'),
  rollNumberAsc('Roll Number'),
  semesterAsc('Semester');

  const StudentSortOption(this.label);
  final String label;
}

class StudentFilter {
  const StudentFilter({
    this.query = '',
    this.department,
    this.semester,
    this.syncStatus,
    this.sortBy = StudentSortOption.recentlyUpdated,
  });

  final String query;
  final String? department;
  final int? semester;
  final SyncStatus? syncStatus;
  final StudentSortOption sortBy;

  bool get hasActiveFilters =>
      query.trim().isNotEmpty ||
      department != null ||
      semester != null ||
      syncStatus != null;

  StudentFilter copyWith({
    String? query,
    String? department,
    bool clearDepartment = false,
    int? semester,
    bool clearSemester = false,
    SyncStatus? syncStatus,
    bool clearSyncStatus = false,
    StudentSortOption? sortBy,
  }) {
    return StudentFilter(
      query: query ?? this.query,
      department: clearDepartment ? null : (department ?? this.department),
      semester: clearSemester ? null : (semester ?? this.semester),
      syncStatus: clearSyncStatus ? null : (syncStatus ?? this.syncStatus),
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

class DashboardStats {
  const DashboardStats({
    this.totalStudents = 0,
    this.activeStudents = 0,
    this.recentlyAdded7d = 0,
    this.totalDepartments = 0,
    this.pendingSyncs = 0,
    this.syncingCount = 0,
    this.syncedRecords = 0,
    this.failedSyncs = 0,
    this.tombstoneCount = 0,
    this.totalLogs = 0,
    this.semesterDistribution = const <int, int>{},
    this.departmentDistribution = const <String, int>{},
  });

  final int totalStudents;
  final int activeStudents;
  final int recentlyAdded7d;
  final int totalDepartments;
  final int pendingSyncs;
  final int syncingCount;
  final int syncedRecords;
  final int failedSyncs;
  final int tombstoneCount;
  final int totalLogs;
  final Map<int, int> semesterDistribution;
  final Map<String, int> departmentDistribution;

  int get unsyncedTotal => pendingSyncs + failedSyncs + syncingCount;
}

enum CloudConfigSource {
  dartDefine('Build Environment (--dart-define)'),
  preferences('Saved in Settings'),
  unconfigured('Local-Only Mode (Not Configured)');

  const CloudConfigSource(this.label);
  final String label;
}

class CloudConfig {
  const CloudConfig({
    this.url = '',
    this.anonKey = '',
    this.source = CloudConfigSource.unconfigured,
  });

  final String url;
  final String anonKey;
  final CloudConfigSource source;

  bool get isConfigured =>
      url.trim().startsWith('http') && anonKey.trim().isNotEmpty;

  String get maskedHost {
    if (!isConfigured) return 'No cloud endpoint configured';
    final uri = Uri.tryParse(url.trim());
    return uri?.host.isNotEmpty == true ? uri!.host : url.trim();
  }
}

class AppPreferences {
  const AppPreferences({
    this.onboardingCompleted = false,
    this.autoSyncEnabled = true,
    this.retryIntervalSeconds = 60,
    this.lastSyncAt,
  });

  final bool onboardingCompleted;
  final bool autoSyncEnabled;
  final int retryIntervalSeconds;
  final DateTime? lastSyncAt;

  AppPreferences copyWith({
    bool? onboardingCompleted,
    bool? autoSyncEnabled,
    int? retryIntervalSeconds,
    DateTime? lastSyncAt,
    bool clearLastSyncAt = false,
  }) {
    return AppPreferences(
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      autoSyncEnabled: autoSyncEnabled ?? this.autoSyncEnabled,
      retryIntervalSeconds: retryIntervalSeconds ?? this.retryIntervalSeconds,
      lastSyncAt: clearLastSyncAt ? null : (lastSyncAt ?? this.lastSyncAt),
    );
  }
}

class SyncCycleSummary {
  const SyncCycleSummary({
    this.uploaded = 0,
    this.pulled = 0,
    this.conflictsResolved = 0,
    this.failed = 0,
    this.skippedReason,
    required this.completedAt,
  });

  final int uploaded;
  final int pulled;
  final int conflictsResolved;
  final int failed;
  final String? skippedReason;
  final DateTime completedAt;

  bool get hadFailures => failed > 0;
  bool get wasSkipped => skippedReason != null;
}
