import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/student_record.dart';

class CloudSyncException implements Exception {
  const CloudSyncException(
    this.message, {
    this.code,
    this.isNetworkError = false,
  });

  final String message;
  final String? code;
  final bool isNetworkError;

  @override
  String toString() =>
      code != null ? 'CloudSyncException($code): $message' : message;
}

abstract class StudentCloudDataSource {
  bool get isConfigured;
  String get endpointLabel;

  Future<bool> checkHealth();
  Future<StudentRecord?> fetchById(String id);
  Future<List<StudentRecord>> fetchAll();
  Future<StudentRecord> upsertStudent(StudentRecord student);
  void dispose() {}
}

class UnconfiguredCloudDataSource implements StudentCloudDataSource {
  const UnconfiguredCloudDataSource();

  @override
  bool get isConfigured => false;

  @override
  String get endpointLabel => 'Not configured';

  @override
  Future<bool> checkHealth() async => false;

  @override
  Future<List<StudentRecord>> fetchAll() async {
    throw const CloudSyncException(
      'Supabase cloud endpoint is not configured.',
      code: 'unconfigured',
    );
  }

  @override
  Future<StudentRecord?> fetchById(String id) async {
    throw const CloudSyncException(
      'Supabase cloud endpoint is not configured.',
      code: 'unconfigured',
    );
  }

  @override
  Future<StudentRecord> upsertStudent(StudentRecord student) async {
    throw const CloudSyncException(
      'Supabase cloud endpoint is not configured.',
      code: 'unconfigured',
    );
  }

  @override
  void dispose() {}
}

/// Real Supabase PostgreSQL cloud data source targeting `public.students`.
/// Wraps every remote HTTP call with explicit timeouts and exception translation
/// so network drops, DNS failures, RLS denials, and constraint errors are always
/// captured cleanly without losing local SQLite records.
class SupabaseStudentRemoteDataSource implements StudentCloudDataSource {
  SupabaseStudentRemoteDataSource({
    required String url,
    required String anonKey,
    Duration requestTimeout = const Duration(seconds: 12),
  })  : _url = url.trim(),
        _timeout = requestTimeout,
        _client = SupabaseClient(url.trim(), anonKey.trim());

  static const String _tableName = 'students';

  final String _url;
  final Duration _timeout;
  final SupabaseClient _client;

  @override
  bool get isConfigured => _url.startsWith('http');

  @override
  String get endpointLabel {
    final uri = Uri.tryParse(_url);
    return uri?.host.isNotEmpty == true ? uri!.host : _url;
  }

  @override
  Future<bool> checkHealth() async {
    try {
      await _client
          .from(_tableName)
          .select('id')
          .limit(1)
          .timeout(_timeout);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<StudentRecord?> fetchById(String id) async {
    return _guard(() async {
      final response = await _client
          .from(_tableName)
          .select()
          .eq('id', id)
          .maybeSingle()
          .timeout(_timeout);
      if (response == null) return null;
      return StudentRecord.fromCloudMap(Map<String, dynamic>.from(response));
    });
  }

  @override
  Future<List<StudentRecord>> fetchAll() async {
    return _guard(() async {
      final response = await _client
          .from(_tableName)
          .select()
          .order('updated_at', ascending: false)
          .timeout(_timeout);
      final list = List<Map<String, dynamic>>.from(response as List<dynamic>);
      return list.map(StudentRecord.fromCloudMap).toList();
    });
  }

  @override
  Future<StudentRecord> upsertStudent(StudentRecord student) async {
    return _guard(() async {
      final response = await _client
          .from(_tableName)
          .upsert(student.toCloudMap(), onConflict: 'id')
          .select()
          .single()
          .timeout(_timeout);
      return StudentRecord.fromCloudMap(Map<String, dynamic>.from(response));
    });
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on CloudSyncException {
      rethrow;
    } on PostgrestException catch (e) {
      final code = e.code;
      if (code == '23505') {
        throw CloudSyncException(
          'Cloud duplicate constraint violation: ${e.message}',
          code: code,
        );
      }
      if (code == '42501') {
        throw CloudSyncException(
          'Supabase RLS policy denied access: ${e.message}',
          code: code,
        );
      }
      if (code == '42P01') {
        throw const CloudSyncException(
          'Table "public.students" not found in Supabase. Run supabase_students_schema.sql first.',
          code: '42P01',
        );
      }
      throw CloudSyncException(
        'Supabase database error (${code ?? 'unknown'}): ${e.message}',
        code: code,
      );
    } on TimeoutException {
      throw const CloudSyncException(
        'Cloud request timed out. Local record remains safely saved.',
        code: 'timeout',
        isNetworkError: true,
      );
    } catch (e) {
      final raw = e.toString().toLowerCase();
      final isNetErr = e.runtimeType.toString().contains('ClientException') ||
          e.runtimeType.toString().contains('SocketException') ||
          e.runtimeType.toString().contains('HttpException') ||
          e.runtimeType.toString().contains('HandshakeException') ||
          raw.contains('socketexception') ||
          raw.contains('failed host lookup') ||
          raw.contains('failed to fetch') ||
          raw.contains('xmlhttprequest');
      throw CloudSyncException(
        isNetErr
            ? 'Cloud unreachable (network/HTTP): $e'
            : 'Unexpected cloud sync error: $e',
        code: isNetErr ? 'http_client_error' : 'unexpected',
        isNetworkError: isNetErr,
      );
    }
  }

  @override
  void dispose() {
    unawaited(_client.dispose());
  }
}
