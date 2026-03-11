import 'package:flutter/material.dart';
import 'package:expenset_racker/features/game/bubble_game.dart';
import 'package:expenset_racker/shared/utils/share_utility.dart';

class GameMenuOverlay extends StatefulWidget {
  final BubbleGame game;
  final String title;
  final String message;
  final VoidCallback onAction;
  final String actionLabel;
  final bool isVictory;

  const GameMenuOverlay({
    super.key,
    required this.game,
    required this.title,
    required this.message,
    required this.onAction,
    required this.actionLabel,
    this.isVictory = false,
  });

  @override
  State<GameMenuOverlay> createState() => _GameMenuOverlayState();
}

class _GameMenuOverlayState extends State<GameMenuOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: 320,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: widget.isVictory ? Colors.amberAccent : Colors.redAccent,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: (widget.isVictory ? Colors.amber : Colors.red)
                    .withValues(alpha: 0.3),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.title,
                style: TextStyle(
                  color: widget.isVictory ? Colors.amberAccent : Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 10),
              if (widget.isVictory) _buildStarRating(),
              const SizedBox(height: 20),
              Text(
                widget.message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 18),
              ),
              const SizedBox(height: 32),
              _buildActionButton(),
              if (widget.isVictory) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    ShareUtility.shareScore(
                      context: context,
                      score: widget.game.levelManager.score,
                      level: widget.game.levelManager.currentConfig.id,
                      stars: widget.game.levelManager.calculateStars(),
                    );
                  },
                  icon: const Icon(Icons.share, color: Colors.white),
                  label: const Text(
                    "SHARE SCORE",
                    style: TextStyle(color: Colors.white),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white24),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 24,
                    ),
                  ),
                ),
              ],
              if (!widget.isVictory) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    widget.game.overlays.remove('GameOver');
                    widget.game.levelManager.loadLevel(
                      widget.game.levelManager.currentLevelIndex,
                    );
                  },
                  child: const Text(
                    "RETRY LEVEL",
                    style: TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStarRating() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 400 + (index * 200)),
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: Icon(
                Icons.star,
                color: value > 0.8 ? Colors.amber : Colors.white10,
                size: 48,
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildActionButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          _controller.reverse().then((_) => widget.onAction());
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: widget.isVictory ? Colors.amber : Colors.blueAccent,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 10,
        ),
        child: Text(
          widget.actionLabel,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }
}
