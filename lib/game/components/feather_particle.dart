import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:goose/art/pixel_palette.dart';
import 'package:goose/art/pixel_sprite_builder.dart';

class FeatherParticle extends PositionComponent {
  final Vector2 velocity;
  final double lifetime;
  final double pixelSize;
  final double gravityY;
  double _age = 0;
  late final Paint _paint;

  FeatherParticle({
    required Vector2 position,
    required Random rng,
    Color? color,
    Vector2? customVelocity,
    this.gravityY = 45.0,
    double? customLifetime,
  })  : velocity = customVelocity ??
            Vector2(
              -30 - rng.nextDouble() * 35,
              10 + rng.nextDouble() * 35,
            ),
        lifetime = customLifetime ?? (0.35 + rng.nextDouble() * 0.25),
        pixelSize = rng.nextBool() ? 2.0 : 3.0,
        super(position: position, priority: 4) {
    _paint = PixelSpriteBuilder.pixelPaint()
      ..color = color ?? (rng.nextBool() ? PixelPalette.white : PixelPalette.cream);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    if (_age >= lifetime) {
      removeFromParent();
      return;
    }
    position += velocity * dt;
    velocity.y += gravityY * dt;
  }

  @override
  void render(Canvas canvas) {
    final progress = (_age / lifetime).clamp(0.0, 1.0);
    final alpha = ((1.0 - progress) * 255).round().clamp(0, 255);
    _paint.color = _paint.color.withAlpha(alpha);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, pixelSize, pixelSize),
      _paint,
    );
  }
}
