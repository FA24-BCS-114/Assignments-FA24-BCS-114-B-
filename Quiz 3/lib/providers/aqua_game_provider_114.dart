import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/aqua_game_models_114.dart';
import '../services/aqua_level_generator_114.dart';
import '../services/aqua_sound_storage_114.dart';

class AquaGameState114 {
  final int currentLevel;
  final int maxUnlockedLevel;
  final Set<int> completedLevels;
  final Map<int, int> bestMovesByLevel;
  final Map<int, int> starsByLevel;
  final List<GlassTubeModel114> tubes;
  final List<PourMoveRecord114> moveHistory;
  final int moveCount;
  final int? selectedTubeIndex;
  final int? invalidShakeTubeIndex;
  final List<int>? activeHintPair;
  final bool isPouring;
  final int? pouringFromIndex;
  final int? pouringToIndex;
  final LiquidColor114? pouringColor;
  final int pouringLayerCount;
  final bool isPaused;
  final bool isLevelWon;
  final int lastAwardedStars;
  final int extraTubesUsed;
  final bool bgmEnabled;
  final bool sfxEnabled;
  final bool vibrationEnabled;
  final int totalPours;
  final int totalHintsUsed;
  final String statusBanner;

  const AquaGameState114({
    required this.currentLevel,
    required this.maxUnlockedLevel,
    required this.completedLevels,
    required this.bestMovesByLevel,
    required this.starsByLevel,
    required this.tubes,
    required this.moveHistory,
    required this.moveCount,
    required this.selectedTubeIndex,
    required this.invalidShakeTubeIndex,
    required this.activeHintPair,
    required this.isPouring,
    required this.pouringFromIndex,
    required this.pouringToIndex,
    required this.pouringColor,
    required this.pouringLayerCount,
    required this.isPaused,
    required this.isLevelWon,
    required this.lastAwardedStars,
    required this.extraTubesUsed,
    required this.bgmEnabled,
    required this.sfxEnabled,
    required this.vibrationEnabled,
    required this.totalPours,
    required this.totalHintsUsed,
    required this.statusBanner,
  });

  LevelBlueprint114 get blueprint =>
      AquaLevelGenerator114.buildLevel(currentLevel);

  int get totalEarnedStars =>
      starsByLevel.values.fold(0, (sum, item) => sum + item);

  int get completedTubesCount =>
      tubes.where((t) => t.isCompletedSingleColor).length;

  List<AchievementBadge114> get achievements {
    final stars = totalEarnedStars;
    final doneCount = completedLevels.length;
    return [
      AchievementBadge114(
        id: 'first_decant',
        title: 'Novice Alchemist',
        description: 'Complete your first color water sort puzzle.',
        icon: Icons.science_rounded,
        accent: const Color(0xFF22D3EE),
        unlocked: doneCount >= 1,
        progressLabel: '${doneCount.clamp(0, 1)} / 1 Level',
      ),
      AchievementBadge114(
        id: 'five_levels',
        title: 'Prism Harmonizer',
        description: 'Solve 5 distinct elixir sorting levels.',
        icon: Icons.auto_awesome_rounded,
        accent: const Color(0xFFA855F7),
        unlocked: doneCount >= 5,
        progressLabel: '${doneCount.clamp(0, 5)} / 5 Levels',
      ),
      AchievementBadge114(
        id: 'ten_stars',
        title: 'Starlight Collector',
        description: 'Earn at least 10 total performance stars.',
        icon: Icons.stars_rounded,
        accent: const Color(0xFFFACC15),
        unlocked: stars >= 10,
        progressLabel: '${stars.clamp(0, 10)} / 10 Stars',
      ),
      AchievementBadge114(
        id: 'twenty_pours',
        title: 'Fluid Dynamics Master',
        description: 'Execute 25 successful liquid transfers.',
        icon: Icons.water_drop_rounded,
        accent: const Color(0xFF3B82F6),
        unlocked: totalPours >= 25,
        progressLabel: '${totalPours.clamp(0, 25)} / 25 Pours',
      ),
      AchievementBadge114(
        id: 'ten_levels',
        title: 'Quantum Decanter',
        description: 'Conquer 10 progressive puzzle levels.',
        icon: Icons.workspace_premium_rounded,
        accent: const Color(0xFF10B981),
        unlocked: doneCount >= 10,
        progressLabel: '${doneCount.clamp(0, 10)} / 10 Levels',
      ),
      AchievementBadge114(
        id: 'grand_champion',
        title: 'Omega Alchemist 114',
        description: 'Unlock and complete all 20 laboratory levels.',
        icon: Icons.emoji_events_rounded,
        accent: const Color(0xFFF97316),
        unlocked: doneCount >= 20,
        progressLabel: '${doneCount.clamp(0, 20)} / 20 Levels',
      ),
    ];
  }

  AquaGameState114 copyWith({
    int? currentLevel,
    int? maxUnlockedLevel,
    Set<int>? completedLevels,
    Map<int, int>? bestMovesByLevel,
    Map<int, int>? starsByLevel,
    List<GlassTubeModel114>? tubes,
    List<PourMoveRecord114>? moveHistory,
    int? moveCount,
    int? selectedTubeIndex,
    bool clearSelected = false,
    int? invalidShakeTubeIndex,
    bool clearShake = false,
    List<int>? activeHintPair,
    bool clearHint = false,
    bool? isPouring,
    int? pouringFromIndex,
    int? pouringToIndex,
    LiquidColor114? pouringColor,
    int? pouringLayerCount,
    bool clearPouring = false,
    bool? isPaused,
    bool? isLevelWon,
    int? lastAwardedStars,
    int? extraTubesUsed,
    bool? bgmEnabled,
    bool? sfxEnabled,
    bool? vibrationEnabled,
    int? totalPours,
    int? totalHintsUsed,
    String? statusBanner,
  }) {
    return AquaGameState114(
      currentLevel: currentLevel ?? this.currentLevel,
      maxUnlockedLevel: maxUnlockedLevel ?? this.maxUnlockedLevel,
      completedLevels: completedLevels ?? this.completedLevels,
      bestMovesByLevel: bestMovesByLevel ?? this.bestMovesByLevel,
      starsByLevel: starsByLevel ?? this.starsByLevel,
      tubes: tubes ?? this.tubes,
      moveHistory: moveHistory ?? this.moveHistory,
      moveCount: moveCount ?? this.moveCount,
      selectedTubeIndex:
          clearSelected ? null : (selectedTubeIndex ?? this.selectedTubeIndex),
      invalidShakeTubeIndex: clearShake
          ? null
          : (invalidShakeTubeIndex ?? this.invalidShakeTubeIndex),
      activeHintPair:
          clearHint ? null : (activeHintPair ?? this.activeHintPair),
      isPouring: isPouring ?? this.isPouring,
      pouringFromIndex:
          clearPouring ? null : (pouringFromIndex ?? this.pouringFromIndex),
      pouringToIndex:
          clearPouring ? null : (pouringToIndex ?? this.pouringToIndex),
      pouringColor: clearPouring ? null : (pouringColor ?? this.pouringColor),
      pouringLayerCount:
          clearPouring ? 0 : (pouringLayerCount ?? this.pouringLayerCount),
      isPaused: isPaused ?? this.isPaused,
      isLevelWon: isLevelWon ?? this.isLevelWon,
      lastAwardedStars: lastAwardedStars ?? this.lastAwardedStars,
      extraTubesUsed: extraTubesUsed ?? this.extraTubesUsed,
      bgmEnabled: bgmEnabled ?? this.bgmEnabled,
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      totalPours: totalPours ?? this.totalPours,
      totalHintsUsed: totalHintsUsed ?? this.totalHintsUsed,
      statusBanner: statusBanner ?? this.statusBanner,
    );
  }
}

class AquaGameNotifier114 extends StateNotifier<AquaGameState114> {
  final AquaLocalStorage114 _storage = AquaLocalStorage114();
  final AquaSoundEngine114 soundEngine = AquaSoundEngine114();

  AquaGameNotifier114({int initialLevel = 1, bool startWonPreview = false})
      : super(_initialState(initialLevel, startWonPreview)) {
    _hydrateFromStorage(startWonPreview: startWonPreview);
  }

  static AquaGameState114 _initialState(int level, bool startWonPreview) {
    final bp = AquaLevelGenerator114.buildLevel(level);
    return AquaGameState114(
      currentLevel: level,
      maxUnlockedLevel: 3,
      completedLevels: const {1, 2},
      bestMovesByLevel: const {1: 5, 2: 7},
      starsByLevel: const {1: 3, 2: 3},
      tubes: bp.initialTubes.map((t) => t.copyWith()).toList(),
      moveHistory: const [],
      moveCount: startWonPreview ? bp.parMoves : 0,
      selectedTubeIndex: null,
      invalidShakeTubeIndex: null,
      activeHintPair: null,
      isPouring: false,
      pouringFromIndex: null,
      pouringToIndex: null,
      pouringColor: null,
      pouringLayerCount: 0,
      isPaused: false,
      isLevelWon: startWonPreview,
      lastAwardedStars: 3,
      extraTubesUsed: 0,
      bgmEnabled: true,
      sfxEnabled: true,
      vibrationEnabled: true,
      totalPours: 12,
      totalHintsUsed: 1,
      statusBanner: 'Tap any source tube to lift its top color layer.',
    );
  }

  Future<void> _hydrateFromStorage({bool startWonPreview = false}) async {
    final snap = await _storage.loadProgress();
    soundEngine.bgmEnabled = snap.bgmEnabled;
    soundEngine.sfxEnabled = snap.sfxEnabled;
    soundEngine.vibrationEnabled = snap.vibrationEnabled;
    await soundEngine.syncBgmState(snap.bgmEnabled);

    final bp = AquaLevelGenerator114.buildLevel(snap.currentLevel);
    final restoredTubes = (snap.savedLevelTubes != null &&
            snap.savedLevelTubes!.length >= bp.initialTubes.length)
        ? snap.savedLevelTubes!
        : bp.initialTubes.map((t) => t.copyWith()).toList();

    state = state.copyWith(
      currentLevel: snap.currentLevel,
      maxUnlockedLevel: snap.maxUnlockedLevel,
      completedLevels: snap.completedLevels,
      bestMovesByLevel: snap.bestMovesByLevel,
      starsByLevel: snap.starsByLevel,
      tubes: restoredTubes,
      moveCount: startWonPreview ? bp.parMoves : snap.savedMoveCount,
      isLevelWon: startWonPreview,
      bgmEnabled: snap.bgmEnabled,
      sfxEnabled: snap.sfxEnabled,
      vibrationEnabled: snap.vibrationEnabled,
      totalPours: snap.totalPours,
      totalHintsUsed: snap.totalHintsUsed,
    );
  }

  Future<void> _persist() async {
    await _storage.saveProgress(
      currentLevel: state.currentLevel,
      maxUnlockedLevel: state.maxUnlockedLevel,
      completedLevels: state.completedLevels,
      bestMovesByLevel: state.bestMovesByLevel,
      starsByLevel: state.starsByLevel,
      currentTubes: state.tubes,
      currentMoves: state.moveCount,
      bgmEnabled: state.bgmEnabled,
      sfxEnabled: state.sfxEnabled,
      vibrationEnabled: state.vibrationEnabled,
      totalPours: state.totalPours,
      totalHintsUsed: state.totalHintsUsed,
    );
  }

  void loadLevel(int levelNumber) {
    soundEngine.playClick();
    final bp = AquaLevelGenerator114.buildLevel(levelNumber);
    state = state.copyWith(
      currentLevel: bp.levelNumber,
      tubes: bp.initialTubes.map((t) => t.copyWith()).toList(),
      moveHistory: const [],
      moveCount: 0,
      clearSelected: true,
      clearShake: true,
      clearHint: true,
      clearPouring: true,
      isPouring: false,
      isPaused: false,
      isLevelWon: false,
      extraTubesUsed: 0,
      statusBanner:
          'Level ${bp.levelNumber}: ${bp.title} (${bp.difficulty}) — Sort ${bp.colorCount} elixirs!',
    );
    _persist();
  }

  void restartCurrentLevel() {
    loadLevel(state.currentLevel);
  }

  Future<void> onTubeTapped(int index) async {
    if (state.isPouring || state.isPaused || state.isLevelWon) return;
    if (index < 0 || index >= state.tubes.length) return;

    final tappedTube = state.tubes[index];

    // Case 1: No tube currently selected
    if (state.selectedTubeIndex == null) {
      if (tappedTube.isEmpty) {
        soundEngine.playInvalidMove();
        state = state.copyWith(
          invalidShakeTubeIndex: index,
          statusBanner: 'Cannot select an empty glass tube as source!',
        );
        return;
      }
      if (tappedTube.isCompletedSingleColor) {
        soundEngine.playClick();
        state = state.copyWith(
          statusBanner: 'This tube is already sealed with a pure color!',
        );
        return;
      }
      soundEngine.playTubeSelect();
      state = state.copyWith(
        selectedTubeIndex: index,
        clearShake: true,
        clearHint: true,
        statusBanner:
            'Selected Tube #${index + 1} (${tappedTube.topColor?.label}). Tap destination tube.',
      );
      return;
    }

    final srcIdx = state.selectedTubeIndex!;

    // Case 2: Tapped the already-selected tube -> Deselect
    if (srcIdx == index) {
      soundEngine.playClick();
      state = state.copyWith(
        clearSelected: true,
        statusBanner: 'Tube deselected. Tap any tube to pick up liquid.',
      );
      return;
    }

    final srcTube = state.tubes[srcIdx];
    final dstTube = tappedTube;

    // Case 3: Check if pour is valid
    if (!dstTube.canReceiveFrom(srcTube)) {
      soundEngine.playInvalidMove();
      state = state.copyWith(
        invalidShakeTubeIndex: index,
        clearSelected: true,
        statusBanner: dstTube.isFull
            ? 'Invalid Move: Destination tube is already full!'
            : 'Invalid Move: Top liquid colors do not match!',
      );
      return;
    }

    final transferCount = srcTube.transferableCountTo(dstTube);
    final pourColor = srcTube.topColor!;

    // Start realistic tilt & liquid stream animation
    soundEngine.playLiquidPour();
    state = state.copyWith(
      isPouring: true,
      pouringFromIndex: srcIdx,
      pouringToIndex: index,
      pouringColor: pourColor,
      pouringLayerCount: transferCount,
      clearSelected: true,
      clearHint: true,
      clearShake: true,
      statusBanner:
          'Pouring $transferCount layer(s) of ${pourColor.label} into Tube #${index + 1}...',
    );

    await Future<void>.delayed(const Duration(milliseconds: 520));

    // Apply liquid transfer to state
    final updatedTubes = state.tubes.map((t) => t.copyWith()).toList();
    final newSrcLayers = List<LiquidColor114>.from(updatedTubes[srcIdx].layers);
    final newDstLayers = List<LiquidColor114>.from(updatedTubes[index].layers);

    for (int i = 0; i < transferCount; i++) {
      if (newSrcLayers.isNotEmpty) {
        newSrcLayers.removeLast();
        newDstLayers.add(pourColor);
      }
    }

    updatedTubes[srcIdx] = updatedTubes[srcIdx].copyWith(layers: newSrcLayers);
    updatedTubes[index] = updatedTubes[index].copyWith(layers: newDstLayers);

    final record = PourMoveRecord114(
      fromIndex: srcIdx,
      toIndex: index,
      color: pourColor,
      count: transferCount,
    );

    final newHistory = [...state.moveHistory, record];
    final newMoveCount = state.moveCount + 1;
    final newTotalPours = state.totalPours + 1;

    final isSolved = _checkAllTubesSolved(updatedTubes);

    if (isSolved) {
      soundEngine.playLevelVictory();
      final par = state.blueprint.parMoves;
      int stars = 3;
      if (newMoveCount > par + 6 || state.extraTubesUsed > 0) {
        stars = 2;
      }
      if (newMoveCount > par + 14) {
        stars = 1;
      }

      final newCompleted = {...state.completedLevels, state.currentLevel};
      final nextUnlocked = (state.currentLevel + 1)
          .clamp(state.maxUnlockedLevel, AquaLevelGenerator114.totalLevels);

      final newBest = Map<int, int>.from(state.bestMovesByLevel);
      final prevBest = newBest[state.currentLevel];
      if (prevBest == null || newMoveCount < prevBest) {
        newBest[state.currentLevel] = newMoveCount;
      }

      final newStars = Map<int, int>.from(state.starsByLevel);
      final prevStars = newStars[state.currentLevel] ?? 0;
      if (stars > prevStars) {
        newStars[state.currentLevel] = stars;
      }

      state = state.copyWith(
        tubes: updatedTubes,
        moveHistory: newHistory,
        moveCount: newMoveCount,
        totalPours: newTotalPours,
        isPouring: false,
        clearPouring: true,
        isLevelWon: true,
        lastAwardedStars: stars,
        completedLevels: newCompleted,
        maxUnlockedLevel: nextUnlocked,
        bestMovesByLevel: newBest,
        starsByLevel: newStars,
        statusBanner:
            'Excellent! Level ${state.currentLevel} Completed in $newMoveCount moves!',
      );
    } else {
      final sealedNow = updatedTubes[index].isCompletedSingleColor;
      state = state.copyWith(
        tubes: updatedTubes,
        moveHistory: newHistory,
        moveCount: newMoveCount,
        totalPours: newTotalPours,
        isPouring: false,
        clearPouring: true,
        statusBanner: sealedNow
            ? 'Tube #${index + 1} completely filled with ${pourColor.label}!'
            : 'Transferred ${pourColor.label} to Tube #${index + 1}.',
      );
    }

    _persist();
  }

  bool _checkAllTubesSolved(List<GlassTubeModel114> tubes) {
    for (final tube in tubes) {
      if (tube.isEmpty) continue;
      if (!tube.isCompletedSingleColor) return false;
    }
    return true;
  }

  void undoLastMove() {
    if (state.isPouring || state.moveHistory.isEmpty) {
      soundEngine.playInvalidMove();
      state = state.copyWith(
        statusBanner: 'No previous move available to undo.',
      );
      return;
    }
    soundEngine.playClick();
    final last = state.moveHistory.last;
    final updated = state.tubes.map((t) => t.copyWith()).toList();
    final srcLayers = List<LiquidColor114>.from(updated[last.fromIndex].layers);
    final dstLayers = List<LiquidColor114>.from(updated[last.toIndex].layers);

    for (int i = 0; i < last.count; i++) {
      if (dstLayers.isNotEmpty) {
        final c = dstLayers.removeLast();
        srcLayers.add(c);
      }
    }

    updated[last.fromIndex] =
        updated[last.fromIndex].copyWith(layers: srcLayers);
    updated[last.toIndex] = updated[last.toIndex].copyWith(layers: dstLayers);

    final remainingHistory =
        state.moveHistory.sublist(0, state.moveHistory.length - 1);

    state = state.copyWith(
      tubes: updated,
      moveHistory: remainingHistory,
      moveCount: (state.moveCount - 1).clamp(0, 9999),
      clearSelected: true,
      clearHint: true,
      clearShake: true,
      statusBanner:
          'Undid pour from Tube #${last.fromIndex + 1} → Tube #${last.toIndex + 1}.',
    );
    _persist();
  }

  void triggerStrategicHint() {
    if (state.isPouring || state.isLevelWon) return;
    final pair = AquaLevelGenerator114.findStrategicHint(state.tubes);
    if (pair == null) {
      soundEngine.playInvalidMove();
      state = state.copyWith(
        statusBanner:
            'No direct moves remaining — use Add Tube or Undo to free space!',
      );
      return;
    }
    soundEngine.playTubeSelect();
    state = state.copyWith(
      activeHintPair: pair,
      selectedTubeIndex: pair[0],
      totalHintsUsed: state.totalHintsUsed + 1,
      statusBanner:
          'Hint: Pour Tube #${pair[0] + 1} into Tube #${pair[1] + 1}!',
    );
    _persist();
  }

  void addHelperEmptyTube() {
    if (state.isPouring || state.isLevelWon) return;
    if (state.extraTubesUsed >= 2) {
      soundEngine.playInvalidMove();
      state = state.copyWith(
        statusBanner: 'Maximum of 2 extra helper tubes already added!',
      );
      return;
    }
    soundEngine.playTubeSelect();
    final updated = [
      ...state.tubes,
      GlassTubeModel114(id: state.tubes.length, layers: const []),
    ];
    state = state.copyWith(
      tubes: updated,
      extraTubesUsed: state.extraTubesUsed + 1,
      clearSelected: true,
      clearHint: true,
      statusBanner: 'Added an extra empty glass tube for temporary storage!',
    );
    _persist();
  }

  void setPaused(bool paused) {
    soundEngine.playClick();
    state = state.copyWith(isPaused: paused);
  }

  void toggleBgm(bool value) {
    soundEngine.syncBgmState(value);
    state = state.copyWith(bgmEnabled: value);
    _persist();
  }

  void toggleSfx(bool value) {
    soundEngine.sfxEnabled = value;
    soundEngine.playClick();
    state = state.copyWith(sfxEnabled: value);
    _persist();
  }

  void toggleVibration(bool value) {
    soundEngine.vibrationEnabled = value;
    soundEngine.playClick();
    state = state.copyWith(vibrationEnabled: value);
    _persist();
  }
}

final aquaGameProvider114 =
    StateNotifierProvider<AquaGameNotifier114, AquaGameState114>((ref) {
  return AquaGameNotifier114();
});
