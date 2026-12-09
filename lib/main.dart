import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:goose/art/pixel_palette.dart';
import 'package:goose/game/goose_game.dart';
import 'package:goose/ui/game_over_overlay.dart';
import 'package:goose/ui/hud_overlay.dart';
import 'package:goose/ui/pause_overlay.dart';
import 'package:goose/ui/title_overlay.dart';
import 'package:goose/ui/unlockables_overlay.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const GooseApp());
}

class GooseApp extends StatelessWidget {
  final GooseGame? game;

  const GooseApp({super.key, this.game});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Goose',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: PixelPalette.backdrop,
      ),
      home: Scaffold(
        backgroundColor: PixelPalette.backdrop,
        body: GameWidget<GooseGame>.controlled(
          gameFactory: () => game ?? GooseGame(),
          overlayBuilderMap: {
            GooseGame.titleOverlayId: (context, g) => TitleOverlay(game: g),
            GooseGame.hudOverlayId: (context, g) => HudOverlay(game: g),
            GooseGame.pauseOverlayId: (context, g) => PauseOverlay(game: g),
            GooseGame.gameOverOverlayId: (context, g) =>
                GameOverOverlay(game: g),
            GooseGame.unlockablesOverlayId: (context, g) =>
                UnlockablesOverlay(game: g),
          },
        ),
      ),
    );
  }
}
