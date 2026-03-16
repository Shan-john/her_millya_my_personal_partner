import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../config/constants.dart';
import '../models/message.dart';
import '../models/memory.dart';
import '../models/user_profile.dart';
import '../models/activity_log.dart';
import '../models/system_log.dart';
import '../models/ai_decision.dart';

class DatabaseService {
  static Database? _database;
  static final DatabaseService instance = DatabaseService._internal();

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);
    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        role TEXT NOT NULL,
        content TEXT NOT NULL,
        emotion TEXT,
        timestamp TEXT NOT NULL,
        session_id TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE memories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        content TEXT NOT NULL,
        keywords TEXT NOT NULL,
        importance REAL NOT NULL DEFAULT 0.5,
        source_message_id INTEGER,
        created_at TEXT NOT NULL,
        last_recalled TEXT,
        recall_count INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (source_message_id) REFERENCES messages(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY DEFAULT 1,
        name TEXT NOT NULL DEFAULT 'Friend',
        interests TEXT DEFAULT '',
        personality_notes TEXT DEFAULT '',
        preferred_topics TEXT DEFAULT '',
        emotional_baseline TEXT DEFAULT 'neutral',
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE activities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        activity_type TEXT NOT NULL,
        description TEXT NOT NULL,
        duration_seconds INTEGER DEFAULT 0,
        timestamp TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE system_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        level TEXT NOT NULL,
        module TEXT NOT NULL,
        message TEXT NOT NULL,
        data TEXT,
        timestamp TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ai_decisions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        decision_type TEXT NOT NULL,
        reasoning TEXT NOT NULL,
        context TEXT,
        outcome TEXT,
        timestamp TEXT NOT NULL
      )
    ''');

    // Insert default user profile
    await db.insert('user_profile', {
      'id': 1,
      'name': 'Friend',
      'interests': 'technology,AI,programming',
      'personality_notes': '',
      'preferred_topics': '',
      'emotional_baseline': 'neutral',
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  // ── Messages ──

  Future<int> insertMessage(Message message) async {
    final db = await database;
    return await db.insert('messages', message.toMap());
  }

  Future<List<Message>> getRecentMessages({int limit = 20}) async {
    final db = await database;
    final result = await db.query(
      'messages',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return result.map((m) => Message.fromMap(m)).toList().reversed.toList();
  }

  Future<List<Message>> getMessagesBySession(String sessionId) async {
    final db = await database;
    final result = await db.query(
      'messages',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'timestamp ASC',
    );
    return result.map((m) => Message.fromMap(m)).toList();
  }

  Future<int> getMessageCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM messages');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ── Memories ──

  Future<int> insertMemory(Memory memory) async {
    final db = await database;
    return await db.insert('memories', memory.toMap());
  }

  Future<List<Memory>> getAllMemories() async {
    final db = await database;
    final result = await db.query('memories', orderBy: 'created_at DESC');
    return result.map((m) => Memory.fromMap(m)).toList();
  }

  Future<List<Memory>> searchMemories(String query) async {
    final db = await database;
    final keywords = query.toLowerCase().split(' ');
    final conditions = keywords.map((_) => 'LOWER(keywords) LIKE ?').join(' OR ');
    final args = keywords.map((k) => '%$k%').toList();

    final result = await db.query(
      'memories',
      where: conditions,
      whereArgs: args,
      orderBy: 'importance DESC, created_at DESC',
      limit: AppConstants.maxMemoriesInContext,
    );
    return result.map((m) => Memory.fromMap(m)).toList();
  }

  Future<void> updateMemoryRecall(int memoryId) async {
    final db = await database;
    await db.rawUpdate('''
      UPDATE memories 
      SET last_recalled = ?, recall_count = recall_count + 1 
      WHERE id = ?
    ''', [DateTime.now().toIso8601String(), memoryId]);
  }

  Future<int> getMemoryCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM memories');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<Map<String, int>> getMemoryCountByCategory() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT category, COUNT(*) as count FROM memories GROUP BY category',
    );
    final map = <String, int>{};
    for (final row in result) {
      map[row['category'] as String] = row['count'] as int;
    }
    return map;
  }

  // ── User Profile ──

  Future<UserProfile> getUserProfile() async {
    final db = await database;
    final result = await db.query('user_profile', where: 'id = 1');
    if (result.isEmpty) {
      return UserProfile.defaultProfile();
    }
    return UserProfile.fromMap(result.first);
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    final db = await database;
    await db.update(
      'user_profile',
      profile.toMap(),
      where: 'id = 1',
    );
  }

  // ── Activities ──

  Future<int> insertActivity(ActivityLog activity) async {
    final db = await database;
    return await db.insert('activities', activity.toMap());
  }

  Future<List<ActivityLog>> getRecentActivities({int limit = 50}) async {
    final db = await database;
    final result = await db.query(
      'activities',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return result.map((a) => ActivityLog.fromMap(a)).toList();
  }

  // ── System Logs ──

  Future<int> insertLog(SystemLog log) async {
    final db = await database;
    // Auto-cleanup old logs
    await db.delete(
      'system_logs',
      where: 'timestamp < ?',
      whereArgs: [
        DateTime.now()
            .subtract(Duration(days: AppConstants.logRetentionDays))
            .toIso8601String(),
      ],
    );
    return await db.insert('system_logs', log.toMap());
  }

  Future<List<SystemLog>> getRecentLogs({int limit = 100}) async {
    final db = await database;
    final result = await db.query(
      'system_logs',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return result.map((l) => SystemLog.fromMap(l)).toList();
  }

  // ── AI Decisions ──

  Future<int> insertDecision(AiDecision decision) async {
    final db = await database;
    return await db.insert('ai_decisions', decision.toMap());
  }

  Future<List<AiDecision>> getRecentDecisions({int limit = 20}) async {
    final db = await database;
    final result = await db.query(
      'ai_decisions',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return result.map((d) => AiDecision.fromMap(d)).toList();
  }
}
