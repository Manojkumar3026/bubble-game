import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:expenset_racker/features/game/bubble_game.dart';
import 'package:expenset_racker/shared/models/level_config.dart';
import 'package:expenset_racker/features/game/components/bubble_component.dart';
import 'package:expenset_racker/shared/audio/audio_manager.dart';
import 'package:expenset_racker/shared/services/haptic_service.dart';

class ShooterComponent extends PositionComponent
    with HasGameReference<BubbleGame>, DragCallbacks {
  late BubbleComponent currentBubble;
  late BubbleComponent _nextBubble;
  @override
  double angle = -pi / 2; // Pointing up
  final double shootSpeed = 500;
  SpecialBubbleType? _nextSpecialBubble;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    _spawnNextBubble();
  }

  void setSpecialBubble(SpecialBubbleType type) {
    _nextSpecialBubble = type;
    _spawnNextBubble();
  }

  void swapBubbles() {
    // Guard against early access before initialization
    if (!isLoaded || currentBubble.isMoving) return;

    // Swap current and next colors/types
    final tempColor = currentBubble.color;
    final tempSpecial = currentBubble.specialType;

    // We recreate for simplicity or just swap properties
    currentBubble.removeFromParent();
    _nextBubble.removeFromParent();

    currentBubble = BubbleComponent(
      radius: game.gridManager.bubbleRadius,
      color: _nextBubble.color,
      specialType: _nextBubble.specialType,
    );
    currentBubble.position = Vector2.zero();
    add(currentBubble);

    _nextBubble = BubbleComponent(
      radius: game.gridManager.bubbleRadius,
      color: tempColor,
      specialType: tempSpecial,
    );
    // Position _nextBubble for preview (shifted slightly)
    _nextBubble.position = Vector2(40, 0);
    _nextBubble.scale = Vector2.all(0.6);
    add(_nextBubble);
  }

  void _spawnNextBubble() {
    // Clean up old ones if any
    children.whereType<BubbleComponent>().forEach((b) {
      if (!b.isMoving) b.removeFromParent();
    });

    final special = _nextSpecialBubble ?? SpecialBubbleType.none;
    Color color = (special == SpecialBubbleType.none)
        ? _getLuckyColor()
        : _getSpecialColor(special);

    currentBubble = BubbleComponent(
      radius: game.gridManager.bubbleRadius,
      color: color,
      specialType: special,
    );
    currentBubble.position = Vector2.zero();
    add(currentBubble);

    // Spawn _nextBubble preview
    _nextBubble = BubbleComponent(
      radius: game.gridManager.bubbleRadius,
      color: _getLuckyColor(),
      specialType: SpecialBubbleType.none,
    );
    _nextBubble.position = Vector2(40, 20);
    _nextBubble.scale = Vector2.all(0.6);
    add(_nextBubble);
  }

  Color _getSpecialColor(SpecialBubbleType type) {
    switch (type) {
      case SpecialBubbleType.bomb:
        return Colors.black;
      case SpecialBubbleType.rainbow:
        return Colors.white;
      default:
        return Colors.orange;
    }
  }

  Color _getLuckyColor() {
    // Basic Lucky Shot balancing:
    // 1. Get colors currently in the grid
    final gridColors = <Color>{};
    for (var row in game.gridManager.grid) {
      for (var cell in row) {
        if (cell != null && cell.specialType == SpecialBubbleType.none) {
          gridColors.add(cell.color);
        }
      }
    }

    if (gridColors.isEmpty) return _getRandomColor();

    // 2. Adjust based on performance (DDA)
    double adjustment = game.levelManager.getDifficultyAdjustment();
    if (adjustment < 1.0) {
      // Player is struggling, give color that exists in grid
      return gridColors.toList()[Random().nextInt(gridColors.length)];
    }

    // Otherwise, normal random from available colors
    final colors = game.levelManager.currentConfig.availableColors;
    return colors[Random().nextInt(colors.length)];
  }

  Color _getRandomColor() {
    final colors = game.levelManager.currentConfig.availableColors;
    if (colors.isEmpty) return Colors.red;
    return colors[Random().nextInt(colors.length)];
  }

  void _applyAimAssist() {
    // Subtle nudge logic:
    // Scan a small arc around the current angle.
    // If a neighbor cell has the same color as currentBubble, nudge towards it.
    // This is a simplified version.
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    final touchPos = event.localStartPosition;
    angle = atan2(touchPos.y, touchPos.x);
    angle = angle.clamp(-pi + 0.2, -0.2);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    _applyAimAssist();
    _fire();
  }

  void _fire() {
    if (currentBubble.isMoving) return;

    remove(currentBubble);

    final fireVelocity = Vector2(cos(angle), sin(angle)) * shootSpeed;

    currentBubble.position = game.shooter.position.clone();
    currentBubble.velocity = fireVelocity;
    currentBubble.isMoving = true;

    game.add(currentBubble);

    // Recoil effect
    add(
      MoveEffect.by(
        Vector2(-cos(angle), -sin(angle)) * 10,
        EffectController(duration: 0.1, reverseDuration: 0.1),
      ),
    );

    HapticService.instance.mediumImpact();
    AudioManager.instance.playSfx('fire.mp3');

    _nextSpecialBubble = null;
    _spawnNextBubble();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Draw a visual base for the shooter
    final basePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset.zero, 35, basePaint);

    // Draw an aiming line for visualization
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final lineLength = 150.0;
    canvas.drawLine(
      Offset.zero,
      Offset(cos(angle) * lineLength, sin(angle) * lineLength),
      linePaint,
    );
  }
}
