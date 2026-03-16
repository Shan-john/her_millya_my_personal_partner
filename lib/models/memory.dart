class Memory {
  final int? id;
  final String category; // 'event', 'interest', 'emotion', 'activity', 'fact'
  final String content;
  final List<String> keywords;
  final double importance; // 0.0 – 1.0
  final int? sourceMessageId;
  final DateTime createdAt;
  final DateTime? lastRecalled;
  final int recallCount;

  Memory({
    this.id,
    required this.category,
    required this.content,
    required this.keywords,
    this.importance = 0.5,
    this.sourceMessageId,
    DateTime? createdAt,
    this.lastRecalled,
    this.recallCount = 0,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'category': category,
        'content': content,
        'keywords': keywords.join(','),
        'importance': importance,
        'source_message_id': sourceMessageId,
        'created_at': createdAt.toIso8601String(),
        'last_recalled': lastRecalled?.toIso8601String(),
        'recall_count': recallCount,
      };

  factory Memory.fromMap(Map<String, dynamic> map) => Memory(
        id: map['id'] as int?,
        category: map['category'] as String,
        content: map['content'] as String,
        keywords: (map['keywords'] as String).split(','),
        importance: (map['importance'] as num).toDouble(),
        sourceMessageId: map['source_message_id'] as int?,
        createdAt: DateTime.parse(map['created_at'] as String),
        lastRecalled: map['last_recalled'] != null
            ? DateTime.parse(map['last_recalled'] as String)
            : null,
        recallCount: map['recall_count'] as int? ?? 0,
      );

  Memory copyWithRecall() => Memory(
        id: id,
        category: category,
        content: content,
        keywords: keywords,
        importance: importance,
        sourceMessageId: sourceMessageId,
        createdAt: createdAt,
        lastRecalled: DateTime.now(),
        recallCount: recallCount + 1,
      );

  String get categoryEmoji {
    switch (category) {
      case 'event':
        return '📅';
      case 'interest':
        return '⭐';
      case 'emotion':
        return '💛';
      case 'activity':
        return '🏃';
      case 'fact':
        return '💡';
      default:
        return '🧠';
    }
  }
}
