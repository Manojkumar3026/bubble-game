import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import 'package:expenset_racker/shared/models/level_config.dart';
import 'package:expenset_racker/features/game/components/particle_effects.dart';
import 'package:expenset_racker/shared/audio/audio_manager.dart';
import 'package:expenset_racker/shared/services/haptic_service.dart';
import 'package:expenset_racker/features/game/bubble_game.dart';
import 'dart:math';

class BubbleComponent extends CircleComponent
    with CollisionCallbacks, HasGameReference<BubbleGame> {
  final Color color;
  final SpecialBubbleType specialType;
  int? gridRow;
  int? gridCol;
  Vector2 velocity = Vector2.zero();
  bool isMoving = false;

  // New gameplay properties
  int health = 1;
  bool isFrozen = false;
  bool isIndestructible = false;

  BubbleComponent({
    required double radius,
    required this.color,
    this.specialType = SpecialBubbleType.none,
    this.gridRow,
    this.gridCol,
  }) : super(radius: radius, paint: Paint()..color = color) {
    _initializeTypeProperties();
  }

  void _initializeTypeProperties() {
    switch (specialType) {
      case SpecialBubbleType.stone:
        health = 3;
        break;
      case SpecialBubbleType.ice:
        isFrozen = true;
        break;
      case SpecialBubbleType.steel:
        isIndestructible = true;
        break;
      case SpecialBubbleType.boss:
        health = 5;
        scale = Vector2.all(1.5); // Bosses are BIG
        break;
      default:
        health = 1;
    }
    _updateAppearance();
  }

  void takeDamage(int amount) {
    if (isIndestructible) return;
    if (isFrozen) {
      isFrozen = false;
      _updateAppearance();
      return;
    }
    health -= amount;
    _updateAppearance();
    if (health <= 0) {
      // Logic handled by GridManager to remove
    }
  }

  void _updateAppearance() {
    if (isFrozen) {
      paint.color = color.withValues(alpha: 0.5);
      // Add ice overlay effect if possible, or just change color
    } else if (specialType == SpecialBubbleType.stone) {
      // Darken based on health
      paint.color = Colors.grey.withValues(alpha: 0.3 + (health * 0.2));
    } else if (specialType == SpecialBubbleType.boss) {
      // Pulsing or special color for boss
      paint.color = Colors.purpleAccent;
    } else {
      paint.color = color;
    }
  }

  void glow() {
    add(
      ColorEffect(
        Colors.white,
        EffectController(duration: 0.2, reverseDuration: 0.2, repeatCount: 2),
        opacityTo: 0.5,
        onComplete: () => stopGlow(),
      ),
    );
  }

  void stopGlow() {
    children.whereType<ColorEffect>().forEach((e) => e.removeFromParent());
  }

  void pop() {
    // Remove from collision detection early
    children.whereType<CircleHitbox>().forEach((h) => h.removeFromParent());

    // Trigger particle effect
    parent?.add(
      BubblePopParticle.create(
        position: position + Vector2.all(radius),
        color: color,
      ),
    );

    // Play sound
    AudioManager.instance.playSfx('pop.mp3');
    HapticService.instance.lightImpact();

    add(
      ColorEffect(
        Colors.white,
        EffectController(duration: 0.1),
        opacityTo: 0.8,
      ),
    );
    add(
      ScaleEffect.to(
        Vector2.all(1.5),
        EffectController(duration: 0.1, reverseDuration: 0.1),
      ),
    );
    add(
      OpacityEffect.fadeOut(
        EffectController(duration: 0.2),
        onComplete: () => removeFromParent(),
      ),
    );

    showScorePopup();
  }

  void fall() {
    // Remove from collision detection early
    children.whereType<CircleHitbox>().forEach((h) => h.removeFromParent());

    add(
      MoveEffect.by(
        Vector2(0, 500),
        EffectController(duration: 0.5, curve: Curves.easeInSine),
        onComplete: () => removeFromParent(),
      ),
    );
    add(OpacityEffect.fadeOut(EffectController(duration: 0.5)));
  }

  void showScorePopup() {
    // Simple text component for score - can be improved with a custom component
    final text = TextComponent(
      text: '10',
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      position: Vector2.zero(),
    );
    add(text);
    text.add(
      MoveEffect.by(
        Vector2(0, -30),
        EffectController(duration: 0.4, curve: Curves.easeOut),
      ),
    );
    text.add(
      OpacityEffect.fadeOut(
        EffectController(duration: 0.4),
        onComplete: () => text.removeFromParent(),
      ),
    );
  }

  @override
  Future<void> onLoad() async {
    super.onLoad();
    add(CircleHitbox());
  }

  double _trailTimer = 0;

  @override
  void update(double dt) {
    super.update(dt);
    if (!isMoving) return;

    // Apply Environmental Modifiers
    final modifiers = game.levelManager.currentConfig.modifiers;
    if (modifiers.contains(LevelModifier.wind)) {
      // Periodic wind gust
      final windForce = sin(game.elapsedTime * 2) * 200;
      velocity.x += windForce * dt;
    }
    if (modifiers.contains(LevelModifier.gravity)) {
      velocity.y += 500 * dt;
    }

    position += velocity * dt;

    // Spawn trail particles
    _trailTimer += dt;
    if (_trailTimer > 0.05) {
      _spawnTrailParticle();
      _trailTimer = 0;
    }

    // Boundary bounce
    if (position.x <= radius || position.x >= game.size.x - radius) {
      velocity.x *= -1;
      position.x = position.x.clamp(radius, game.size.x - radius);
    }

    // Top collision
    if (position.y <= radius) {
      final nearest = game.gridManager.getNearestGridPosition(position);
      game.gridManager.attachBubble(nearest.x, nearest.y, this);
    }
  }

  void _spawnTrailParticle() {
    final particle = CircleComponent(
      radius: radius * 0.5,
      position: position.clone(),
      paint: Paint()..color = color.withValues(alpha: 0.3),
    );
    parent?.add(particle);
    particle.add(
      OpacityEffect.fadeOut(
        EffectController(duration: 0.3),
        onComplete: () => particle.removeFromParent(),
      ),
    );
    particle.add(
      ScaleEffect.to(Vector2.all(0.1), EffectController(duration: 0.3)),
    );
  }
}
