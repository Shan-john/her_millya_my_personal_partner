class UserProfile {
  final int id;
  final String name;
  final List<String> interests;
  final Map<String, dynamic> personalityNotes;
  final List<String> preferredTopics;
  final String emotionalBaseline;
  final DateTime updatedAt;

  UserProfile({
    this.id = 1,
    required this.name,
    this.interests = const [],
    this.personalityNotes = const {},
    this.preferredTopics = const [],
    this.emotionalBaseline = 'neutral',
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'interests': interests.join(','),
        'personality_notes':
            personalityNotes.entries.map((e) => '${e.key}:${e.value}').join(';'),
        'preferred_topics': preferredTopics.join(','),
        'emotional_baseline': emotionalBaseline,
        'updated_at': updatedAt.toIso8601String(),
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
        id: map['id'] as int? ?? 1,
        name: map['name'] as String? ?? 'Friend',
        interests: (map['interests'] as String?)?.split(',').where((s) => s.isNotEmpty).toList() ?? [],
        personalityNotes: _parseNotes(map['personality_notes'] as String?),
        preferredTopics: (map['preferred_topics'] as String?)?.split(',').where((s) => s.isNotEmpty).toList() ?? [],
        emotionalBaseline: map['emotional_baseline'] as String? ?? 'neutral',
        updatedAt: map['updated_at'] != null
            ? DateTime.parse(map['updated_at'] as String)
            : DateTime.now(),
      );

  static Map<String, dynamic> _parseNotes(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    final map = <String, dynamic>{};
    for (final entry in raw.split(';')) {
      final parts = entry.split(':');
      if (parts.length == 2) {
        map[parts[0]] = parts[1];
      }
    }
    return map;
  }

  UserProfile copyWith({
    String? name,
    List<String>? interests,
    Map<String, dynamic>? personalityNotes,
    List<String>? preferredTopics,
    String? emotionalBaseline,
  }) =>
      UserProfile(
        id: id,
        name: name ?? this.name,
        interests: interests ?? this.interests,
        personalityNotes: personalityNotes ?? this.personalityNotes,
        preferredTopics: preferredTopics ?? this.preferredTopics,
        emotionalBaseline: emotionalBaseline ?? this.emotionalBaseline,
      );

  factory UserProfile.defaultProfile() => UserProfile(
        name: 'Friend',
        interests: ['technology', 'AI', 'programming'],
        emotionalBaseline: 'neutral',
      );

  String get interestsSummary =>
      interests.isEmpty ? 'Not yet discovered' : interests.join(', ');
}
