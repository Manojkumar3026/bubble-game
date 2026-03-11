import 'package:flutter/material.dart';
import 'package:expenset_racker/shared/models/level_config.dart';

class LevelRegistry {
  static final List<LevelConfig> levels = [
    LevelConfig(
      id: 1,
      rows: 10,
      cols: 8,
      shotsLimit: 20,
      targetScore: 1000,
      availableColors: [Colors.red, Colors.blue, Colors.green],
      gridLayout: [
        [1, 1, 2, 2, 1, 1, 2, 2],
        [2, 2, 1, 1, 2, 2, 1, 0], // Hex offset row
        [3, 3, 3, 3, 3, 3, 3, 3],
        [0, 0, 0, 0, 0, 0, 0, 0],
      ],
    ),
    LevelConfig(
      id: 2,
      rows: 12,
      cols: 10,
      shotsLimit: 15,
      targetScore: 2000,
      availableColors: [Colors.red, Colors.blue, Colors.green, Colors.yellow],
      gridLayout: [
        [1, -1, 1, 2, -1, 2, 1, 1, 2, 2], // Includes Bomb (-1)
        [2, 2, 3, 3, 2, 2, 3, 3, 2, 0],
        [4, 4, 4, -2, 4, 4, 4, -2, 4, 4], // Includes Rainbow (-2)
      ],
    ),
    LevelConfig(
      id: 3,
      rows: 15,
      cols: 10,
      shotsLimit: 25,
      targetScore: 5000,
      availableColors: [
        Colors.blue,
        Colors.green,
        Colors.purple,
        Colors.orange,
      ],
      objectives: [LevelObjective.clearAll],
      gridLayout: [
        [1, 1, -8, -8, 2, 2, -8, -8, 1, 1], // Steel blockers (-8)
        [2, -5, 2, -5, 3, 3, -5, 2, -5, 2], // Ice bubbles (-5)
        [-4, 3, -4, 3, -6, -6, 3, -4, 3, -4], // Stone (-4) and Lightning (-6)
        [4, 4, -7, 4, 4, 4, 4, -7, 4, 4], // Gravity (-7)
      ],
    ),
    LevelConfig(
      id: 4,
      rows: 15,
      cols: 10,
      shotsLimit: 30,
      targetScore: 10000,
      availableColors: [Colors.red, Colors.blue, Colors.green, Colors.yellow],
      objectives: [LevelObjective.defeatBoss],
      gridLayout: [
        [0, 0, 0, -9, -9, 0, 0, 0, 0, 0], // Boss in the middle
        [1, 2, 1, 2, 1, 2, 1, 2, 1, 0],
        [2, 1, 2, 1, 2, 1, 2, 1, 2, 1],
      ],
    ),
  ];
}
