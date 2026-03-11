import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:expenset_racker/shared/models/level_config.dart';
import 'package:expenset_racker/features/game/components/bubble_component.dart';
import 'package:expenset_racker/features/game/bubble_game.dart';

class GridManager extends Component with HasGameReference<BubbleGame> {
  final int rows;
  final int cols;
  final double bubbleRadius;

  // 2D Array to store bubbles: rows x cols
  late List<List<BubbleComponent?>> grid;

  GridManager({
    required this.rows,
    required this.cols,
    required this.bubbleRadius,
  }) {
    grid = List.generate(rows, (_) => List.filled(cols, null));
  }

  void loadLevel(LevelConfig config) {
    // Clear existing grid
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        grid[r][c]?.removeFromParent();
        grid[r][c] = null;
      }
    }

    // Populate from layout
    for (int r = 0; r < config.gridLayout.length; r++) {
      for (int c = 0; c < config.gridLayout[r].length; c++) {
        final cellValue = config.gridLayout[r][c];
        if (cellValue == 0) continue;

        SpecialBubbleType specialType = SpecialBubbleType.none;
        Color color = Colors.transparent;

        if (cellValue > 0) {
          color = config
              .availableColors[(cellValue - 1) % config.availableColors.length];
        } else {
          specialType = LevelDataHelper.getSpecialType(cellValue);
          color = _getSpecialColor(specialType);
        }

        final bubble = BubbleComponent(
          radius: bubbleRadius,
          color: color,
          specialType: specialType,
          gridRow: r,
          gridCol: c,
        );
        bubble.position = getPositionForGrid(r, c);
        add(bubble);
        grid[r][c] = bubble;
      }
    }
  }

  Color _getSpecialColor(SpecialBubbleType type) {
    switch (type) {
      case SpecialBubbleType.bomb:
        return Colors.black;
      case SpecialBubbleType.rainbow:
        return Colors.white; // Multi-color later
      case SpecialBubbleType.fire:
        return Colors.orange;
      case SpecialBubbleType.stone:
        return Colors.grey;
      case SpecialBubbleType.ice:
        return Colors.lightBlueAccent;
      default:
        return Colors.transparent;
    }
  }

  bool isGridEmpty() {
    for (var row in grid) {
      for (var cell in row) {
        if (cell != null) return false;
      }
    }
    return true;
  }

  Vector2 getPositionForGrid(int row, int col) {
    double x = col * (bubbleRadius * 2) + bubbleRadius;
    if (row % 2 == 1) {
      x += bubbleRadius; // Hexagonal offset
    }
    double y = row * (bubbleRadius * sqrt(3)) + bubbleRadius;
    return Vector2(x, y);
  }

  // Find nearest valid grid position for a point (x, y)
  Point<int> getNearestGridPosition(Vector2 pos) {
    int row = (pos.y / (bubbleRadius * sqrt(3))).round();
    double offsetX = (row % 2 == 1) ? bubbleRadius : 0;
    int col = ((pos.x - offsetX) / (bubbleRadius * 2)).round();

    // Clamp to bounds
    row = row.clamp(0, rows - 1);
    col = col.clamp(0, cols - 1);

    return Point(row, col);
  }

  bool isPositionOccupied(int row, int col) {
    if (row < 0 || row >= rows || col < 0 || col >= cols) return true;
    return grid[row][col] != null;
  }

  void attachBubble(int row, int col, BubbleComponent bubble) {
    grid[row][col] = bubble;
    bubble.gridRow = row;
    bubble.gridCol = col;
    bubble.position = getPositionForGrid(row, col);
    bubble.isMoving = false;
    bubble.velocity = Vector2.zero();

    // Notify LevelManager
    game.levelManager.onBubbleShot();
    game.shakeScreen(intensity: 3.0);

    // Check for special effects first
    if (bubble.specialType != SpecialBubbleType.none) {
      _triggerSpecial(row, col, bubble.specialType);
      return;
    }

    // Normal matching logic
    final matches = _findMatches(row, col);
    if (matches.length >= 3) {
      _removeBubbles(matches);
      _removeFloatingBubbles();
      game.levelManager.onMatch(matches.length);
    } else {
      game.levelManager.onMiss();
    }

    game.levelManager.checkWinCondition();
  }

  void _triggerSpecial(int row, int col, SpecialBubbleType type) {
    switch (type) {
      case SpecialBubbleType.bomb:
        _triggerBomb(row, col);
        break;
      case SpecialBubbleType.fire:
        _triggerFire(row);
        break;
      case SpecialBubbleType.rainbow:
        _triggerRainbow(row, col);
        break;
      case SpecialBubbleType.lightning:
        _triggerLightning(col);
        break;
      case SpecialBubbleType.gravity:
        _triggerGravity(row, col);
        break;
      default:
        break;
    }
    _removeFloatingBubbles();
    game.levelManager.checkWinCondition();
  }

  void _triggerBomb(int row, int col) {
    final victims = <BubbleComponent>[];
    final neighbors = _getNeighbors(row, col);

    // Self
    if (grid[row][col] != null) victims.add(grid[row][col]!);

    // Neighbors
    for (final pos in neighbors) {
      if (grid[pos.x][pos.y] != null) {
        victims.add(grid[pos.x][pos.y]!);
      }
    }

    _removeBubbles(victims);
    game.levelManager.addScore(victims.length * 20);
  }

  void _triggerFire(int row) {
    final victims = <BubbleComponent>[];
    for (int c = 0; c < cols; c++) {
      if (grid[row][c] != null) {
        victims.add(grid[row][c]!);
      }
    }
    _removeBubbles(victims);
    game.levelManager.addScore(victims.length * 15);
  }

  void _triggerRainbow(int row, int col) {
    // Rainbow matches ANY neighbor color it touches and spreads
    final neighbors = _getNeighbors(row, col);
    final colorToMatch = neighbors
        .map((p) => grid[p.x][p.y]?.color)
        .firstWhere(
          (c) => c != null && c != Colors.transparent,
          orElse: () => null,
        );

    if (colorToMatch != null) {
      // Temporarily change rainbow color to match neighbor for BFS
      grid[row][col]!.paint.color = colorToMatch;
      final matches = _findMatches(row, col);
      _removeBubbles(matches);
      game.levelManager.addScore(matches.length * 10);
    } else {
      // If no neighbors, just stays as a wildcard for later
    }
  }

  void _triggerLightning(int col) {
    final victims = <BubbleComponent>[];
    for (int r = 0; r < rows; r++) {
      if (grid[r][col] != null) {
        victims.add(grid[r][col]!);
      }
    }
    _removeBubbles(victims);
    game.levelManager.addScore(victims.length * 15);
  }

  void _triggerGravity(int row, int col) {
    // Gravity pulls all nearby bubbles towards this point
    final neighbors = _getNeighbors(row, col);
    for (final pos in neighbors) {
      final bubble = grid[pos.x][pos.y];
      if (bubble != null) {
        // Just for visual effect or maybe repositioning
        // In gameplay logic, we might just destroy them or pull them in
      }
    }
    // For now, behaves like a bomb with pull effect
    _triggerBomb(row, col);
  }

  List<BubbleComponent> _findMatches(int row, int col) {
    final startBubble = grid[row][col];
    if (startBubble == null) return [];

    final matches = <BubbleComponent>{startBubble};
    final queue = <Point<int>>[Point(row, col)];
    final visited = <Point<int>>{Point(row, col)};

    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      final neighbors = _getNeighbors(current.x, current.y);

      for (final neighbor in neighbors) {
        if (visited.contains(neighbor)) continue;
        visited.add(neighbor);

        final neighborBubble = grid[neighbor.x][neighbor.y];
        if (neighborBubble != null &&
            neighborBubble.color == startBubble.color) {
          matches.add(neighborBubble);
          queue.add(neighbor);
        }
      }
    }
    return matches.toList();
  }

  List<Point<int>> _getNeighbors(int row, int col) {
    final List<Point<int>> neighbors = [];
    final List<Point<int>> directions = (row % 2 == 0)
        ? [
            Point(-1, 0),
            Point(-1, -1),
            Point(0, -1),
            Point(0, 1),
            Point(1, 0),
            Point(1, -1),
          ]
        : [
            Point(-1, 0),
            Point(-1, 1),
            Point(0, -1),
            Point(0, 1),
            Point(1, 0),
            Point(1, 1),
          ];

    for (final dir in directions) {
      final r = row + dir.x;
      final c = col + dir.y;
      if (r >= 0 && r < rows && c >= 0 && c < cols) {
        neighbors.add(Point(r, c));
      }
    }
    return neighbors;
  }

  void _removeBubbles(List<BubbleComponent> bubbles) {
    final Set<Point<int>> neighborsOfVictims = {};

    for (final bubble in bubbles) {
      if (bubble.gridRow != null && bubble.gridCol != null) {
        final r = bubble.gridRow!;
        final c = bubble.gridCol!;

        // Check if it's a stone bubble with remaining health
        if (bubble.specialType == SpecialBubbleType.stone &&
            bubble.health > 1) {
          bubble.takeDamage(1);
          continue;
        }

        // Collect neighbors for Ice breakout
        neighborsOfVictims.addAll(_getNeighbors(r, c));

        grid[r][c] = null;
        bubble.pop();
      }
    }

    // Handle Ice/Stone neighbors breakout
    for (final pos in neighborsOfVictims) {
      final neighborBubble = grid[pos.x][pos.y];
      if (neighborBubble != null) {
        if (neighborBubble.isFrozen) {
          neighborBubble.takeDamage(1);
        } else if (neighborBubble.specialType == SpecialBubbleType.stone) {
          // Adjacent matches can also damage stone bubbles in some variants
          // neighborBubble.takeDamage(1);
        }
      }
    }
  }

  void _removeFloatingBubbles() {
    final connectedToTop = <Point<int>>{};
    final queue = <Point<int>>[];

    // Start with all bubbles in the top row
    for (int c = 0; c < cols; c++) {
      if (grid[0][c] != null) {
        final p = Point(0, c);
        connectedToTop.add(p);
        queue.add(p);
      }
    }

    // BFS to find all connected bubbles
    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      final neighbors = _getNeighbors(current.x, current.y);

      for (final neighbor in neighbors) {
        if (connectedToTop.contains(neighbor)) continue;
        if (grid[neighbor.x][neighbor.y] != null) {
          connectedToTop.add(neighbor);
          queue.add(neighbor);
        }
      }
    }

    // Remove bubbles not connected to top
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final bubble = grid[r][c];
        if (bubble != null && !connectedToTop.contains(Point(r, c))) {
          grid[r][c] = null;
          bubble.fall();
        }
      }
    }
  }

  void shiftGridDown() {
    // Check if bottom row is reaching the danger zone
    for (int c = 0; c < cols; c++) {
      if (grid[rows - 1][c] != null) {
        game.levelManager.onCeilingCrush();
        return;
      }
    }

    // Shift data in 2D array
    for (int r = rows - 1; r > 0; r--) {
      for (int c = 0; c < cols; c++) {
        grid[r][c] = grid[r - 1][c];
        if (grid[r][c] != null) {
          grid[r][c]!.gridRow = r;
          grid[r][c]!.position = getPositionForGrid(r, c);
        }
      }
    }

    // Clear top row and then populate it (optional, usually moving ceiling adds new row at top)
    for (int c = 0; c < cols; c++) {
      grid[0][c] = null;
    }
  }
}
