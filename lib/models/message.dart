class Message {
  final int? id;
  final String role; // 'user' or 'assistant'
  final String content;
  final String? emotion;
  final DateTime timestamp;
  final String sessionId;

  Message({
    this.id,
    required this.role,
    required this.content,
    this.emotion,
    DateTime? timestamp,
    required this.sessionId,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'role': role,
        'content': content,
        'emotion': emotion,
        'timestamp': timestamp.toIso8601String(),
        'session_id': sessionId,
      };

  factory Message.fromMap(Map<String, dynamic> map) => Message(
        id: map['id'] as int?,
        role: map['role'] as String,
        content: map['content'] as String,
        emotion: map['emotion'] as String?,
        timestamp: DateTime.parse(map['timestamp'] as String),
        sessionId: map['session_id'] as String,
      );

  Message copyWith({
    int? id,
    String? role,
    String? content,
    String? emotion,
    DateTime? timestamp,
    String? sessionId,
  }) =>
      Message(
        id: id ?? this.id,
        role: role ?? this.role,
        content: content ?? this.content,
        emotion: emotion ?? this.emotion,
        timestamp: timestamp ?? this.timestamp,
        sessionId: sessionId ?? this.sessionId,
      );

  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';
}
