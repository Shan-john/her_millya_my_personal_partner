import '../models/activity_log.dart';
import 'database_service.dart';
import 'log_service.dart';

class ActivityTracker {
  final DatabaseService _db = DatabaseService.instance;
  final LogService _log = LogService();

  DateTime? _sessionStart;

  Future<void> trackAppOpen() async {
    _sessionStart = DateTime.now();
    await _db.insertActivity(ActivityLog(
      activityType: 'app_open',
      description: 'App opened',
    ));
    await _log.info('ActivityTracker', 'App opened');
  }

  Future<void> trackAppClose() async {
    final duration = _sessionStart != null
        ? DateTime.now().difference(_sessionStart!).inSeconds
        : 0;
    await _db.insertActivity(ActivityLog(
      activityType: 'away',
      description: 'App closed',
      durationSeconds: duration,
    ));
    await _log.info('ActivityTracker', 'App closed (session: ${duration}s)');
  }

  Future<void> trackChatStart() async {
    _sessionStart = DateTime.now();
    await _db.insertActivity(ActivityLog(
      activityType: 'chat',
      description: 'Chat session started',
    ));
  }

  Future<void> trackChatEnd() async {
    final duration = _sessionStart != null
        ? DateTime.now().difference(_sessionStart!).inSeconds
        : 0;
    await _db.insertActivity(ActivityLog(
      activityType: 'chat',
      description: 'Chat session ended',
      durationSeconds: duration,
    ));
    await _log.info('ActivityTracker', 'Chat session ended (${duration}s)');
  }

  Future<void> trackVoiceInteraction(int durationSeconds) async {
    await _db.insertActivity(ActivityLog(
      activityType: 'voice',
      description: 'Voice interaction',
      durationSeconds: durationSeconds,
    ));
    await _log.info('ActivityTracker', 'Voice interaction (${durationSeconds}s)');
  }

  Future<void> trackIdle() async {
    await _db.insertActivity(ActivityLog(
      activityType: 'idle',
      description: 'User went idle',
    ));
  }

  Future<List<ActivityLog>> getRecentActivities({int limit = 50}) async {
    return await _db.getRecentActivities(limit: limit);
  }

  Future<DateTime?> getLastActivityTime() async {
    final activities = await _db.getRecentActivities(limit: 1);
    if (activities.isEmpty) return null;
    return activities.first.timestamp;
  }
}
