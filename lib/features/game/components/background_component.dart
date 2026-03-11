import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'dart:math';

class BackgroundComponent extends Component with HasGameReference {
  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, game.size.x, game.size.y);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF0F2027),
          const Color(0xFF203A43),
          const Color(0xFF2C5364),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  @override
  Future<void> onLoad() async {
    super.onLoad();
    // Add some slow moving background particles
    final random = Random();
    for (int i = 0; i < 20; i++) {
      add(
        _BackgroundParticle(
          position: Vector2(
            random.nextDouble() * 400, // Approximate width
            random.nextDouble() * 800, // Approximate height
          ),
          radius: random.nextDouble() * 5 + 2,
          speed: random.nextDouble() * 20 + 10,
        ),
      );
    }
  }
}

class _BackgroundParticle extends CircleComponent with HasGameReference {
  final double speed;
  _BackgroundParticle({
    required super.position,
    required super.radius,
    required this.speed,
  }) {
    paint = Paint()..color = Colors.white.withValues(alpha: 0.05);
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y -= speed * dt;
    if (position.y < -radius * 2) {
      position.y = game.size.y + radius * 2;
    }
  }
}
