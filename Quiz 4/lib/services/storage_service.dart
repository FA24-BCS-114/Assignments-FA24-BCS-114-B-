import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/level_blueprints.dart';
import '../models/game_models.dart';
import 'audio_service.dart';

class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _kHighScore = 'nf114_high_score';
  static const String _kEndlessBestScore = 'nf114_endless_best_score';
  static const String _kEndlessBestWave = 'nf114_endless_best_wave';
  static const String _kMaxUnlockedLevel = 'nf114_max_unlocked_level';
  static const String _kLevelStars = 'nf114_level_stars';
  static const String _kLevelBestScores = 'nf114_level_best_scores';
  static const String _kTotalBricks = 'nf114_total_bricks';
  static const String _kTotalBombs = 'nf114_total_bombs';
  static const String _kMaxCombo = 'nf114_max_combo';
  static const String _kMaxBalls = 'nf114_max_balls';
  static const String _kAchievements = 'nf114_achievements';

  static const String _kBgmEnabled = 'nf114_bgm_enabled';
  static const String _kSfxEnabled = 'nf114_sfx_enabled';
  static const String _kHapticsEnabled = 'nf114_haptics_enabled';
  static const String _kTrajectoryGuide = 'nf114_trajectory_guide';

  PlayerProgress loadProgress() {
    final starsJson = _prefs.getString(_kLevelStars);
    final scoresJson = _prefs.getString(_kLevelBestScores);
    final achList = _prefs.getStringList(_kAchievements) ?? const <String>[];

    return PlayerProgress(
      highScore: _prefs.getInt(_kHighScore) ?? 0,
      endlessBestScore: _prefs.getInt(_kEndlessBestScore) ?? 0,
      endlessBestWave: _prefs.getInt(_kEndlessBestWave) ?? 0,
      maxUnlockedLevel: (_prefs.getInt(_kMaxUnlockedLevel) ?? 1)
          .clamp(1, LevelBlueprints.totalLevels),
      levelStars: _decodeIntMap(starsJson),
      levelBestScores: _decodeIntMap(scoresJson),
      totalBricksDestroyed: _prefs.getInt(_kTotalBricks) ?? 0,
      totalBombsTriggered: _prefs.getInt(_kTotalBombs) ?? 0,
      maxComboAchieved: _prefs.getInt(_kMaxCombo) ?? 0,
      maxBallsOwned: _prefs.getInt(_kMaxBalls) ?? 6,
      unlockedAchievements: achList.toSet(),
      settings: GameSettings(
        bgmEnabled: _prefs.getBool(_kBgmEnabled) ?? true,
        sfxEnabled: _prefs.getBool(_kSfxEnabled) ?? true,
        hapticsEnabled: _prefs.getBool(_kHapticsEnabled) ?? true,
        trajectoryGuideEnabled: _prefs.getBool(_kTrajectoryGuide) ?? true,
      ),
    );
  }

  Future<void> saveProgress(PlayerProgress progress) async {
    await _prefs.setInt(_kHighScore, progress.highScore);
    await _prefs.setInt(_kEndlessBestScore, progress.endlessBestScore);
    await _prefs.setInt(_kEndlessBestWave, progress.endlessBestWave);
    await _prefs.setInt(_kMaxUnlockedLevel, progress.maxUnlockedLevel);
    await _prefs.setString(_kLevelStars, _encodeIntMap(progress.levelStars));
    await _prefs.setString(
      _kLevelBestScores,
      _encodeIntMap(progress.levelBestScores),
    );
    await _prefs.setInt(_kTotalBricks, progress.totalBricksDestroyed);
    await _prefs.setInt(_kTotalBombs, progress.totalBombsTriggered);
    await _prefs.setInt(_kMaxCombo, progress.maxComboAchieved);
    await _prefs.setInt(_kMaxBalls, progress.maxBallsOwned);
    await _prefs.setStringList(
      _kAchievements,
      progress.unlockedAchievements.toList()..sort(),
    );
    await _prefs.setBool(_kBgmEnabled, progress.settings.bgmEnabled);
    await _prefs.setBool(_kSfxEnabled, progress.settings.sfxEnabled);
    await _prefs.setBool(_kHapticsEnabled, progress.settings.hapticsEnabled);
    await _prefs.setBool(
      _kTrajectoryGuide,
      progress.settings.trajectoryGuideEnabled,
    );
  }

  Future<void> resetProgress() async {
    final keepSettings = loadProgress().settings;
    await saveProgress(PlayerProgress(settings: keepSettings));
  }

  Map<int, int> _decodeIntMap(String? raw) {
    if (raw == null || raw.isEmpty) return <int, int>{};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(int.parse(key), (value as num).toInt()),
      );
    } catch (_) {
      return <int, int>{};
    }
  }

  String _encodeIntMap(Map<int, int> map) {
    final stringMap = map.map((key, value) => MapEntry(key.toString(), value));
    return jsonEncode(stringMap);
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(ref.watch(sharedPreferencesProvider));
});

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioService();
  final settings = ref.read(progressProvider).settings;
  service.configure(
    bgm: settings.bgmEnabled,
    sfx: settings.sfxEnabled,
    haptics: settings.hapticsEnabled,
  );
  return service;
});

class ProgressNotifier extends StateNotifier<PlayerProgress> {
  ProgressNotifier(this._storage) : super(_storage.loadProgress());

  final StorageService _storage;

  Future<void> updateSettings(GameSettings settings) async {
    state = state.copyWith(settings: settings);
    await _storage.saveProgress(state);
  }

  Future<List<String>> recordMatchStats({
    required GameMode mode,
    required int score,
    required int bricksDestroyed,
    required int bombsTriggered,
    required int maxCombo,
    required int maxBalls,
    int? completedLevel,
    int? earnedStars,
    int? endlessWave,
  }) async {
    final newHighScore = score > state.highScore ? score : state.highScore;
    var newEndlessScore = state.endlessBestScore;
    var newEndlessWave = state.endlessBestWave;
    var newMaxUnlocked = state.maxUnlockedLevel;
    final newStars = Map<int, int>.from(state.levelStars);
    final newLevelScores = Map<int, int>.from(state.levelBestScores);

    if (mode == GameMode.endless) {
      if (score > newEndlessScore) newEndlessScore = score;
      if (endlessWave != null && endlessWave > newEndlessWave) {
        newEndlessWave = endlessWave;
      }
    } else if (completedLevel != null) {
      final prevStars = newStars[completedLevel] ?? 0;
      if (earnedStars != null && earnedStars > prevStars) {
        newStars[completedLevel] = earnedStars;
      }
      final prevBest = newLevelScores[completedLevel] ?? 0;
      if (score > prevBest) {
        newLevelScores[completedLevel] = score;
      }
      if (earnedStars != null && earnedStars > 0) {
        final unlockCandidate =
            (completedLevel + 1).clamp(1, LevelBlueprints.totalLevels);
        if (unlockCandidate > newMaxUnlocked) {
          newMaxUnlocked = unlockCandidate;
        }
      }
    }

    var updated = state.copyWith(
      highScore: newHighScore,
      endlessBestScore: newEndlessScore,
      endlessBestWave: newEndlessWave,
      maxUnlockedLevel: newMaxUnlocked,
      levelStars: newStars,
      levelBestScores: newLevelScores,
      totalBricksDestroyed: state.totalBricksDestroyed + bricksDestroyed,
      totalBombsTriggered: state.totalBombsTriggered + bombsTriggered,
      maxComboAchieved:
          maxCombo > state.maxComboAchieved ? maxCombo : state.maxComboAchieved,
      maxBallsOwned:
          maxBalls > state.maxBallsOwned ? maxBalls : state.maxBallsOwned,
    );

    final newlyUnlocked = <String>[];
    final achievements = Set<String>.from(updated.unlockedAchievements);
    for (final def in AchievementCatalog.all) {
      if (!achievements.contains(def.id) &&
          AchievementCatalog.progressFor(def, updated) >= def.target) {
        achievements.add(def.id);
        newlyUnlocked.add(def.title);
      }
    }

    updated = updated.copyWith(unlockedAchievements: achievements);
    state = updated;
    await _storage.saveProgress(state);
    return newlyUnlocked;
  }

  Future<void> resetAllProgress() async {
    await _storage.resetProgress();
    state = _storage.loadProgress();
  }
}

final progressProvider =
    StateNotifierProvider<ProgressNotifier, PlayerProgress>((ref) {
  return ProgressNotifier(ref.watch(storageServiceProvider));
});
