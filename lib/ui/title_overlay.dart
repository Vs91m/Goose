import 'package:goose/art/pixel_palette.dart';
import 'package:goose/game/goose_game.dart';
import 'package:goose/ui/pixel_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class TitleOverlay extends StatelessWidget {
  final GooseGame game;

  const TitleOverlay({super.key, required this.game});

  Future<void> _openUrl(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const PixelText(
                      'GOOSE',
                      size: 40,
                      color: PixelPalette.white,
                      shadowOffset: 4,
                    ),
                    const SizedBox(height: 6),
                    const PixelText(
                      'FLAP. DODGE. SURVIVE.',
                      size: 12,
                      color: PixelPalette.sunCore,
                      shadowOffset: 2,
                    ),
                    const SizedBox(height: 32),
                    PixelPanel(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const PixelText(
                            'TAP TO PLAY',
                            size: 14,
                            color: PixelPalette.uiAccentOrange,
                            shadowOffset: 1,
                          ),
                          const SizedBox(height: 6),
                          ValueListenableBuilder<int>(
                            valueListenable: game.bestScoreNotifier,
                            builder: (context, best, _) {
                              return PixelText(
                                'BEST: $best',
                                size: 13,
                                color: PixelPalette.uiPanelBorder,
                                shadowOffset: 0,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PixelButton(
                  color: PixelPalette.uiPanelBg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  onPressed: () =>
                      _openUrl('https://github.com/sidhant947/Goose'),
                  child: const PixelText(
                    'GITHUB',
                    size: 11,
                    color: PixelPalette.uiPanelBorder,
                    shadowOffset: 0,
                  ),
                ),
                const SizedBox(width: 8),
                PixelButton(
                  color: PixelPalette.uiPanelBg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  onPressed: () => _openUrl('https://ko-fi.com/sidhant947'),
                  child: const PixelText(
                    'BUY ME A COFFEE',
                    size: 11,
                    color: PixelPalette.uiPanelBorder,
                    shadowOffset: 0,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PixelButton(
                  color: PixelPalette.uiPanelBg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  onPressed: game.openUnlockables,
                  child: const PixelText(
                    'SKINS',
                    size: 11,
                    color: PixelPalette.uiPanelBorder,
                    shadowOffset: 0,
                  ),
                ),
                const SizedBox(width: 8),
                ValueListenableBuilder<bool>(
                  valueListenable: game.winterThemeNotifier,
                  builder: (context, winter, _) {
                    return PixelButton(
                      color: PixelPalette.uiPanelBg,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      onPressed: game.toggleWinterTheme,
                      child: PixelText(
                        winter ? 'WINTER: ON' : 'WINTER: OFF',
                        size: 11,
                        color: PixelPalette.uiPanelBorder,
                        shadowOffset: 0,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                ValueListenableBuilder<bool>(
                  valueListenable: game.mutedNotifier,
                  builder: (context, muted, _) {
                    return PixelButton(
                      color: PixelPalette.uiPanelBg,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      onPressed: game.toggleMute,
                      child: PixelText(
                        muted ? 'SFX: OFF' : 'SFX: ON',
                        size: 11,
                        color: PixelPalette.uiPanelBorder,
                        shadowOffset: 0,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
