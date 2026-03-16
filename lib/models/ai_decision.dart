class AiDecision {
  final int? id;
  final String decisionType; // 'initiate_chat', 'recall_memory', 'play_game', 'tell_joke', 'sing'
  final String reasoning;
  final Map<String, dynamic>? context;
  final String? outcome;
  final DateTime timestamp;

  AiDecision({
    this.id,
    required this.decisionType,
    required this.reasoning,
    this.context,
    this.outcome,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'decision_type': decisionType,
        'reasoning': reasoning,
        'context': context?.entries.map((e) => '${e.key}=${e.value}').join('|'),
        'outcome': outcome,
        'timestamp': timestamp.toIso8601String(),
      };

  factory AiDecision.fromMap(Map<String, dynamic> map) => AiDecision(
        id: map['id'] as int?,
        decisionType: map['decision_type'] as String,
        reasoning: map['reasoning'] as String,
        context: _parseContext(map['context'] as String?),
        outcome: map['outcome'] as String?,
        timestamp: DateTime.parse(map['timestamp'] as String),
      );

  static Map<String, dynamic>? _parseContext(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final map = <String, dynamic>{};
    for (final entry in raw.split('|')) {
      final parts = entry.split('=');
      if (parts.length == 2) {
        map[parts[0]] = parts[1];
      }
    }
    return map;
  }

  String get typeEmoji {
    switch (decisionType) {
      case 'initiate_chat':
        return '💬';
      case 'recall_memory':
        return '🧠';
      case 'play_game':
        return '🎮';
      case 'tell_joke':
        return '😂';
      case 'sing':
        return '🎵';
      default:
        return '🤖';
    }
  }

  String get typeLabel {
    switch (decisionType) {
      case 'initiate_chat':
        return 'Initiated Chat';
      case 'recall_memory':
        return 'Recalled Memory';
      case 'play_game':
        return 'Suggested Game';
      case 'tell_joke':
        return 'Told Joke';
      case 'sing':
        return 'Song Time';
      default:
        return decisionType;
    }
  }
}
