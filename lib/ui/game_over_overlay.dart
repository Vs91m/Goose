import 'package:material_ui/material_ui.dart';
import 'package:goose/art/pixel_palette.dart';
import 'package:goose/game/constants.dart';
import 'package:goose/game/goose_game.dart';
import 'package:goose/ui/pixel_widgets.dart';

class GameOverOverlay extends StatelessWidget {
  final GooseGame game;

  const GameOverOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final score = game.score;
    final best = game.bestScore;
    final isNew = game.isNewBestNotifier.value;
    final medal = GameConstants.medalForScore(score);

    return Container(
      color: const Color(0x66141020),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PixelText(
            'GAME OVER',
            size: 28,
            color: PixelPalette.uiAccentOrange,
            shadowOffset: 3,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              PixelPanel(
            padding: const EdgeInsets.all(14),
            child: SizedBox(
              width: 220,
              height: 96,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const PixelText(
                        'MEDAL',
                        size: 11,
                        color: PixelPalette.uiPanelBorder,
                        shadowOffset: 0,
                      ),
                      const SizedBox(height: 8),
                      PixelMedalBadge(game: game, tier: medal),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const PixelText(
                        'SCORE',
                        size: 11,
                        color: PixelPalette.uiPanelBorder,
                        shadowOffset: 0,
                      ),
                      const SizedBox(height: 4),
                      PixelText(
                        '$score',
                        size: 22,
                        color: PixelPalette.white,
                        shadowOffset: 2,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isNew) ...[
                            Container(
                              color: PixelPalette.uiNewBadge,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: const PixelText(
                                'NEW',
                                size: 9,
                                color: PixelPalette.white,
                                shadowOffset: 0,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          const PixelText(
                            'BEST',
                            size: 11,
                            color: PixelPalette.uiPanelBorder,
                            shadowOffset: 0,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      PixelText(
                        '$best',
                        size: 22,
                        color: PixelPalette.white,
                        shadowOffset: 2,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          ValueListenableBuilder<List<MissionProgress>>(
            valueListenable: game.missionsNotifier,
            builder: (context, missions, _) {
              if (missions.isEmpty) return const SizedBox.shrink();
              return PixelPanel(
                padding: const EdgeInsets.all(14),
                child: SizedBox(
                  width: 220,
                  height: 96,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const PixelText(
                        'MISSIONS',
                        size: 11,
                        color: PixelPalette.uiPanelBorder,
                        shadowOffset: 0,
                      ),
                      ...missions.map((m) {
                        final done = m.completed;
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            PixelText(
                              m.label,
                              size: 9,
                              color: done
                                  ? PixelPalette.uiAccentGreen
                                  : PixelPalette.uiPanelBorder,
                              shadowOffset: 0,
                            ),
                            PixelText(
                              '${m.current}/${m.target}',
                              size: 9,
                              color: done
                                  ? PixelPalette.uiAccentGreen
                                  : PixelPalette.uiAccentOrange,
                              shadowOffset: 0,
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              );
            },
          ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelButton(
                color: PixelPalette.uiAccentGreen,
                onPressed: game.playAgain,
                child: const PixelText(
                  'PLAY AGAIN',
                  size: 14,
                  color: PixelPalette.white,
                  shadowOffset: 2,
                ),
              ),
              const SizedBox(width: 12),
              PixelButton(
                color: PixelPalette.uiPanelBg,
                onPressed: game.resetToReady,
                child: const PixelText(
                  'MAIN MENU',
                  size: 14,
                  color: PixelPalette.uiPanelBorder,
                  shadowOffset: 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
