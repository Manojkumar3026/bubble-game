import 'package:flutter/material.dart';

enum SpecialBubbleType {
  none,
  bomb,
  rainbow,
  fire,
  stone,
  ice,
  lightning,
  gravity,
  steel,
  boss,
}

enum LevelObjective {
  clearAll,
  dropTargets,
  destroyBlockers,
  scoreChallenge,
  defeatBoss,
}

enum LevelModifier { none, wind, gravity, fog }

class LevelConfig {
  final int id;
  final int rows;
  final int cols;
  final int shotsLimit;
  final List<List<int>> gridLayout; // 0: empty, 1-N: colors, -1 to -M: specials
  final List<Color> availableColors;
  final int targetScore;
  final List<LevelObjective> objectives;
  final double baseDifficulty; // 1.0 = normal
  final int difficultyRating; // 1-10
  final List<LevelModifier> modifiers;

  LevelConfig({
    required this.id,
    required this.rows,
    required this.cols,
    required this.shotsLimit,
    required this.gridLayout,
    required this.availableColors,
    required this.targetScore,
    this.objectives = const [LevelObjective.clearAll],
    this.baseDifficulty = 1.0,
    this.difficultyRating = 1,
    this.modifiers = const [],
  });
}

// Map int IDs in gridLayout to SpecialBubbleType or Color
class LevelDataHelper {
  static SpecialBubbleType getSpecialType(int id) {
    switch (id) {
      case -1:
        return SpecialBubbleType.bomb;
      case -2:
        return SpecialBubbleType.rainbow;
      case -3:
        return SpecialBubbleType.fire;
      case -4:
        return SpecialBubbleType.stone;
      case -5:
        return SpecialBubbleType.ice;
      case -6:
        return SpecialBubbleType.lightning;
      case -7:
        return SpecialBubbleType.gravity;
      case -8:
        return SpecialBubbleType.steel;
      case -9:
        return SpecialBubbleType.boss;
      default:
        return SpecialBubbleType.none;
    }
  }
}
