import 'package:flutter/foundation.dart';

// In a real app, use package:shared_preferences
class PersistenceManager {
  static Future<void> saveHighScore(int levelId, int score) async {
    debugPrint("Saving score $score for level $levelId locally...");
  }

  static Future<int> getHighScore(int levelId) async {
    return 0; // Placeholder
  }

  static Future<void> unlockLevel(int levelId) async {
    debugPrint("Unlocking level $levelId");
  }
}
