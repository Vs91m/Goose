import 'package:flame/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:goose/art/pixel_palette.dart';
import 'package:goose/game/constants.dart';
import 'package:goose/game/goose_game.dart';

class PixelText extends StatelessWidget {
  final String text;
  final double size;
  final Color color;
  final Color shadowColor;
  final double shadowOffset;
  final TextAlign textAlign;

  const PixelText(
    this.text, {
    super.key,
    this.size = 16,
    this.color = PixelPalette.white,
    this.shadowColor = PixelPalette.outline,
    this.shadowOffset = 2,
    this.textAlign = TextAlign.center,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      style: TextStyle(
        fontFamily: 'monospace',
        fontSize: size,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.5,
        height: 1.1,
        color: color,
        decoration: TextDecoration.none,
        shadows: [
          Shadow(
            color: shadowColor,
            offset: Offset(shadowOffset, shadowOffset),
            blurRadius: 0,
          ),
        ],
      ),
    );
  }
}

class PixelPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color backgroundColor;

  const PixelPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor = PixelPalette.uiPanelBg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: PixelPalette.uiPanelBorder,
        boxShadow: const [
          BoxShadow(
            color: Color(0x88000000),
            offset: Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      padding: const EdgeInsets.all(3),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          border: const Border(
            top: BorderSide(color: PixelPalette.uiPanelHighlight, width: 3),
            left: BorderSide(color: PixelPalette.uiPanelHighlight, width: 3),
            right: BorderSide(color: PixelPalette.uiPanelShadow, width: 3),
            bottom: BorderSide(color: PixelPalette.uiPanelShadow, width: 3),
          ),
        ),
        padding: padding,
        child: child,
      ),
    );
  }
}

class PixelButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onPressed;
  final Color color;
  final EdgeInsets padding;

  const PixelButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.color = PixelPalette.uiAccentOrange,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
  });

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: Transform.translate(
        offset: Offset(0, _pressed ? 2 : 0),
        child: Container(
          decoration: BoxDecoration(
            color: PixelPalette.outline,
            boxShadow: _pressed
                ? null
                : const [
                    BoxShadow(
                      color: PixelPalette.outline,
                      offset: Offset(0, 3),
                      blurRadius: 0,
                    ),
                  ],
          ),
          padding: const EdgeInsets.all(3),
          child: Container(
            color: widget.color,
            padding: widget.padding,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class PixelMedalBadge extends StatelessWidget {
  final GooseGame game;
  final MedalTier tier;

  const PixelMedalBadge({
    super.key,
    required this.game,
    required this.tier,
  });

  @override
  Widget build(BuildContext context) {
    if (tier == MedalTier.none) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: PixelPalette.uiPanelShadow,
          border: Border.all(color: PixelPalette.uiPanelBorder, width: 2),
        ),
        alignment: Alignment.center,
        child: const PixelText(
          '--',
          size: 14,
          color: PixelPalette.uiPanelBorder,
          shadowOffset: 0,
        ),
      );
    }

    final sprite = game.sprites.medals[tier];
    if (sprite == null) {
      return const SizedBox(width: 48, height: 48);
    }

    return SizedBox(
      width: 48,
      height: 48,
      child: SpriteWidget(
        sprite: sprite,
        paint: Paint()
          ..filterQuality = FilterQuality.none
          ..isAntiAlias = false,
      ),
    );
  }
}
