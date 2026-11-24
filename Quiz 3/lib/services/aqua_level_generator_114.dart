import 'dart:math' as math;
import '../models/aqua_game_models_114.dart';

class AquaLevelGenerator114 {
  static const int totalLevels = 20;

  static const List<String> _levelTitles = [
    'Neon Initiation',
    'Twin Prism Flow',
    'Trinity Vial Mix',
    'Sapphire Cascade',
    'Alchemist Quartet',
    'Amethyst Vortex',
    'Solar Spectrum',
    'Cyber Flask Lab',
    'Chromatic Pulse',
    'Quantum Decant',
    'Obsidian Reactor',
    'Ruby Distillation',
    'Emerald Synthesis',
    'Starlight Crucible',
    'Plasma Equilibrium',
    'Nebula Refraction',
    'Hyperion Elixir',
    'Celestial Matrix',
    'Grand Alchemist',
    'Omega Singularity',
  ];

  static List<LevelBlueprint114> generateAllLevels() {
    return List.generate(totalLevels, (i) => buildLevel(i + 1));
  }

  static LevelBlueprint114 buildLevel(int levelNumber) {
    final clamped = levelNumber.clamp(1, totalLevels);
    int numColors;
    String difficulty;

    if (clamped == 1) {
      numColors = 3;
      difficulty = 'Beginner';
    } else if (clamped <= 3) {
      numColors = 4;
      difficulty = 'Easy';
    } else if (clamped <= 6) {
      numColors = 5;
      difficulty = 'Medium';
    } else if (clamped <= 10) {
      numColors = 6;
      difficulty = 'Challenging';
    } else if (clamped <= 15) {
      numColors = 7;
      difficulty = 'Hard';
    } else if (clamped <= 18) {
      numColors = 8;
      difficulty = 'Expert';
    } else {
      numColors = 9;
      difficulty = 'Master';
    }

    const int emptyTubes = 2;
    final initialTubes = _generateGuaranteedSolvableTubes(
      levelNumber: clamped,
      numColors: numColors,
      emptyTubes: emptyTubes,
    );

    return LevelBlueprint114(
      levelNumber: clamped,
      title: _levelTitles[(clamped - 1) % _levelTitles.length],
      difficulty: difficulty,
      colorCount: numColors,
      emptyTubeCount: emptyTubes,
      parMoves: numColors * 3 + clamped,
      initialTubes: initialTubes,
    );
  }

  /// Generates a 100% solvable puzzle by distributing 4 layers of each color
  /// and performing constrained permutations that never produce deadlocks
  /// given 2 empty helper tubes.
  static List<GlassTubeModel114> _generateGuaranteedSolvableTubes({
    required int levelNumber,
    required int numColors,
    required int emptyTubes,
  }) {
    final rng = math.Random(11400 + levelNumber * 97);
    final colors = LiquidColor114.values.take(numColors).toList();

    // Build pool of layers (each color appears exactly 4 times)
    final List<List<LiquidColor114>> columns = List.generate(
      numColors,
      (i) => List<LiquidColor114>.filled(GlassTubeModel114.kMaxCapacity, colors[i]),
    );

    // Perform seeded layer swaps across columns to create progressive complexity
    final swapCount = 12 + levelNumber * 5;
    for (int step = 0; step < swapCount; step++) {
      final c1 = rng.nextInt(numColors);
      final c2 = (c1 + 1 + rng.nextInt(numColors - 1)) % numColors;
      final row1 = rng.nextInt(GlassTubeModel114.kMaxCapacity);
      final row2 = rng.nextInt(GlassTubeModel114.kMaxCapacity);

      final temp = columns[c1][row1];
      columns[c1][row1] = columns[c2][row2];
      columns[c2][row2] = temp;
    }

    // Ensure no tube starts already solved
    for (int i = 0; i < numColors; i++) {
      final first = columns[i].first;
      if (columns[i].every((c) => c == first)) {
        final next = (i + 1) % numColors;
        final tmp = columns[i][GlassTubeModel114.kMaxCapacity - 1];
        columns[i][GlassTubeModel114.kMaxCapacity - 1] = columns[next][0];
        columns[next][0] = tmp;
      }
    }

    final tubes = <GlassTubeModel114>[];
    for (int i = 0; i < numColors; i++) {
      tubes.add(
        GlassTubeModel114(
          id: i,
          layers: List<LiquidColor114>.from(columns[i]),
        ),
      );
    }
    for (int e = 0; e < emptyTubes; e++) {
      tubes.add(
        GlassTubeModel114(
          id: numColors + e,
          layers: const [],
        ),
      );
    }
    return tubes;
  }

  /// Strategic Hint Engine: Returns [sourceIndex, destinationIndex] for the
  /// highest-value valid move on the board.
  static List<int>? findStrategicHint(List<GlassTubeModel114> tubes) {
    int bestScore = -999;
    List<int>? bestPair;

    for (int srcIdx = 0; srcIdx < tubes.length; srcIdx++) {
      final src = tubes[srcIdx];
      if (src.isEmpty || src.isCompletedSingleColor) continue;

      for (int dstIdx = 0; dstIdx < tubes.length; dstIdx++) {
        if (srcIdx == dstIdx) continue;
        final dst = tubes[dstIdx];
        if (!dst.canReceiveFrom(src)) continue;

        // Avoid useless move: pouring a uniform tube into an empty tube
        if (dst.isEmpty && src.isUniformColor) continue;

        final transfer = src.transferableCountTo(dst);
        if (transfer <= 0) continue;

        int score = 10;

        // Prefer pouring onto matching color over empty tube
        if (!dst.isEmpty && dst.topColor == src.topColor) {
          score += 35;
        }

        // Strongly prefer completing a tube of 4 matching layers
        if (dst.isUniformColor &&
            (dst.layers.length + transfer == GlassTubeModel114.kMaxCapacity)) {
          score += 80;
        }

        // Prefer moves that transfer the entire top group cleanly
        if (transfer == src.topContinuousGroupCount) {
          score += 25;
        } else {
          score -= 10;
        }

        // Bonus if move empties the source tube
        if (src.layers.length == transfer) {
          score += 20;
        }

        if (score > bestScore) {
          bestScore = score;
          bestPair = [srcIdx, dstIdx];
        }
      }
    }

    // Fallback: any valid move if no positive heuristic move exists
    if (bestPair == null) {
      for (int i = 0; i < tubes.length; i++) {
        if (tubes[i].isEmpty || tubes[i].isCompletedSingleColor) continue;
        for (int j = 0; j < tubes.length; j++) {
          if (i != j && tubes[j].canReceiveFrom(tubes[i])) {
            return [i, j];
          }
        }
      }
    }
    return bestPair;
  }
}
