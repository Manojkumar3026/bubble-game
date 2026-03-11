import 'package:flame/components.dart';
import 'package:expenset_racker/features/game/components/bubble_component.dart';
import 'package:expenset_racker/features/game/managers/grid_manager.dart';

class CollisionManager {
  final GridManager gridManager;

  CollisionManager(this.gridManager);

  void update(
    double dt,
    List<BubbleComponent> movingBubbles,
    List<BubbleComponent> staticBubbles,
    Vector2 gameSize,
  ) {
    for (final moving in movingBubbles) {
      _handleWallCollision(moving, gameSize);
      _handleBubbleCollision(moving, staticBubbles);
      _handleTopCollision(moving);
    }
  }

  void _handleWallCollision(BubbleComponent bubble, Vector2 gameSize) {
    if (bubble.position.x <= 0) {
      bubble.position.x = 0;
      bubble.velocity.x *= -1;
    } else if (bubble.position.x + bubble.size.x >= gameSize.x) {
      bubble.position.x = gameSize.x - bubble.size.x;
      bubble.velocity.x *= -1;
    }
  }

  void _handleBubbleCollision(
    BubbleComponent moving,
    List<BubbleComponent> staticBubbles,
  ) {
    for (final staticBubble in staticBubbles) {
      if (moving.position.distanceTo(staticBubble.position) <
          (moving.radius + staticBubble.radius) * 0.9) {
        _stopAndAttach(moving);
        return;
      }
    }
  }

  void _handleTopCollision(BubbleComponent bubble) {
    if (bubble.position.y <= 0) {
      bubble.position.y = 0;
      _stopAndAttach(bubble);
    }
  }

  void _stopAndAttach(BubbleComponent bubble) {
    bubble.isMoving = false;
    bubble.velocity = Vector2.zero();

    final nearest = gridManager.getNearestGridPosition(bubble.position);
    gridManager.attachBubble(nearest.x, nearest.y, bubble);
  }
}
