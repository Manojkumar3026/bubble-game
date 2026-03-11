import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../features/progression/models/leaderboard_entry.dart';

class PersistenceService {
  final SharedPreferences _prefs;

  PersistenceService(this._prefs);

  static const String _levelProgressKey = 'level_progress';
  static const String _highScorePrefix = 'high_score_';
  static const String _coinsKey = 'coins';
  static const String _boosterPrefix = 'booster_';
  static const String _lastClaimDateKey = 'last_claim_date';
  static const String _leaderboardKey = 'leaderboard';
  static const String _soundEnabledKey = 'sound_enabled';
  static const String _musicEnabledKey = 'music_enabled';
  static const String _hapticsEnabledKey = 'haptics_enabled';

  // Daily Rewards
  String? getLastClaimDate() {
    return _prefs.getString(_lastClaimDateKey);
  }

  Future<void> saveLastClaimDate(String date) async {
    await _prefs.setString(_lastClaimDateKey, date);
  }

  // Daily Challenges
  int getChallengeProgress(String id) => _prefs.getInt('challenge_$id') ?? 0;
  Future<void> saveChallengeProgress(String id, int value) async {
    await _prefs.setInt('challenge_$id', value);
  }

  bool isChallengeClaimed(String id) =>
      _prefs.getBool('challenge_claimed_$id') ?? false;
  Future<void> markChallengeClaimed(String id) async {
    await _prefs.setBool('challenge_claimed_$id', true);
  }

  // Economy management
  int getCoins() {
    return _prefs.getInt(_coinsKey) ?? 0;
  }

  Future<void> saveCoins(int amount) async {
    await _prefs.setInt(_coinsKey, amount);
  }

  int getBoosterCount(String boosterId) {
    return _prefs.getInt('$_boosterPrefix$boosterId') ?? 0;
  }

  Future<void> saveBoosterCount(String boosterId, int count) async {
    await _prefs.setInt('$_boosterPrefix$boosterId', count);
  }

  // Settings
  bool isSoundEnabled() => _prefs.getBool(_soundEnabledKey) ?? true;
  Future<void> setSoundEnabled(bool enabled) async =>
      await _prefs.setBool(_soundEnabledKey, enabled);

  bool isMusicEnabled() => _prefs.getBool(_musicEnabledKey) ?? true;
  Future<void> setMusicEnabled(bool enabled) async =>
      await _prefs.setBool(_musicEnabledKey, enabled);

  bool isHapticsEnabled() => _prefs.getBool(_hapticsEnabledKey) ?? true;
  Future<void> setHapticsEnabled(bool enabled) async =>
      await _prefs.setBool(_hapticsEnabledKey, enabled);

  // Leaderboard
  List<LeaderboardEntry> getLeaderboard() {
    final String? jsonStr = _prefs.getString(_leaderboardKey);
    if (jsonStr == null) return [];
    try {
      final List<dynamic> jsonList = json.decode(jsonStr);
      return jsonList.map((j) => LeaderboardEntry.fromJson(j)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveLeaderboard(List<LeaderboardEntry> entries) async {
    final String jsonStr = json.encode(entries.map((e) => e.toJson()).toList());
    await _prefs.setString(_leaderboardKey, jsonStr);
  }

  // Save level star rating (1-3)
  Future<void> saveLevelStars(int levelId, int stars) async {
    final Map<String, int> progress = _getLevelProgress();
    if ((progress[levelId.toString()] ?? 0) < stars) {
      progress[levelId.toString()] = stars;
      await _prefs.setString(_levelProgressKey, _encodeMap(progress));
    }
  }

  int getLevelStars(int levelId) {
    final progress = _getLevelProgress();
    return progress[levelId.toString()] ?? 0;
  }

  bool isLevelUnlocked(int levelId) {
    if (levelId == 1) return true;
    final progress = _getLevelProgress();
    return (progress[(levelId - 1).toString()] ?? 0) > 0;
  }

  Map<String, int> _getLevelProgress() {
    final data = _prefs.getString(_levelProgressKey);
    if (data == null) return {};
    return _decodeMap(data);
  }

  // High score management
  Future<void> saveHighScore(int levelId, int score) async {
    final currentHigh = getHighScore(levelId);
    if (score > currentHigh) {
      await _prefs.setInt('$_highScorePrefix$levelId', score);
    }
  }

  int getHighScore(int levelId) {
    return _prefs.getInt('$_highScorePrefix$levelId') ?? 0;
  }

  String _encodeMap(Map<String, int> map) {
    return map.entries.map((e) => '${e.key}:${e.value}').join(',');
  }

  Map<String, int> _decodeMap(String data) {
    if (data.isEmpty) return {};
    final map = <String, int>{};
    for (var entry in data.split(',')) {
      final parts = entry.split(':');
      if (parts.length == 2) {
        map[parts[0]] = int.parse(parts[1]);
      }
    }
    return map;
  }
}
