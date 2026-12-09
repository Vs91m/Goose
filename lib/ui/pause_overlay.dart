import 'package:material_ui/material_ui.dart';
import 'package:goose/art/pixel_palette.dart';
import 'package:goose/game/goose_game.dart';
import 'package:goose/ui/pixel_widgets.dart';

class PauseOverlay extends StatelessWidget {
  final GooseGame game;

  const PauseOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0x88141020),
      alignment: Alignment.center,
      child: PixelPanel(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PixelText(
              'PAUSED',
              size: 24,
              color: PixelPalette.uiPanelBorder,
              shadowOffset: 0,
            ),
            const SizedBox(height: 18),
            PixelButton(
              color: PixelPalette.uiAccentGreen,
              onPressed: game.togglePause,
              child: const PixelText(
                'RESUME',
                size: 14,
                color: PixelPalette.white,
                shadowOffset: 2,
              ),
            ),
            const SizedBox(height: 12),
            PixelButton(
              color: PixelPalette.uiAccentOrange,
              onPressed: game.resetToReady,
              child: const PixelText(
                'RESTART',
                size: 14,
                color: PixelPalette.white,
                shadowOffset: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
