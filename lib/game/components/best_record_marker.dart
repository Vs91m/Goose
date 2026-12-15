import 'package:flame/components.dart';
import 'package:flutter/painting.dart';
import 'package:goose/art/pixel_palette.dart';
import 'package:goose/art/pixel_sprite_builder.dart';
import 'package:goose/game/constants.dart';
import 'package:goose/game/goose_game.dart';

class BestRecordMarker extends PositionComponent with HasGameReference<GooseGame> {
  late final Paint _paint;
  late final TextPainter _labelPainter;

  BestRecordMarker({required double startX})
      : super(
          position: Vector2(startX, 0),
          size: Vector2(24, GameConstants.playableHeight),
          priority: 1,
        );

  @override
  Future<void> onLoad() async {
    _paint = PixelSpriteBuilder.pixelPaint();
    _labelPainter = TextPainter(
      text: const TextSpan(
        text: 'BEST',
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 8,
          fontWeight: FontWeight.w900,
          color: PixelPalette.outline,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.state != GameState.playing) return;

    x -= game.currentScrollSpeed * dt;
    if (x < -32) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    _paint.color = PixelPalette.goldLight.withValues(alpha: 0.75);
    for (var y = 16.0; y < GameConstants.playableHeight; y += 8.0) {
      canvas.drawRect(Rect.fromLTWH(0, y, 2, 4), _paint);
    }

    _paint.color = PixelPalette.goldLight;
    canvas.drawRect(const Rect.fromLTWH(0, 4, 24, 11), _paint);
    _paint.color = PixelPalette.outline;
    canvas.drawRect(
      const Rect.fromLTWH(0, 4, 24, 11),
      _paint..style = PaintingStyle.stroke..strokeWidth = 1,
    );
    _paint.style = PaintingStyle.fill;
    _labelPainter.paint(canvas, const Offset(2, 5));
  }
}
