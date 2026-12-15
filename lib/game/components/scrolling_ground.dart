import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:goose/art/goose_sprites.dart';
import 'package:goose/art/pixel_sprite_builder.dart';
import 'package:goose/game/constants.dart';
import 'package:goose/game/goose_game.dart';

class ScrollingGround extends PositionComponent with HasGameReference<GooseGame> {
  final GooseSpriteSheet sprites;
  final List<SpriteComponent> _tiles = [];
  late final RectangleHitbox _hitbox;
  static const double _tileWidth = 24.0;

  ScrollingGround({required this.sprites})
      : super(
          position: Vector2(0, GameConstants.playableHeight),
          size: Vector2(
            GameConstants.defaultWorldWidth,
            GameConstants.groundHeight,
          ),
          priority: 5,
        );

  @override
  Future<void> onLoad() async {
    _hitbox = RectangleHitbox(
      size: Vector2(game.worldWidth, GameConstants.groundHeight),
      collisionType: CollisionType.passive,
    );
    add(_hitbox);
    _syncTiles();
    game.winterThemeNotifier.addListener(_applyTheme);
  }

  @override
  void onRemove() {
    game.winterThemeNotifier.removeListener(_applyTheme);
    super.onRemove();
  }

  Sprite get _currentSprite => game.winterThemeNotifier.value
      ? sprites.winterGroundTile
      : sprites.groundTile;

  void _applyTheme() {
    final sprite = _currentSprite;
    for (final tile in _tiles) {
      tile.sprite = sprite;
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (!isLoaded) return;
    this.size.setValues(game.worldWidth, GameConstants.groundHeight);
    _hitbox.size.setValues(game.worldWidth, GameConstants.groundHeight);
    _syncTiles();
  }

  void _syncTiles() {
    final needed = (game.worldWidth / _tileWidth).ceil() + 2;
    while (_tiles.length < needed) {
      final startX = _tiles.isEmpty
          ? 0.0
          : _tiles.map((t) => t.x + _tileWidth).reduce((a, b) => a > b ? a : b);
      final tile = SpriteComponent(
        sprite: _currentSprite,
        position: Vector2(startX, 0),
        size: Vector2(_tileWidth, GameConstants.groundHeight),
        paint: PixelSpriteBuilder.pixelPaint(),
      );
      _tiles.add(tile);
      add(tile);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    final state = game.state;
    if (state != GameState.ready && state != GameState.playing) {
      return;
    }

    final dx = game.currentScrollSpeed * dt;
    for (final tile in _tiles) {
      tile.x -= dx;
    }

    for (final tile in _tiles) {
      if (tile.x + _tileWidth <= 0) {
        var maxRight = 0.0;
        for (final other in _tiles) {
          if (other.x + _tileWidth > maxRight) {
            maxRight = other.x + _tileWidth;
          }
        }
        tile.x = maxRight;
      }
    }
  }
}
