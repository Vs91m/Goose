import 'package:flame/widgets.dart';
import 'package:goose/art/pixel_palette.dart';
import 'package:goose/game/constants.dart';
import 'package:goose/game/goose_game.dart';
import 'package:goose/ui/pixel_widgets.dart';
import 'package:material_ui/material_ui.dart';

class UnlockablesOverlay extends StatelessWidget {
  final GooseGame game;

  const UnlockablesOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xAA141020),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: PixelPanel(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: ValueListenableBuilder<int>(
          valueListenable: game.bestScoreNotifier,
          builder: (context, best, _) {
            return ValueListenableBuilder<GooseSkin>(
              valueListenable: game.skinNotifier,
              builder: (context, selected, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const PixelText(
                          'UNLOCKABLES',
                          size: 20,
                          color: PixelPalette.uiPanelBorder,
                          shadowOffset: 0,
                        ),
                        const SizedBox(width: 16),
                        PixelText(
                          'BEST: $best',
                          size: 12,
                          color: PixelPalette.uiAccentOrange,
                          shadowOffset: 0,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: GooseSkin.values.map((skin) {
                          final unlocked = best >= skin.unlockScore;
                          final isSelected = selected == skin;
                          final previewSprite = (skin == GooseSkin.classic &&
                                  game.winterThemeNotifier.value)
                              ? game.sprites.winterClassicFlying[1]
                              : game.sprites.gooseSkinsFlying[skin]![1];

                          return GestureDetector(
                            onTap: unlocked ? () => game.selectSkin(skin) : null,
                            child: Container(
                              width: 132,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? PixelPalette.uiAccentGreen
                                    : unlocked
                                        ? PixelPalette.uiPanelHighlight
                                        : PixelPalette.uiPanelShadow,
                                border: Border.all(
                                  color: PixelPalette.uiPanelBorder,
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Opacity(
                                    opacity: unlocked ? 1.0 : 0.45,
                                    child: SizedBox(
                                      width: 48,
                                      height: 36,
                                      child: SpriteWidget(
                                        sprite: previewSprite,
                                        paint: Paint()
                                          ..filterQuality = FilterQuality.none
                                          ..isAntiAlias = false,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  PixelText(
                                    skin.label,
                                    size: 11,
                                    color: isSelected
                                        ? PixelPalette.white
                                        : PixelPalette.uiPanelBorder,
                                    shadowOffset: 0,
                                  ),
                                  const SizedBox(height: 4),
                                  PixelText(
                                    !unlocked
                                        ? 'LOCKED: ${skin.unlockScore}'
                                        : isSelected
                                            ? 'EQUIPPED'
                                            : 'SELECT',
                                    size: 9,
                                    color: !unlocked
                                        ? PixelPalette.uiPanelBorder
                                        : isSelected
                                            ? PixelPalette.sunCore
                                            : PixelPalette.uiAccentOrange,
                                    shadowOffset: 0,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    PixelButton(
                      color: PixelPalette.uiAccentOrange,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      onPressed: game.closeUnlockables,
                      child: const PixelText(
                        'BACK',
                        size: 13,
                        color: PixelPalette.white,
                        shadowOffset: 1,
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
