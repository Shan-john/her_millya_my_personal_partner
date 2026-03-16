import '../models/system_log.dart';
import 'database_service.dart';

class LogService {
  final DatabaseService _db = DatabaseService.instance;

  Future<void> info(String module, String message, {String? data}) async {
    await _db.insertLog(SystemLog(
      level: 'info',
      module: module,
      message: message,
      data: data,
    ));
  }

  Future<void> warning(String module, String message, {String? data}) async {
    await _db.insertLog(SystemLog(
      level: 'warning',
      module: module,
      message: message,
      data: data,
    ));
  }

  Future<void> error(String module, String message, {String? data}) async {
    await _db.insertLog(SystemLog(
      level: 'error',
      module: module,
      message: message,
      data: data,
    ));
  }

  Future<void> debug(String module, String message, {String? data}) async {
    await _db.insertLog(SystemLog(
      level: 'debug',
      module: module,
      message: message,
      data: data,
    ));
  }

  Future<List<SystemLog>> getRecentLogs({int limit = 100}) async {
    return await _db.getRecentLogs(limit: limit);
  }
}
