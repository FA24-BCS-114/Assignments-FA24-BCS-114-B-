import 'package:flutter/material.dart';

enum LiquidColor114 {
  rubyRed,
  sapphireBlue,
  emeraldGreen,
  solarYellow,
  amethystPurple,
  tangerineOrange,
  magentaPink,
  cyanFrost,
  limeGlow,
}

extension LiquidColor114X on LiquidColor114 {
  String get label {
    switch (this) {
      case LiquidColor114.rubyRed:
        return 'Ruby Red';
      case LiquidColor114.sapphireBlue:
        return 'Sapphire Blue';
      case LiquidColor114.emeraldGreen:
        return 'Emerald Green';
      case LiquidColor114.solarYellow:
        return 'Solar Yellow';
      case LiquidColor114.amethystPurple:
        return 'Amethyst Purple';
      case LiquidColor114.tangerineOrange:
        return 'Tangerine Orange';
      case LiquidColor114.magentaPink:
        return 'Magenta Pink';
      case LiquidColor114.cyanFrost:
        return 'Cyan Frost';
      case LiquidColor114.limeGlow:
        return 'Lime Glow';
    }
  }

  Color get primaryColor {
    switch (this) {
      case LiquidColor114.rubyRed:
        return const Color(0xFFEF4444);
      case LiquidColor114.sapphireBlue:
        return const Color(0xFF2563EB);
      case LiquidColor114.emeraldGreen:
        return const Color(0xFF10B981);
      case LiquidColor114.solarYellow:
        return const Color(0xFFFACC15);
      case LiquidColor114.amethystPurple:
        return const Color(0xFF9333EA);
      case LiquidColor114.tangerineOrange:
        return const Color(0xFFF97316);
      case LiquidColor114.magentaPink:
        return const Color(0xFFEC4899);
      case LiquidColor114.cyanFrost:
        return const Color(0xFF06B6D4);
      case LiquidColor114.limeGlow:
        return const Color(0xFF84CC16);
    }
  }

  Color get highlightColor {
    switch (this) {
      case LiquidColor114.rubyRed:
        return const Color(0xFFFCA5A5);
      case LiquidColor114.sapphireBlue:
        return const Color(0xFF93C5FD);
      case LiquidColor114.emeraldGreen:
        return const Color(0xFF6EE7B7);
      case LiquidColor114.solarYellow:
        return const Color(0xFFFEF08A);
      case LiquidColor114.amethystPurple:
        return const Color(0xFFD8B4FE);
      case LiquidColor114.tangerineOrange:
        return const Color(0xFFFDBA74);
      case LiquidColor114.magentaPink:
        return const Color(0xFFF9A8D4);
      case LiquidColor114.cyanFrost:
        return const Color(0xFF67E8F9);
      case LiquidColor114.limeGlow:
        return const Color(0xFFBEF264);
    }
  }

  Color get deepColor {
    switch (this) {
      case LiquidColor114.rubyRed:
        return const Color(0xFFB91C1C);
      case LiquidColor114.sapphireBlue:
        return const Color(0xFF1D4ED8);
      case LiquidColor114.emeraldGreen:
        return const Color(0xFF047857);
      case LiquidColor114.solarYellow:
        return const Color(0xFFCA8A04);
      case LiquidColor114.amethystPurple:
        return const Color(0xFF6B21A8);
      case LiquidColor114.tangerineOrange:
        return const Color(0xFFC2410C);
      case LiquidColor114.magentaPink:
        return const Color(0xFFBE185D);
      case LiquidColor114.cyanFrost:
        return const Color(0xFF0E7490);
      case LiquidColor114.limeGlow:
        return const Color(0xFF4D7C0F);
    }
  }
}

class GlassTubeModel114 {
  static const int kMaxCapacity = 4;

  final int id;
  final List<LiquidColor114> layers; // index 0 = bottom, last = top
  final int maxCapacity;

  const GlassTubeModel114({
    required this.id,
    required this.layers,
    this.maxCapacity = kMaxCapacity,
  });

  bool get isEmpty => layers.isEmpty;
  bool get isFull => layers.length >= maxCapacity;
  int get emptySpace => maxCapacity - layers.length;

  LiquidColor114? get topColor => layers.isEmpty ? null : layers.last;

  int get topContinuousGroupCount {
    if (layers.isEmpty) return 0;
    final top = layers.last;
    int count = 0;
    for (int i = layers.length - 1; i >= 0; i--) {
      if (layers[i] == top) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  bool get isCompletedSingleColor {
    if (layers.length != maxCapacity) return false;
    final first = layers.first;
    return layers.every((c) => c == first);
  }

  bool get isUniformColor {
    if (layers.isEmpty) return true;
    final first = layers.first;
    return layers.every((c) => c == first);
  }

  bool canReceiveFrom(GlassTubeModel114 source) {
    if (id == source.id) return false;
    if (source.isEmpty) return false;
    if (isFull) return false;
    if (isEmpty) return true;
    return topColor == source.topColor;
  }

  int transferableCountTo(GlassTubeModel114 destination) {
    if (!destination.canReceiveFrom(this)) return 0;
    final group = topContinuousGroupCount;
    final space = destination.emptySpace;
    return group < space ? group : space;
  }

  GlassTubeModel114 copyWith({List<LiquidColor114>? layers}) {
    return GlassTubeModel114(
      id: id,
      layers: layers ?? List<LiquidColor114>.from(this.layers),
      maxCapacity: maxCapacity,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'layers': layers.map((e) => e.index).toList(),
      };

  factory GlassTubeModel114.fromJson(Map<String, dynamic> json) {
    final rawLayers = (json['layers'] as List<dynamic>? ?? [])
        .map((e) => LiquidColor114.values[(e as num).toInt()])
        .toList();
    return GlassTubeModel114(
      id: (json['id'] as num?)?.toInt() ?? 0,
      layers: rawLayers,
    );
  }
}

class PourMoveRecord114 {
  final int fromIndex;
  final int toIndex;
  final LiquidColor114 color;
  final int count;

  const PourMoveRecord114({
    required this.fromIndex,
    required this.toIndex,
    required this.color,
    required this.count,
  });
}

class LevelBlueprint114 {
  final int levelNumber;
  final String title;
  final String difficulty;
  final int colorCount;
  final int emptyTubeCount;
  final int parMoves;
  final List<GlassTubeModel114> initialTubes;

  const LevelBlueprint114({
    required this.levelNumber,
    required this.title,
    required this.difficulty,
    required this.colorCount,
    required this.emptyTubeCount,
    required this.parMoves,
    required this.initialTubes,
  });
}

class AchievementBadge114 {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color accent;
  final bool unlocked;
  final String progressLabel;

  const AchievementBadge114({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
    required this.unlocked,
    required this.progressLabel,
  });
}
