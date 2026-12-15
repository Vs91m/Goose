import 'dart:math';

import 'package:flame/components.dart';
import 'package:goose/art/goose_sprites.dart';
import 'package:goose/game/components/best_record_marker.dart';
import 'package:goose/game/components/collectible_item.dart';
import 'package:goose/game/components/hazard_wasp.dart';
import 'package:goose/game/components/pipe_pair.dart';
import 'package:goose/game/constants.dart';
import 'package:goose/game/goose_game.dart';

class PipeSpawner extends Component with HasGameReference<GooseGame> {
  final GooseSpriteSheet sprites;
  final Random _rng;
  double _distanceSinceLast = 0;
  bool _hasSpawnedFirst = false;
  int _pipesSpawned = 0;

  PipeSpawner({required this.sprites, Random? rng}) : _rng = rng ?? Random();

  void reset() {
    _distanceSinceLast = 0;
    _hasSpawnedFirst = false;
    _pipesSpawned = 0;
    final pipes = game.world.children.whereType<PipePair>().toList();
    for (final pipe in pipes) {
      pipe.removeFromParent();
    }
    final items = game.world.children.whereType<CollectibleItem>().toList();
    for (final item in items) {
      item.removeFromParent();
    }
    final wasps = game.world.children.whereType<HazardWasp>().toList();
    for (final wasp in wasps) {
      wasp.removeFromParent();
    }
    final markers = game.world.children.whereType<BestRecordMarker>().toList();
    for (final marker in markers) {
      marker.removeFromParent();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.state != GameState.playing) return;

    if (!_hasSpawnedFirst) {
      _hasSpawnedFirst = true;
      _distanceSinceLast = 0;
      _spawnPipe(game.worldWidth + 24);
      return;
    }

    _distanceSinceLast += game.currentScrollSpeed * dt;
    if (_distanceSinceLast >= GameConstants.pipeSpacing) {
      _distanceSinceLast -= GameConstants.pipeSpacing;
      _spawnPipe(game.worldWidth + 16);
    }
  }

  void _spawnPipe(double startX) {
    final minY = GameConstants.pipeMinCenterY;
    final maxY = GameConstants.pipeMaxCenterY;
    final gapCenterY = minY + _rng.nextDouble() * (maxY - minY);
    final moving = game.score >= 8 && _rng.nextDouble() < 0.4;

    game.world.add(
      PipePair(
        sprites: sprites,
        gapCenterY: gapCenterY,
        startX: startX,
        moving: moving,
        phase: _rng.nextDouble() * pi * 2,
      ),
    );

    _pipesSpawned++;
    if (game.bestScore > 0 && _pipesSpawned == game.bestScore) {
      game.world.add(
        BestRecordMarker(startX: startX + GameConstants.pipeCapWidth / 2),
      );
    }

    if (!moving) {
      if (!game.hasShieldNotifier.value && _rng.nextDouble() < 0.12) {
        game.world.add(
          CollectibleItem(
            sprites: sprites,
            position: Vector2(
              startX + GameConstants.pipeCapWidth / 2,
              gapCenterY,
            ),
            isShield: true,
          ),
        );
      } else if (_rng.nextDouble() < 0.35) {
        game.world.add(
          CollectibleItem(
            sprites: sprites,
            position: Vector2(
              startX + GameConstants.pipeCapWidth / 2,
              gapCenterY,
            ),
          ),
        );
      }
    }

    if (game.score >= 15 && _rng.nextDouble() < 0.3) {
      final waspY = minY + _rng.nextDouble() * (maxY - minY);
      game.world.add(
        HazardWasp(
          sprites: sprites,
          targetY: waspY,
        ),
      );
    }
  }
}
