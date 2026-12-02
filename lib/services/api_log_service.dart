import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum ApiLogStatus { running, success, error }

class ApiLogEntry {
  ApiLogEntry({
    required this.name,
    required this.startedAt,
    this.status = ApiLogStatus.running,
    this.error,
  });

  final String name;
  final DateTime startedAt;
  ApiLogStatus status;
  String? error;
  DateTime? finishedAt;
}

class ApiLogService extends ChangeNotifier {
  final List<ApiLogEntry> _entries = [];
  List<ApiLogEntry> get entries => List.unmodifiable(_entries);

  ApiLogEntry start(String name) {
    final entry = ApiLogEntry(name: name, startedAt: DateTime.now());
    _entries.insert(0, entry);
    if (_entries.length > 100) _entries.removeLast();
    debugPrint('[API] $name - started');
    notifyListeners();
    return entry;
  }

  void success(ApiLogEntry entry) {
    entry.status = ApiLogStatus.success;
    entry.finishedAt = DateTime.now();
    debugPrint('[API] ${entry.name} - success');
    notifyListeners();
  }

  void failure(ApiLogEntry entry, Object error) {
    entry.status = ApiLogStatus.error;
    entry.error = backendMessage(error);
    entry.finishedAt = DateTime.now();
    debugPrint('[API] ${entry.name} - ERROR: ${entry.error}');
    notifyListeners();
  }

  Future<T> run<T>(String name, Future<T> Function() call) async {
    final entry = start(name);
    try {
      final result = await call();
      success(entry);
      return result;
    } catch (error) {
      failure(entry, error);
      rethrow;
    }
  }

  void clear() {
    _entries.clear();
    notifyListeners();
  }
}

String backendMessage(Object error) {
  if (error is AuthException) return error.message;
  if (error is PostgrestException) return error.message;
  if (error is StorageException) return error.message;
  final text = error.toString();
  if (text.startsWith('PostgrestException(')) return text;
  if (text.startsWith('AuthException(')) return text;
  if (text.startsWith('StorageException(')) return text;
  return text;
}
