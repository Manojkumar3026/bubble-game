import 'dart:ui';
import 'package:flame/game.dart';
import 'package:flame/effects.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart' hide Gradient;
import 'package:expenset_racker/shared/models/level_config.dart';
import 'package:expenset_racker/features/game/components/shooter_component.dart';
import 'package:expenset_racker/features/game/components/bubble_component.dart';
import 'package:expenset_racker/features/game/managers/grid_manager.dart';
import 'package:expenset_racker/features/game/managers/collision_manager.dart';
import 'package:expenset_racker/features/game/managers/level_manager.dart';
import 'package:expenset_racker/features/game/data/level_registry.dart';
import 'package:expenset_racker/features/game/components/background_component.dart';

class BubbleGame extends FlameGame with HasCollisionDetection {
  final int initialLevelId;
  late final GridManager gridManager;
  late final ShooterComponent shooter;
  late final CollisionManager collisionManager;
  late final LevelManager levelManager;
  double elapsedTime = 0;

  BubbleGame({this.initialLevelId = 1});

  @override
  Future<void> onLoad() async {
    super.onLoad();

    add(BackgroundComponent());

    gridManager = GridManager(rows: 15, cols: 10, bubbleRadius: 20);
    add(gridManager);

    shooter = ShooterComponent();
    shooter.position = Vector2(size.x / 2, size.y - 70);
    add(shooter);

    collisionManager = CollisionManager(gridManager);

    levelManager = LevelManager(levels: LevelRegistry.levels);
    add(levelManager);

    // Load initial level based on initialLevelId
    levelManager.loadLevel(initialLevelId - 1);

    _applyEnvironmentalEffects();
  }

  void _applyEnvironmentalEffects() {
    final modifiers = levelManager.currentConfig.modifiers;
    if (modifiers.contains(LevelModifier.fog)) {
      add(
        RectangleComponent(
          size: Vector2(size.x, size.y * 0.4),
          paint: Paint()
            ..shader = Gradient.linear(
              Offset(0, 0),
              Offset(0, size.y * 0.4),
              [
                Colors.white.withAlpha(200),
                Colors.transparent,
              ], // Changed to withAlpha for clarity
            ),
        ),
      );
    }
  }

  @override
  void update(double dt) {
    if (!isLoaded) return;
    super.update(dt);
    elapsedTime += dt;

    if (levelManager.isGameOver) return;

    // Find all moving bubbles
    final movingBubbles = children
        .whereType<BubbleComponent>()
        .where((b) => b.isMoving)
        .toList();
    // Find static bubbles (attached to grid)
    final staticBubbles = children
        .whereType<BubbleComponent>()
        .where((b) => !b.isMoving && b.parent != shooter)
        .toList();

    collisionManager.update(dt, movingBubbles, staticBubbles, size);
  }

  void shakeScreen({double intensity = 5.0}) {
    camera.viewfinder.add(
      MoveEffect.by(
        Vector2(intensity, intensity),
        EffectController(duration: 0.05, reverseDuration: 0.05, repeatCount: 2),
      ),
    );
  }

  void createExplosion(Vector2 position, Color color) {
    // Add a simple particle explosion
    // In a production app, you might use a more complex particle system
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    // Guard against accessing shooter before it's initialized in onLoad
    if (isLoaded) {
      // Position the shooter slightly higher to avoid being obscured by system bars or HUD
      shooter.position = Vector2(size.x / 2, size.y - 100);
      // Ensure shooter is on top of the background and grid
      shooter.priority = 10;
    }
  }
}
