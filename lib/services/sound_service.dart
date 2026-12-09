import 'dart:async';

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';

class SoundService {
  static const int _maxConcurrentPlayers = 6;
  static const List<String> _files = [
    'flap.wav',
    'score.wav',
    'hit.wav',
    'swoosh.wav',
    'coin.wav',
  ];

  final Set<AudioPlayer> _activePlayers = {};
  bool _muted = false;
  bool _preloaded = false;
  bool _disposed = false;

  bool get isMuted => _muted;

  @visibleForTesting
  int get activePlayerCount => _activePlayers.length;

  void setMuted(bool muted) {
    _muted = muted;
  }

  Future<void> preload() async {
    if (_preloaded || _disposed) return;
    _preloaded = true;
    try {
      await FlameAudio.audioCache.loadAll(_files);
    } catch (_) {}
  }

  void playFlap() => _play('flap.wav');
  void playScore() => _play('score.wav');
  void playHit() => _play('hit.wav');
  void playSwoosh() => _play('swoosh.wav');
  void playCoin() => _play('coin.wav');

  void _play(String file) {
    if (_muted || _disposed) return;
    while (_activePlayers.length >= _maxConcurrentPlayers) {
      final oldest = _activePlayers.first;
      _activePlayers.remove(oldest);
      unawaited(_safeDispose(oldest));
    }
    final player = AudioPlayer()..audioCache = FlameAudio.audioCache;
    _activePlayers.add(player);
    unawaited(_playAndDispose(player, file));
  }

  Future<void> _playAndDispose(AudioPlayer player, String file) async {
    try {
      if (_disposed) {
        _activePlayers.remove(player);
        await _safeDispose(player);
        return;
      }
      unawaited(
        player.onPlayerComplete.first.timeout(const Duration(seconds: 2)).then(
              (_) {
                _activePlayers.remove(player);
                return _safeDispose(player);
              },
              onError: (_) {
                _activePlayers.remove(player);
                return _safeDispose(player);
              },
            ),
      );
      await player.setReleaseMode(ReleaseMode.release);
      if (_disposed || !_activePlayers.contains(player)) {
        _activePlayers.remove(player);
        await _safeDispose(player);
        return;
      }
      await player.play(
        AssetSource(file),
        volume: 0.6,
        mode: PlayerMode.lowLatency,
      );
    } catch (_) {
      _activePlayers.remove(player);
      await _safeDispose(player);
    }
  }

  Future<void> _safeDispose(AudioPlayer player) async {
    try {
      await player.dispose();
    } catch (_) {}
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    final players = _activePlayers.toList();
    _activePlayers.clear();
    for (final player in players) {
      try {
        await player.stop();
        await player.dispose();
      } catch (_) {}
    }
  }
}
