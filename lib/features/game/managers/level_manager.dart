import 'package:flame/components.dart';
import 'package:expenset_racker/shared/models/level_config.dart';
import 'package:expenset_racker/features/game/bubble_game.dart';
import 'package:expenset_racker/shared/audio/audio_manager.dart';
import 'package:expenset_racker/features/game/components/bubble_component.dart';
import 'package:expenset_racker/features/progression/bloc/challenge_bloc.dart';
import 'package:expenset_racker/features/progression/bloc/leaderboard_bloc.dart';
import 'package:expenset_racker/features/progression/models/challenge.dart'; // Added import for ChallengeType
import 'package:flutter_bloc/flutter_bloc.dart';

class LevelManager extends Component with HasGameReference<BubbleGame> {
  int currentLevelIndex = 0;
  late LevelConfig currentConfig;

  int score = 0;
  int shotsRemaining = 0;
  bool isGameOver = false;
  bool secondChanceUsed = false;

  // Player Retention Systems
  int comboCount = 0;
  double powerMeter = 0.0;
  int streakCount = 0;
  List<bool> winLossHistory = [];

  final List<LevelConfig> levels;

  LevelManager({required this.levels}) {
    currentConfig = levels[currentLevelIndex];
    shotsRemaining = currentConfig.shotsLimit;
  }

  void loadLevel(int index) {
    if (index >= levels.length) return;
    currentLevelIndex = index;
    currentConfig = levels[index];
    score = 0;

    // Apply DDA to shots
    double difficultyAdj = getDifficultyAdjustment();
    shotsRemaining = (currentConfig.shotsLimit / difficultyAdj).round();

    isGameOver = false;
    secondChanceUsed = false;
    comboCount = 0;
    powerMeter = 0.0;

    game.gridManager.loadLevel(currentConfig);
    game.overlays.add('LevelStart');
  }

  int shotsUntilCeilingMove = 5;

  void onBubbleShot() {
    shotsRemaining--;
    shotsUntilCeilingMove--;

    if (shotsUntilCeilingMove <= 0) {
      game.gridManager.shiftGridDown();
      shotsUntilCeilingMove = 5;
    }

    checkGameOver();
  }

  void onMatch(int matchCount) {
    comboCount++;
    double multiplier = 1.0 + (comboCount * 0.1);
    int points = (matchCount * 10 * multiplier).round();
    addScore(points);

    // Shake screen for big matches
    if (matchCount >= 5) {
      game.shakeScreen(intensity: matchCount * 1.5);
    }

    // Update challenges
    game.buildContext?.read<ChallengeBloc>().add(
      UpdateChallengeProgress(ChallengeType.popBubbles, matchCount),
    );

    powerMeter = (powerMeter + (matchCount * 0.05)).clamp(0.0, 1.0);
    if (powerMeter >= 1.0) {
      _triggerPowerUp();
    }
  }

  void onMiss() {
    comboCount = 0;
  }

  void _triggerPowerUp() {
    game.shooter.setSpecialBubble(SpecialBubbleType.bomb);
    powerMeter = 0.0;
  }

  void onCeilingCrush() {
    _triggerGameOver("Ceiling crushed you!");
  }

  void addScore(int points) {
    score += points;
  }

  bool isVictory() {
    final gridEmpty = game.gridManager.isGridEmpty();
    if (currentConfig.objectives.contains(LevelObjective.defeatBoss)) {
      final bossExists = game.children.whereType<BubbleComponent>().any(
        (b) => b.specialType == SpecialBubbleType.boss,
      );
      return !bossExists;
    }
    if (currentConfig.objectives.contains(LevelObjective.clearAll)) {
      return gridEmpty;
    }
    return gridEmpty;
  }

  void _triggerGameOver(String msg) {
    isGameOver = true;
    winLossHistory.add(false);
    streakCount = 0;
    AudioManager.instance.playSfx('lose.mp3');
    game.overlays.add('GameOver');
  }

  void checkGameOver() {
    if (shotsRemaining <= 0 && !isVictory()) {
      isGameOver = true;
      if (!secondChanceUsed) {
        game.overlays.add('SecondChance');
      } else {
        game.overlays.add('GameOver');
      }
    }
  }

  void grantSecondChance() {
    shotsRemaining += 5;
    isGameOver = false;
    secondChanceUsed = true;
    game.overlays.remove('SecondChance');
  }

  int calculateStars() {
    if (score >= currentConfig.targetScore) return 3;
    if (score >= currentConfig.targetScore * 0.7) return 2;
    if (score >= currentConfig.targetScore * 0.4) return 1;
    return 0;
  }

  void checkWinCondition() {
    if (isVictory()) {
      winLossHistory.add(true);
      streakCount++;
      _checkStreakRewards();
      AudioManager.instance.playSfx('win.mp3');

      // Update challenges
      game.buildContext?.read<ChallengeBloc>().add(
        UpdateChallengeProgress(ChallengeType.winLevels, 1),
      );

      // Record high score
      game.buildContext?.read<LeaderboardBloc>().add(
        AddScoreToLeaderboard(score: score, level: currentConfig.id),
      );

      game.overlays.add('Victory');
    }
  }

  void _checkStreakRewards() {
    if (streakCount >= 3) {
      powerMeter = 1.0;
    }
  }

  double getDifficultyAdjustment() {
    if (winLossHistory.length < 3) return 1.0;
    int recentWins = winLossHistory.reversed.take(3).where((w) => w).length;
    if (recentWins == 3) return 1.2;
    if (recentWins == 0) return 0.8;
    return 1.0;
  }
}
