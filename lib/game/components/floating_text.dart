import 'package:flame/components.dart';
import 'package:goose/art/pixel_palette.dart';
import 'package:material_ui/material_ui.dart';

class FloatingTextComponent extends PositionComponent {
  final String text;
  final Color color;
  final double lifetime;
  double _age = 0;

  FloatingTextComponent({
    required this.text,
    required Vector2 position,
    this.color = PixelPalette.white,
    this.lifetime = 0.65,
  }) : super(position: position, priority: 15);

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    if (_age >= lifetime) {
      removeFromParent();
      return;
    }
    y -= 28 * dt;
  }

  @override
  void render(Canvas canvas) {
    final progress = (_age / lifetime).clamp(0.0, 1.0);
    final alpha = (1.0 - progress).clamp(0.0, 1.0);
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 9,
          fontWeight: FontWeight.w900,
          color: color.withValues(alpha: alpha),
          shadows: [
            Shadow(
              color: PixelPalette.outline.withValues(alpha: alpha),
              offset: const Offset(1, 1),
              blurRadius: 0,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
  }
}
