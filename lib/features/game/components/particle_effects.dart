import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';

class BubblePopParticle extends Particle {
  final Vector2 position;
  final Color color;
  final double radius;

  BubblePopParticle({
    required this.position,
    required this.color,
    this.radius = 20.0,
  }) : super(lifespan: 0.5);

  static Component create({
    required Vector2 position,
    required Color color,
    int count = 8,
  }) {
    final random = Random();

    return ParticleSystemComponent(
      particle: Particle.generate(
        count: count,
        lifespan: 0.4,
        generator: (i) {
          return AcceleratedParticle(
            acceleration: Vector2(0, 100),
            speed: Vector2(
              (random.nextDouble() - 0.5) * 200,
              (random.nextDouble() - 0.5) * 200,
            ),
            position: position.clone(),
            child: CircleParticle(
              radius: 2.0 + random.nextDouble() * 3.0,
              paint: Paint()..color = color.withValues(alpha: 0.8),
            ),
          );
        },
      ),
    );
  }

  @override
  void render(Canvas canvas) {
    // Note: Render is handled by the child particles in the generate method
  }
}
