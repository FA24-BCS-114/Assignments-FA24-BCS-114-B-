import 'package:flutter/services.dart';

enum SfxEvent {
  shoot('shoot'),
  bounce('bounce'),
  breakBrick('break'),
  powerup('powerup'),
  victory('victory'),
  gameOver('gameover');

  const SfxEvent(this.channelName);
  final String channelName;
}

class AudioService {
  AudioService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('neon_forge_114/audio');

  final MethodChannel _channel;
  bool sfxEnabled = true;
  bool bgmEnabled = true;
  bool hapticsEnabled = true;

  DateTime _lastBounceTime = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastBreakTime = DateTime.fromMillisecondsSinceEpoch(0);

  void configure({
    required bool bgm,
    required bool sfx,
    required bool haptics,
  }) {
    bgmEnabled = bgm;
    sfxEnabled = sfx;
    hapticsEnabled = haptics;
    _safeInvoke('setBgmEnabled', {'enabled': bgmEnabled});
    _safeInvoke('setSfxEnabled', {'enabled': sfxEnabled});
  }

  Future<void> startBgm() async {
    if (!bgmEnabled) return;
    await _safeInvoke('startBgm');
  }

  Future<void> stopBgm() async {
    await _safeInvoke('stopBgm');
  }

  Future<void> playSfx(SfxEvent event, {double volume = 0.85}) async {
    final now = DateTime.now();
    if (event == SfxEvent.bounce) {
      if (now.difference(_lastBounceTime).inMilliseconds < 45) return;
      _lastBounceTime = now;
    } else if (event == SfxEvent.breakBrick) {
      if (now.difference(_lastBreakTime).inMilliseconds < 35) return;
      _lastBreakTime = now;
    }

    if (hapticsEnabled) {
      _playHaptic(event);
    }

    if (!sfxEnabled) return;

    final handled = await _safeInvoke('playSfx', {
      'name': event.channelName,
      'volume': volume,
    });

    if (!handled && event == SfxEvent.shoot) {
      try {
        await SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }

  void _playHaptic(SfxEvent event) {
    try {
      switch (event) {
        case SfxEvent.shoot:
        case SfxEvent.bounce:
          HapticFeedback.selectionClick();
        case SfxEvent.breakBrick:
        case SfxEvent.powerup:
          HapticFeedback.lightImpact();
        case SfxEvent.victory:
          HapticFeedback.mediumImpact();
        case SfxEvent.gameOver:
          HapticFeedback.heavyImpact();
      }
    } catch (_) {
      // Ignore on unsupported platforms/tests
    }
  }

  Future<bool> _safeInvoke(String method, [Map<String, dynamic>? args]) async {
    try {
      await _channel.invokeMethod<void>(method, args);
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
