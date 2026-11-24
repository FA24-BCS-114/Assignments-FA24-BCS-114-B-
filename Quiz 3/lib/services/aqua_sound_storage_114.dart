import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/aqua_game_models_114.dart';
import 'web_audio_stub_114.dart'
    if (dart.library.html) 'web_audio_html_114.dart';

class AquaSavedSnapshot114 {
  final int currentLevel;
  final int maxUnlockedLevel;
  final Set<int> completedLevels;
  final Map<int, int> bestMovesByLevel;
  final Map<int, int> starsByLevel;
  final List<GlassTubeModel114>? savedLevelTubes;
  final int savedMoveCount;
  final bool bgmEnabled;
  final bool sfxEnabled;
  final bool vibrationEnabled;
  final int totalPours;
  final int totalHintsUsed;

  const AquaSavedSnapshot114({
    required this.currentLevel,
    required this.maxUnlockedLevel,
    required this.completedLevels,
    required this.bestMovesByLevel,
    required this.starsByLevel,
    required this.savedLevelTubes,
    required this.savedMoveCount,
    required this.bgmEnabled,
    required this.sfxEnabled,
    required this.vibrationEnabled,
    required this.totalPours,
    required this.totalHintsUsed,
  });
}

class AquaLocalStorage114 {
  static const String _kCurrentLevel = 'aqua114_current_level';
  static const String _kUnlockedLevel = 'aqua114_unlocked_level';
  static const String _kCompletedLevels = 'aqua114_completed_levels';
  static const String _kBestMoves = 'aqua114_best_moves';
  static const String _kStars = 'aqua114_stars';
  static const String _kSavedTubes = 'aqua114_saved_tubes';
  static const String _kSavedMoveCount = 'aqua114_saved_moves';
  static const String _kBgm = 'aqua114_bgm';
  static const String _kSfx = 'aqua114_sfx';
  static const String _kVibrate = 'aqua114_vibrate';
  static const String _kTotalPours = 'aqua114_total_pours';
  static const String _kTotalHints = 'aqua114_total_hints';

  Future<AquaSavedSnapshot114> loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = prefs.getInt(_kCurrentLevel) ?? 1;
      final unlocked = prefs.getInt(_kUnlockedLevel) ?? 3;
      final completedRaw =
          prefs.getStringList(_kCompletedLevels) ?? ['1', '2'];
      final completed = completedRaw
          .map((e) => int.tryParse(e) ?? 1)
          .toSet();

      final bestMap = <int, int>{1: 5, 2: 7};
      final bestJson = prefs.getString(_kBestMoves);
      if (bestJson != null) {
        final decoded = jsonDecode(bestJson) as Map<String, dynamic>;
        bestMap.clear();
        decoded.forEach((k, v) {
          final lvl = int.tryParse(k);
          if (lvl != null) bestMap[lvl] = (v as num).toInt();
        });
      }

      final starsMap = <int, int>{1: 3, 2: 3};
      final starsJson = prefs.getString(_kStars);
      if (starsJson != null) {
        final decoded = jsonDecode(starsJson) as Map<String, dynamic>;
        starsMap.clear();
        decoded.forEach((k, v) {
          final lvl = int.tryParse(k);
          if (lvl != null) starsMap[lvl] = (v as num).toInt();
        });
      }

      List<GlassTubeModel114>? savedTubes;
      final tubesRaw = prefs.getString(_kSavedTubes);
      if (tubesRaw != null && tubesRaw.isNotEmpty) {
        final decoded = jsonDecode(tubesRaw) as List<dynamic>;
        savedTubes = decoded
            .map((e) => GlassTubeModel114.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      return AquaSavedSnapshot114(
        currentLevel: current,
        maxUnlockedLevel: unlocked,
        completedLevels: completed,
        bestMovesByLevel: bestMap,
        starsByLevel: starsMap,
        savedLevelTubes: savedTubes,
        savedMoveCount: prefs.getInt(_kSavedMoveCount) ?? 0,
        bgmEnabled: prefs.getBool(_kBgm) ?? true,
        sfxEnabled: prefs.getBool(_kSfx) ?? true,
        vibrationEnabled: prefs.getBool(_kVibrate) ?? true,
        totalPours: prefs.getInt(_kTotalPours) ?? 12,
        totalHintsUsed: prefs.getInt(_kTotalHints) ?? 1,
      );
    } catch (_) {
      return const AquaSavedSnapshot114(
        currentLevel: 1,
        maxUnlockedLevel: 3,
        completedLevels: {1, 2},
        bestMovesByLevel: {1: 5, 2: 7},
        starsByLevel: {1: 3, 2: 3},
        savedLevelTubes: null,
        savedMoveCount: 0,
        bgmEnabled: true,
        sfxEnabled: true,
        vibrationEnabled: true,
        totalPours: 12,
        totalHintsUsed: 1,
      );
    }
  }

  Future<void> saveProgress({
    required int currentLevel,
    required int maxUnlockedLevel,
    required Set<int> completedLevels,
    required Map<int, int> bestMovesByLevel,
    required Map<int, int> starsByLevel,
    required List<GlassTubeModel114> currentTubes,
    required int currentMoves,
    required bool bgmEnabled,
    required bool sfxEnabled,
    required bool vibrationEnabled,
    required int totalPours,
    required int totalHintsUsed,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kCurrentLevel, currentLevel);
      await prefs.setInt(_kUnlockedLevel, maxUnlockedLevel);
      await prefs.setStringList(
        _kCompletedLevels,
        completedLevels.map((e) => e.toString()).toList(),
      );
      await prefs.setString(
        _kBestMoves,
        jsonEncode(bestMovesByLevel.map((k, v) => MapEntry(k.toString(), v))),
      );
      await prefs.setString(
        _kStars,
        jsonEncode(starsByLevel.map((k, v) => MapEntry(k.toString(), v))),
      );
      await prefs.setString(
        _kSavedTubes,
        jsonEncode(currentTubes.map((e) => e.toJson()).toList()),
      );
      await prefs.setInt(_kSavedMoveCount, currentMoves);
      await prefs.setBool(_kBgm, bgmEnabled);
      await prefs.setBool(_kSfx, sfxEnabled);
      await prefs.setBool(_kVibrate, vibrationEnabled);
      await prefs.setInt(_kTotalPours, totalPours);
      await prefs.setInt(_kTotalHints, totalHintsUsed);
    } catch (_) {}
  }
}

/// Real Audible WAV Sound & Haptic Manager for AquaSort Alchemy 114
class AquaSoundEngine114 {
  final PlatformWavPlayer114 _player = PlatformWavPlayer114();
  final Map<String, String> _cachedDataUris = {};

  bool bgmEnabled = true;
  bool sfxEnabled = true;
  bool vibrationEnabled = true;
  bool _bgmPlaying = false;

  bool get isBgmPlaying => _bgmPlaying && bgmEnabled;

  Future<void> syncBgmState(bool enabled) async {
    bgmEnabled = enabled;
    _bgmPlaying = enabled;
    if (enabled) {
      final uri = await _loadWavDataUri('assets/audio/bgm.wav');
      if (uri != null) {
        _player.playWavDataUri(uri, loop: true, volume: 0.25);
      }
    } else {
      _player.stopBgm();
    }
  }

  Future<void> ensureBgmStartedOnUserGesture() async {
    if (bgmEnabled && !_bgmPlaying) {
      await syncBgmState(true);
    }
  }

  Future<void> playClick() async {
    await ensureBgmStartedOnUserGesture();
    if (sfxEnabled) {
      final uri = await _loadWavDataUri('assets/audio/click.wav');
      if (uri != null) _player.playWavDataUri(uri, volume: 0.45);
      SystemSound.play(SystemSoundType.click);
    }
    if (vibrationEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> playTubeSelect() async {
    await ensureBgmStartedOnUserGesture();
    if (sfxEnabled) {
      final uri = await _loadWavDataUri('assets/audio/select.wav');
      if (uri != null) _player.playWavDataUri(uri, volume: 0.55);
      SystemSound.play(SystemSoundType.click);
    }
    if (vibrationEnabled) {
      HapticFeedback.lightImpact();
    }
  }

  Future<void> playLiquidPour() async {
    await ensureBgmStartedOnUserGesture();
    if (sfxEnabled) {
      final uri = await _loadWavDataUri('assets/audio/pour.wav');
      if (uri != null) _player.playWavDataUri(uri, volume: 0.72);
      SystemSound.play(SystemSoundType.click);
    }
    if (vibrationEnabled) {
      HapticFeedback.mediumImpact();
    }
  }

  Future<void> playInvalidMove() async {
    await ensureBgmStartedOnUserGesture();
    if (sfxEnabled) {
      final uri = await _loadWavDataUri('assets/audio/invalid.wav');
      if (uri != null) _player.playWavDataUri(uri, volume: 0.65);
      SystemSound.play(SystemSoundType.alert);
    }
    if (vibrationEnabled) {
      HapticFeedback.heavyImpact();
    }
  }

  Future<void> playLevelVictory() async {
    if (sfxEnabled) {
      final uri = await _loadWavDataUri('assets/audio/victory.wav');
      if (uri != null) _player.playWavDataUri(uri, volume: 0.8);
      SystemSound.play(SystemSoundType.click);
    }
    if (vibrationEnabled) {
      HapticFeedback.heavyImpact();
    }
  }

  Future<String?> _loadWavDataUri(String assetPath) async {
    if (_cachedDataUris.containsKey(assetPath)) {
      return _cachedDataUris[assetPath];
    }
    try {
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List();
      final b64 = base64Encode(bytes);
      final uri = 'data:audio/wav;base64,$b64';
      _cachedDataUris[assetPath] = uri;
      return uri;
    } catch (_) {
      return null;
    }
  }
}
