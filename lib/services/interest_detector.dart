import 'database_service.dart';
import 'log_service.dart';

class InterestDetector {
  final DatabaseService _db = DatabaseService.instance;
  final LogService _log = LogService();

  static final Map<String, List<String>> _interestKeywords = {
    'technology': [
      'tech', 'technology', 'gadget', 'device', 'computer', 'laptop',
      'phone', 'smartphone', 'software', 'hardware', 'app',
    ],
    'AI': [
      'ai', 'artificial intelligence', 'machine learning', 'neural network',
      'deep learning', 'gpt', 'llm', 'chatgpt', 'gemini', 'claude',
      'model', 'training', 'dataset',
    ],
    'programming': [
      'code', 'coding', 'programming', 'developer', 'python', 'javascript',
      'flutter', 'dart', 'react', 'api', 'database', 'debug', 'bug',
      'function', 'algorithm', 'github', 'git',
    ],
    'memes': [
      'meme', 'memes', 'funny', 'lol', 'lmao', 'viral', 'trending',
    ],
    'social_media': [
      'instagram', 'twitter', 'tiktok', 'youtube', 'reddit', 'facebook',
      'post', 'followers', 'viral', 'content creator', 'influencer',
    ],
    'startups': [
      'startup', 'business', 'entrepreneur', 'founder', 'venture',
      'funding', 'idea', 'product', 'market', 'revenue', 'pitch',
    ],
    'gaming': [
      'game', 'gaming', 'play', 'console', 'pc gaming', 'mobile game',
      'esports', 'stream', 'gamer',
    ],
    'music': [
      'music', 'song', 'sing', 'album', 'artist', 'band', 'playlist',
      'concert', 'spotify', 'guitar', 'piano',
    ],
    'movies': [
      'movie', 'film', 'watch', 'netflix', 'series', 'show', 'anime',
      'director', 'actor', 'cinema',
    ],
    'science': [
      'science', 'research', 'experiment', 'physics', 'chemistry',
      'biology', 'space', 'quantum', 'nasa', 'discovery',
    ],
    'fitness': [
      'gym', 'workout', 'exercise', 'run', 'fitness', 'health',
      'diet', 'yoga', 'muscle', 'weight',
    ],
  };

  /// Detect interests from a message and update profile
  Future<List<String>> detectAndUpdate(String message) async {
    final lowerMsg = message.toLowerCase();
    final detectedInterests = <String>[];

    for (final entry in _interestKeywords.entries) {
      for (final keyword in entry.value) {
        if (lowerMsg.contains(keyword)) {
          detectedInterests.add(entry.key);
          break; // One detection per category
        }
      }
    }

    if (detectedInterests.isNotEmpty) {
      // Update user profile with new interests
      final profile = await _db.getUserProfile();
      final updatedInterests = {...profile.interests, ...detectedInterests}.toList();

      await _db.updateUserProfile(
        profile.copyWith(interests: updatedInterests),
      );

      await _log.info('InterestDetector',
          'Detected interests: ${detectedInterests.join(", ")}');
    }

    return detectedInterests;
  }
}
