import '../models/memory.dart';
import '../models/message.dart';
import 'database_service.dart';
import 'log_service.dart';

class MemoryManager {
  final DatabaseService _db = DatabaseService.instance;
  final LogService _log = LogService();

  // Keywords that indicate memorable content
  static final List<String> _eventIndicators = [
    'going to', 'went to', 'will', 'plan', 'tomorrow', 'today',
    'yesterday', 'next week', 'this weekend', 'meeting', 'interview',
    'exam', 'presentation', 'date', 'trip', 'moving', 'starting',
    'finishing', 'graduating', 'birthday', 'anniversary',
  ];

  static final List<String> _interestIndicators = [
    'love', 'like', 'enjoy', 'favorite', 'into', 'passionate',
    'interested in', 'hobby', 'fan of', 'obsessed with', 'always',
  ];

  static final List<String> _factIndicators = [
    'my name', 'i am', "i'm", 'i work', 'i live', 'i study',
    'my job', 'my school', 'my college', 'my age', 'years old',
    'my brother', 'my sister', 'my mom', 'my dad', 'my friend',
    'my pet', 'my dog', 'my cat',
  ];

  /// Extract and store memories from a user message
  Future<List<Memory>> extractAndStore(Message message) async {
    if (!message.isUser) return [];

    final text = message.content.toLowerCase();
    final memories = <Memory>[];

    // Check for events
    for (final indicator in _eventIndicators) {
      if (text.contains(indicator)) {
        final memory = Memory(
          category: 'event',
          content: message.content,
          keywords: _extractKeywords(message.content),
          importance: _calculateImportance(message.content, 'event'),
          sourceMessageId: message.id,
        );
        final id = await _db.insertMemory(memory);
        memories.add(memory);
        await _log.info('MemoryManager',
            'Stored event memory (id=$id): "${_truncate(message.content, 60)}"');
        break; // One memory per category per message
      }
    }

    // Check for interests
    for (final indicator in _interestIndicators) {
      if (text.contains(indicator)) {
        final memory = Memory(
          category: 'interest',
          content: message.content,
          keywords: _extractKeywords(message.content),
          importance: _calculateImportance(message.content, 'interest'),
          sourceMessageId: message.id,
        );
        final id = await _db.insertMemory(memory);
        memories.add(memory);
        await _log.info('MemoryManager',
            'Stored interest memory (id=$id): "${_truncate(message.content, 60)}"');
        break;
      }
    }

    // Check for personal facts
    for (final indicator in _factIndicators) {
      if (text.contains(indicator)) {
        final memory = Memory(
          category: 'fact',
          content: message.content,
          keywords: _extractKeywords(message.content),
          importance: _calculateImportance(message.content, 'fact'),
          sourceMessageId: message.id,
        );
        final id = await _db.insertMemory(memory);
        memories.add(memory);
        await _log.info('MemoryManager',
            'Stored fact memory (id=$id): "${_truncate(message.content, 60)}"');
        break;
      }
    }

    // Store emotional memories for strong emotions
    if (message.emotion != null && message.emotion != 'neutral') {
      final memory = Memory(
        category: 'emotion',
        content: '${message.emotion}: ${message.content}',
        keywords: [message.emotion!, ..._extractKeywords(message.content)],
        importance: 0.6,
        sourceMessageId: message.id,
      );
      await _db.insertMemory(memory);
      memories.add(memory);
    }

    return memories;
  }

  /// Recall relevant memories for a given query
  Future<List<Memory>> recall(String query) async {
    final memories = await _db.searchMemories(query);

    // Update recall tracking
    for (final memory in memories) {
      if (memory.id != null) {
        await _db.updateMemoryRecall(memory.id!);
        await _log.debug('MemoryManager',
            'Recalled memory (id=${memory.id}): "${_truncate(memory.content, 50)}"');
      }
    }

    return memories;
  }

  /// Get all memories for display
  Future<List<Memory>> getAllMemories() async {
    return await _db.getAllMemories();
  }

  /// Get memory statistics
  Future<Map<String, int>> getStats() async {
    return await _db.getMemoryCountByCategory();
  }

  // ── Private Helpers ──

  List<String> _extractKeywords(String text) {
    final stopWords = {
      'i', 'me', 'my', 'the', 'a', 'an', 'is', 'am', 'are',
      'was', 'were', 'be', 'been', 'being', 'have', 'has', 'had',
      'do', 'does', 'did', 'will', 'would', 'shall', 'should',
      'may', 'might', 'must', 'can', 'could', 'to', 'of', 'in',
      'for', 'on', 'with', 'at', 'by', 'from', 'it', 'this', 'that',
      'and', 'or', 'but', 'not', 'so', 'if', 'then', 'than',
    };

    final words = text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 2 && !stopWords.contains(w))
        .toSet()
        .toList();

    return words.take(10).toList();
  }

  double _calculateImportance(String text, String category) {
    double base = 0.5;

    // Category bonuses
    switch (category) {
      case 'fact':
        base += 0.2; // Personal facts are very important
        break;
      case 'event':
        base += 0.15;
        break;
      case 'interest':
        base += 0.1;
        break;
    }

    // Length bonus (more detail = more important)
    if (text.length > 100) base += 0.1;
    if (text.length > 200) base += 0.05;

    // Emotion bonus
    if (text.contains('!')) base += 0.05;

    return base.clamp(0.0, 1.0);
  }

  String _truncate(String text, int maxLen) {
    if (text.length <= maxLen) return text;
    return '${text.substring(0, maxLen)}...';
  }
}
