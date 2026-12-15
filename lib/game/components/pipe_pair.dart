import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:goose/art/goose_sprites.dart';
import 'package:goose/art/pixel_sprite_builder.dart';
import 'package:goose/game/constants.dart';
import 'package:goose/game/goose_game.dart';

class PipePair extends PositionComponent with HasGameReference<GooseGame> {
  final GooseSpriteSheet sprites;
  final double gapCenterY;
  final bool moving;
  final double phase;
  bool scored = false;
  double _elapsed = 0;

  PipePair({
    required this.sprites,
    required this.gapCenterY,
    required double startX,
    this.moving = false,
    this.phase = 0,
  })  : super(
          position: Vector2(startX, 0),
          size: Vector2(GameConstants.pipeCapWidth, GameConstants.playableHeight),
          priority: 2,
        );

  @override
  Future<void> onLoad() async {
    final halfGap = GameConstants.pipeGap / 2;
    final topBottomY = (gapCenterY - halfGap).roundToDouble();
    final bottomTopY = (gapCenterY + halfGap).roundToDouble();

    final bodyOffsetX = (GameConstants.pipeCapWidth - GameConstants.pipeWidth) / 2;
    final capH = GameConstants.pipeCapHeight;
    final winter = game.winterThemeNotifier.value;
    final bodySprite = winter ? sprites.winterPipeBody : sprites.pipeBody;
    final capSprite = winter ? sprites.winterPipeCap : sprites.pipeCap;

    if (topBottomY > 0) {
      final topBodyHeight = (topBottomY - capH + 24).clamp(0.0, GameConstants.playableHeight);
      if (topBodyHeight > 0) {
        add(
          SpriteComponent(
            sprite: bodySprite,
            position: Vector2(bodyOffsetX, -24),
            size: Vector2(GameConstants.pipeWidth, topBodyHeight),
            paint: PixelSpriteBuilder.pixelPaint(),
          ),
        );
      }
      add(
        SpriteComponent(
          sprite: capSprite,
          position: Vector2(0, topBottomY - capH),
          size: Vector2(GameConstants.pipeCapWidth, capH),
          paint: PixelSpriteBuilder.pixelPaint(),
        ),
      );
      add(
        RectangleHitbox(
          position: Vector2(bodyOffsetX + 1, -40),
          size: Vector2(GameConstants.pipeWidth - 2, topBottomY + 40),
          collisionType: CollisionType.passive,
        ),
      );
    }

    final bottomHeight = GameConstants.playableHeight - bottomTopY;
    if (bottomHeight > 0) {
      add(
        SpriteComponent(
          sprite: capSprite,
          position: Vector2(0, bottomTopY),
          size: Vector2(GameConstants.pipeCapWidth, capH),
          paint: PixelSpriteBuilder.pixelPaint(),
        ),
      );
      final bottomBodyHeight = (bottomHeight - capH + 24).clamp(0.0, GameConstants.playableHeight);
      if (bottomBodyHeight > 0) {
        add(
          SpriteComponent(
            sprite: bodySprite,
            position: Vector2(bodyOffsetX, bottomTopY + capH),
            size: Vector2(GameConstants.pipeWidth, bottomBodyHeight),
            paint: PixelSpriteBuilder.pixelPaint(),
          ),
        );
      }
      add(
        RectangleHitbox(
          position: Vector2(bodyOffsetX + 1, bottomTopY),
          size: Vector2(GameConstants.pipeWidth - 2, bottomHeight + 24),
          collisionType: CollisionType.passive,
        ),
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.state != GameState.playing) return;

    x -= game.currentScrollSpeed * dt;

    if (moving) {
      _elapsed += dt;
      y = sin(_elapsed * 2.2 + phase) * 16.0;
    }

    if (!scored && x + width / 2 < game.goose.x) {
      scored = true;
      game.incrementScore(
        worldPos: Vector2(game.goose.x, game.goose.y - 16),
      );
    }

    if (x + width < -16) {
      removeFromParent();
    }
  }
}
