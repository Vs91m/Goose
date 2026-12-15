import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:goose/art/goose_sprites.dart';
import 'package:goose/art/pixel_palette.dart';
import 'package:goose/art/pixel_sprite_builder.dart';
import 'package:goose/game/components/feather_particle.dart';
import 'package:goose/game/components/goose_player.dart';
import 'package:goose/game/constants.dart';
import 'package:goose/game/goose_game.dart';

class CollectibleItem extends PositionComponent
    with HasGameReference<GooseGame>, CollisionCallbacks {
  final GooseSpriteSheet sprites;
  final double baseY;
  final bool isShield;
  final Random _rng = Random();
  double _bobTime = 0;
  bool _collected = false;

  CollectibleItem({
    required this.sprites,
    required Vector2 position,
    this.isShield = false,
  })  : baseY = position.y,
        super(
          position: position,
          size: Vector2(12, 12),
          anchor: Anchor.center,
          priority: 3,
        );

  @override
  Future<void> onLoad() async {
    add(
      SpriteComponent(
        sprite: isShield ? sprites.shieldOrb : sprites.goldenCorn,
        size: size,
        paint: PixelSpriteBuilder.pixelPaint(),
      ),
    );
    add(
      RectangleHitbox(
        size: Vector2(12, 12),
        collisionType: CollisionType.passive,
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.state != GameState.playing) return;

    x -= game.currentScrollSpeed * dt;
    _bobTime += dt * 5.0;
    y = baseY + sin(_bobTime) * 4.0;

    if (x + width < -16) {
      if (!isShield && !_collected) {
        game.resetCornStreak();
      }
      removeFromParent();
    }
  }

  void collect() {
    if (_collected) return;
    _collected = true;
    if (isShield) {
      game.activateShield(worldPos: position.clone());
    } else {
      game.collectCorn(worldPos: position.clone());
    }
    for (var i = 0; i < 6; i++) {
      final angle = (i / 6) * pi * 2;
      game.world.add(
        FeatherParticle(
          position: position.clone(),
          rng: _rng,
          color: i.isEven ? PixelPalette.goldLight : PixelPalette.white,
          customVelocity: Vector2(cos(angle) * 45, sin(angle) * 45),
          gravityY: 20,
          customLifetime: 0.35,
        ),
      );
    }
    removeFromParent();
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is GoosePlayer && game.state == GameState.playing) {
      collect();
    }
  }
}
