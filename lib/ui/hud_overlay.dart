import 'package:goose/art/pixel_palette.dart';
import 'package:goose/game/goose_game.dart';
import 'package:goose/ui/pixel_widgets.dart';
import 'package:material_ui/material_ui.dart';

class HudOverlay extends StatelessWidget {
  final GooseGame game;

  const HudOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          IgnorePointer(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 24),
                child: ValueListenableBuilder<int>(
                  valueListenable: game.scoreNotifier,
                  builder: (context, score, _) {
                    return TweenAnimationBuilder<double>(
                      key: ValueKey<int>(score),
                      tween: Tween<double>(
                        begin: score > 0 ? 1.28 : 1.0,
                        end: 1.0,
                      ),
                      duration: const Duration(milliseconds: 140),
                      curve: Curves.easeOutBack,
                      builder: (context, scale, child) {
                        return Transform.scale(scale: scale, child: child);
                      },
                      child: PixelText(
                        '$score',
                        size: 40,
                        color: PixelPalette.white,
                        shadowOffset: 3,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: IgnorePointer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ValueListenableBuilder<bool>(
                    valueListenable: game.hasShieldNotifier,
                    builder: (context, hasShield, _) {
                      if (!hasShield) return const SizedBox.shrink();
                      return Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: PixelPalette.iceDark,
                          border: Border.all(
                            color: PixelPalette.iceHighlight,
                            width: 1.5,
                          ),
                        ),
                        child: const PixelText(
                          'SHIELD',
                          size: 10,
                          color: PixelPalette.white,
                          shadowOffset: 0,
                        ),
                      );
                    },
                  ),
                  ValueListenableBuilder<int>(
                    valueListenable: game.cornStreakNotifier,
                    builder: (context, streak, _) {
                      if (streak <= 1) return const SizedBox.shrink();
                      return PixelText(
                        'CORN x$streak',
                        size: 11,
                        color: PixelPalette.goldLight,
                        shadowOffset: 1,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ValueListenableBuilder<bool>(
                  valueListenable: game.mutedNotifier,
                  builder: (context, muted, _) {
                    return PixelButton(
                      color: PixelPalette.uiPanelBg,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      onPressed: game.toggleMute,
                      child: PixelText(
                        muted ? 'MUTE' : 'SFX',
                        size: 11,
                        color: PixelPalette.uiPanelBorder,
                        shadowOffset: 0,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                PixelButton(
                  color: PixelPalette.uiPanelBg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  onPressed: game.togglePause,
                  child: const PixelText(
                    '||',
                    size: 11,
                    color: PixelPalette.uiPanelBorder,
                    shadowOffset: 0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
