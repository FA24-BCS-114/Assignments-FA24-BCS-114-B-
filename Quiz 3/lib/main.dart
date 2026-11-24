// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models/aqua_game_models_114.dart';
import 'providers/aqua_game_provider_114.dart';
import 'services/aqua_level_generator_114.dart';
import 'widgets/glass_tube_painter_114.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: AquaSortAlchemy114App()));
}

enum AquaViewMode114 {
  home,
  gameplay,
  levels,
  achievements,
  howToPlay,
  settings,
}

class AquaSortAlchemy114App extends StatelessWidget {
  final AquaViewMode114 initialView;
  final bool showWinOverlayOnStart;
  final bool showExitDialogOnStart;

  const AquaSortAlchemy114App({
    super.key,
    this.initialView = AquaViewMode114.home,
    this.showWinOverlayOnStart = false,
    this.showExitDialogOnStart = false,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AquaSort Alchemy 114 — Golden Temple Water Sort',
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF130E0A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFBBF24),
          secondary: Color(0xFFF97316),
          surface: Color(0xFF241A12),
        ),
      ),
      home: AquaRootCoordinator114(
        initialView: initialView,
        showWinOverlayOnStart: showWinOverlayOnStart,
        showExitDialogOnStart: showExitDialogOnStart,
      ),
    );
  }
}

class AquaRootCoordinator114 extends ConsumerStatefulWidget {
  final AquaViewMode114 initialView;
  final bool showWinOverlayOnStart;
  final bool showExitDialogOnStart;

  const AquaRootCoordinator114({
    super.key,
    this.initialView = AquaViewMode114.home,
    this.showWinOverlayOnStart = false,
    this.showExitDialogOnStart = false,
  });

  @override
  ConsumerState<AquaRootCoordinator114> createState() =>
      _AquaRootCoordinator114State();
}

class _AquaRootCoordinator114State extends ConsumerState<AquaRootCoordinator114>
    with TickerProviderStateMixin {
  late AquaViewMode114 _viewMode;
  late AnimationController _loopController;
  late AnimationController _pourFlightController;
  bool _forceWinPreview = false;
  bool _wasPouring = false;

  @override
  void initState() {
    super.initState();
    _viewMode = widget.initialView;
    _forceWinPreview = widget.showWinOverlayOnStart;
    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
    _pourFlightController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    if (widget.showExitDialogOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showExitConfirmationDialog();
      });
    }
  }

  @override
  void dispose() {
    _loopController.dispose();
    _pourFlightController.dispose();
    super.dispose();
  }

  void _navigateTo(AquaViewMode114 target) {
    ref.read(aquaGameProvider114.notifier).soundEngine.playClick();
    setState(() {
      _viewMode = target;
      if (target != AquaViewMode114.gameplay) {
        _forceWinPreview = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(aquaGameProvider114);
    if (gameState.isPouring && !_wasPouring) {
      _wasPouring = true;
      _pourFlightController.forward(from: 0.0);
    } else if (!gameState.isPouring && _wasPouring) {
      _wasPouring = false;
      _pourFlightController.reset();
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF16100B),
            Color(0xFF281C12),
            Color(0xFF1E150E),
            Color(0xFF100B08),
          ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: _buildCurrentView(gameState),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentView(AquaGameState114 state) {
    switch (_viewMode) {
      case AquaViewMode114.home:
        return _buildHomeScreen(state);
      case AquaViewMode114.gameplay:
        return _buildGameplayScreen(state);
      case AquaViewMode114.levels:
        return _buildLevelSelectionScreen(state);
      case AquaViewMode114.achievements:
        return _buildAchievementsScreen(state);
      case AquaViewMode114.howToPlay:
        return _buildHowToPlayScreen(state);
      case AquaViewMode114.settings:
        return _buildSettingsScreen(state);
    }
  }

  // ==================== 1. HOME SCREEN & MAIN MENU ====================

  Widget _buildHomeScreen(AquaGameState114 state) {
    final demoTubes = [
      const GlassTubeModel114(
        id: 101,
        layers: [
          LiquidColor114.rubyRed,
          LiquidColor114.sapphireBlue,
          LiquidColor114.emeraldGreen,
          LiquidColor114.solarYellow,
        ],
      ),
      const GlassTubeModel114(
        id: 102,
        layers: [
          LiquidColor114.solarYellow,
          LiquidColor114.solarYellow,
          LiquidColor114.solarYellow,
          LiquidColor114.solarYellow,
        ],
      ),
      const GlassTubeModel114(
        id: 103,
        layers: [
          LiquidColor114.tangerineOrange,
          LiquidColor114.amethystPurple,
          LiquidColor114.rubyRed,
        ],
      ),
    ];

    return SingleChildScrollView(
      key: const ValueKey('home_114'),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withOpacity(0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: const Color(0xFFFBBF24).withOpacity(0.6)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome_rounded,
                        size: 15, color: Color(0xFFFBBF24)),
                    SizedBox(width: 6),
                    Text(
                      'HARRY • FA24-BCS-114 • QUIZ 3',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFEF3C7),
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF34D399).withOpacity(0.16),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: const Color(0xFF34D399).withOpacity(0.55)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded,
                        size: 16, color: Color(0xFFFBBF24)),
                    const SizedBox(width: 4),
                    Text(
                      '${state.totalEarnedStars} Stars • Lvl ${state.currentLevel}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFEF3C7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [
                Color(0xFFFEF3C7),
                Color(0xFFFBBF24),
                Color(0xFFF97316),
              ],
            ).createShader(bounds),
            child: const Text(
              'AQUASORT ALCHEMY',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.8,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'GOLDEN OBSIDIAN TEMPLE • COLOR WATER SORT PUZZLE',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFFD6C3B3),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 18),
          AnimatedBuilder(
            animation: _loopController,
            builder: (context, _) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF2D1F14),
                      Color(0xFF1D140E),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: const Color(0xFFFBBF24).withOpacity(0.45),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF59E0B).withOpacity(0.18),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(demoTubes.length, (i) {
                        return SizedBox(
                          width: 60,
                          height: 138,
                          child: CustomPaint(
                            painter: CrystalGlassTubePainter114(
                              tube: demoTubes[i],
                              isSelected: i == 0,
                              isHintHighlighted: false,
                              isPouringActive: true,
                              wavePhase: _loopController.value,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 6,
                      width: 240,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF78350F),
                            Color(0xFFF59E0B),
                            Color(0xFF78350F),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          _buildMenuGradientButton(
            title: 'PLAY GAME (LEVEL ${state.currentLevel})',
            subtitle:
                'Enter ${state.blueprint.title} • ${state.blueprint.difficulty} Tier',
            icon: Icons.play_arrow_rounded,
            colors: const [Color(0xFFF59E0B), Color(0xFFEA580C)],
            onTap: () => _navigateTo(AquaViewMode114.gameplay),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: _buildCompactMenuTile(
                  title: 'Level Selection',
                  subtitle: '${state.completedLevels.length}/20 Solved',
                  icon: Icons.grid_view_rounded,
                  accent: const Color(0xFFFBBF24),
                  onTap: () => _navigateTo(AquaViewMode114.levels),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: _buildCompactMenuTile(
                  title: 'Achievements',
                  subtitle: '${state.totalEarnedStars} Stars Earned',
                  icon: Icons.emoji_events_rounded,
                  accent: const Color(0xFF34D399),
                  onTap: () => _navigateTo(AquaViewMode114.achievements),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: _buildCompactMenuTile(
                  title: 'How to Play',
                  subtitle: 'Sorting Rules & Tips',
                  icon: Icons.menu_book_rounded,
                  accent: const Color(0xFFF97316),
                  onTap: () => _navigateTo(AquaViewMode114.howToPlay),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: _buildCompactMenuTile(
                  title: 'Settings',
                  subtitle: 'Music, SFX & Vibrate',
                  icon: Icons.tune_rounded,
                  accent: const Color(0xFFFB7185),
                  onTap: () => _navigateTo(AquaViewMode114.settings),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _showExitConfirmationDialog,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFFB7185),
                side: BorderSide(
                    color: const Color(0xFFFB7185).withOpacity(0.55)),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.exit_to_app_rounded, size: 19),
              label: const Text(
                'EXIT TEMPLE',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGradientButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: colors.first.withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.22),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFFFEF3C7), size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactMenuTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF261B12).withOpacity(0.95),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent.withOpacity(0.45), width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: accent.withOpacity(0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accent, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFEF3C7),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFD6C3B3),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 2. GAMEPLAY SCREEN WITH TRUE FLIGHT-AND-POUR ENGINE ====================

  Widget _buildGameplayScreen(AquaGameState114 state) {
    final notifier = ref.read(aquaGameProvider114.notifier);
    final bp = state.blueprint;
    final bestMoves = state.bestMovesByLevel[state.currentLevel];
    final showWin = state.isLevelWon || _forceWinPreview;

    return Stack(
      key: const ValueKey('gameplay_114'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            children: [
              // Top Gameplay HUD
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF261B12).withOpacity(0.95),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: const Color(0xFFFBBF24).withOpacity(0.45)),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Home Menu',
                      onPressed: () => _navigateTo(AquaViewMode114.home),
                      icon: const Icon(Icons.home_rounded,
                          color: Color(0xFFFBBF24)),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            'LEVEL ${state.currentLevel} • ${bp.title.toUpperCase()}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFFEF3C7),
                              letterSpacing: 0.7,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildHudBadge(
                                'MOVES: ${state.moveCount}',
                                const Color(0xFFFBBF24),
                              ),
                              const SizedBox(width: 6),
                              _buildHudBadge(
                                bestMoves != null
                                    ? 'BEST: $bestMoves'
                                    : 'PAR: ${bp.parMoves}',
                                const Color(0xFF34D399),
                              ),
                              const SizedBox(width: 6),
                              _buildHudBadge(
                                bp.difficulty.toUpperCase(),
                                const Color(0xFFF97316),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Pause Game',
                      onPressed: () => _showPauseModal(context),
                      icon: const Icon(Icons.pause_circle_filled_rounded,
                          color: Color(0xFFFBBF24), size: 28),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (state.isPouring && state.pouringColor != null)
                PouringStreamBanner114(
                  color: state.pouringColor!,
                  fromTubeNumber: (state.pouringFromIndex ?? 0) + 1,
                  toTubeNumber: (state.pouringToIndex ?? 0) + 1,
                  layerCount: state.pouringLayerCount,
                )
              else
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F160F),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: const Color(0xFFFBBF24).withOpacity(0.28)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.auto_fix_high_rounded,
                          size: 16, color: Color(0xFFFBBF24)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.statusBanner,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFFEF3C7),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              // Main 2-Row Alchemical Decanter Flight & Pouring Arena
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return AnimatedBuilder(
                      animation: Listenable.merge([
                        _loopController,
                        _pourFlightController,
                      ]),
                      builder: (context, _) {
                        return _buildInteractivePouringBoard(
                          state,
                          notifier,
                          constraints.biggest,
                        );
                      },
                    );
                  },
                ),
              ),
              // Bottom Functional Game Controls Dock (Undo, Restart, Hint, Add Tube)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF261B12).withOpacity(0.95),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                      color: const Color(0xFFFBBF24).withOpacity(0.45)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildControlButton(
                      label: 'Undo (${state.moveHistory.length})',
                      icon: Icons.undo_rounded,
                      color: const Color(0xFFFBBF24),
                      onTap: notifier.undoLastMove,
                    ),
                    _buildControlButton(
                      label: 'Restart',
                      icon: Icons.refresh_rounded,
                      color: const Color(0xFFF97316),
                      onTap: notifier.restartCurrentLevel,
                    ),
                    _buildControlButton(
                      label: 'Hint',
                      icon: Icons.lightbulb_rounded,
                      color: const Color(0xFF34D399),
                      onTap: notifier.triggerStrategicHint,
                    ),
                    _buildControlButton(
                      label: 'Add Tube (${2 - state.extraTubesUsed})',
                      icon: Icons.add_circle_outline_rounded,
                      color: const Color(0xFF38BDF8),
                      onTap: notifier.addHelperEmptyTube,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showWin) _buildVictoryOverlay(state),
      ],
    );
  }

  Widget _buildInteractivePouringBoard(
    AquaGameState114 state,
    AquaGameNotifier114 notifier,
    Size arenaSize,
  ) {
    final count = state.tubes.length;
    final topRowCount = count <= 5 ? count : (count + 1) ~/ 2;
    final bottomRowCount = count - topRowCount;

    const itemW = 74.0;
    const itemH = 204.0;

    final row1Y = bottomRowCount == 0
        ? (arenaSize.height - itemH) / 2
        : (arenaSize.height * 0.25 - itemH / 2).clamp(4.0, arenaSize.height);
    final row2Y =
        (arenaSize.height * 0.73 - itemH / 2).clamp(row1Y + 185.0, arenaSize.height);

    Offset slotPosition(int index) {
      final isTop = index < topRowCount;
      final rowTotal = isTop ? topRowCount : bottomRowCount;
      final col = isTop ? index : (index - topRowCount);
      final spacing =
          ((arenaSize.width - rowTotal * itemW) / (rowTotal + 1)).clamp(6.0, 26.0);
      final totalRowW = rowTotal * itemW + (rowTotal - 1) * spacing;
      final startX = (arenaSize.width - totalRowW) / 2;
      final x = startX + col * (itemW + spacing);
      final y = isTop ? row1Y : row2Y;
      return Offset(x, y);
    }

    final animT = _pourFlightController.value;
    double flightBlend = 0.0;
    double streamFrac = 0.0;
    bool streamVisible = false;

    if (state.isPouring) {
      if (animT < 0.24) {
        flightBlend = Curves.easeOutCubic.transform(animT / 0.24);
      } else if (animT <= 0.82) {
        flightBlend = 1.0;
        streamVisible = true;
        streamFrac = ((animT - 0.24) / 0.58).clamp(0.0, 1.0);
      } else {
        flightBlend =
            1.0 - Curves.easeInOutCubic.transform((animT - 0.82) / 0.18);
      }
    }

    final children = <Widget>[];

    // Brass shelf planks under top and bottom rows
    children.add(
      Positioned(
        left: 24,
        right: 24,
        top: row1Y + 180,
        child: Container(
          height: 6,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Colors.transparent,
                Color(0xFF92400E),
                Color(0xFFF59E0B),
                Color(0xFF92400E),
                Colors.transparent,
              ],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
    if (bottomRowCount > 0) {
      children.add(
        Positioned(
          left: 24,
          right: 24,
          top: row2Y + 180,
          child: Container(
            height: 6,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Colors.transparent,
                  Color(0xFF92400E),
                  Color(0xFFF59E0B),
                  Color(0xFF92400E),
                  Colors.transparent,
                ],
              ),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      );
    }

    Offset? spoutPoint;
    Offset? targetPoint;

    // Render all non-pouring-source tubes first, then the flying pouring source tube on top!
    final indices = List<int>.generate(count, (i) => i);
    if (state.isPouring && state.pouringFromIndex != null) {
      indices.remove(state.pouringFromIndex);
      indices.add(state.pouringFromIndex!);
    }

    for (final tubeIdx in indices) {
      final tube = state.tubes[tubeIdx];
      final homePos = slotPosition(tubeIdx);
      Offset drawPos = homePos;
      double tilt = 0.0;
      double draining = 0.0;
      LiquidColor114? incomingColor;
      double incomingUnits = 0.0;

      final isPourSrc = state.isPouring && state.pouringFromIndex == tubeIdx;
      final isPourDst = state.isPouring && state.pouringToIndex == tubeIdx;

      if (isPourSrc && state.pouringToIndex != null) {
        final dstPos = slotPosition(state.pouringToIndex!);
        final pourFromLeft = homePos.dx <= dstPos.dx;
        final hoverOffset = Offset(
          dstPos.dx + (pourFromLeft ? -28.0 : 28.0),
          dstPos.dy - 54.0,
        );
        drawPos = Offset.lerp(homePos, hoverOffset, flightBlend)!;
        tilt = (pourFromLeft ? 1.05 : -1.05) * flightBlend;
        draining = streamFrac * state.pouringLayerCount;

        spoutPoint = Offset(
          dstPos.dx + itemW / 2,
          hoverOffset.dy + 34.0,
        );
        targetPoint = Offset(
          dstPos.dx + itemW / 2,
          dstPos.dy + 78.0,
        );
      } else if (isPourDst && state.pouringColor != null) {
        incomingColor = state.pouringColor;
        incomingUnits = streamFrac * state.pouringLayerCount;
      }

      final isSelected = state.selectedTubeIndex == tubeIdx;
      final isHintSrc =
          state.activeHintPair != null && state.activeHintPair![0] == tubeIdx;
      final isHintDst =
          state.activeHintPair != null && state.activeHintPair![1] == tubeIdx;
      final isShaking = state.invalidShakeTubeIndex == tubeIdx;

      children.add(
        Positioned(
          left: drawPos.dx,
          top: drawPos.dy,
          width: itemW,
          height: itemH,
          child: Center(
            child: CrystalGlassTubeWidget114(
              tube: tube,
              index: tubeIdx,
              isSelected: isSelected,
              isHintSource: isHintSrc,
              isHintDestination: isHintDst,
              isPouringSource: isPourSrc,
              isPouringDestination: isPourDst,
              isShaking: isShaking,
              tiltRadians: tilt,
              wavePhase: _loopController.value,
              drainingUnits: draining,
              incomingColor: incomingColor,
              incomingUnits: incomingUnits,
              onTap: () => notifier.onTubeTapped(tubeIdx),
            ),
          ),
        ),
      );
    }

    // Draw live flowing liquid stream from tilted source tube into destination tube!
    if (streamVisible &&
        spoutPoint != null &&
        targetPoint != null &&
        state.pouringColor != null) {
      children.add(
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: LivePourStreamOverlayPainter114(
                spoutPoint: spoutPoint,
                targetPoint: targetPoint,
                color: state.pouringColor!,
                wavePhase: _loopController.value,
              ),
            ),
          ),
        ),
      );
    }

    return Stack(clipBehavior: Clip.none, children: children);
  }

  Widget _buildHudBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.55)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withOpacity(0.18),
                shape: BoxShape.circle,
                border: Border.all(color: color.withOpacity(0.6)),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Color(0xFFFEF3C7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVictoryOverlay(AquaGameState114 state) {
    final notifier = ref.read(aquaGameProvider114.notifier);
    return Positioned.fill(
      child: Container(
        color: const Color(0xFF0E0906).withOpacity(0.9),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _loopController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: VictoryConfettiPainter114(
                      progress: _loopController.value,
                    ),
                  );
                },
              ),
            ),
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF332215), Color(0xFF1D130C)],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border:
                      Border.all(color: const Color(0xFFFBBF24), width: 2.0),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFBBF24).withOpacity(0.28),
                      blurRadius: 30,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'EXCELLENT! LEVEL COMPLETED!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFBBF24),
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Level ${state.currentLevel}: ${state.blueprint.title}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFFD6C3B3),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (i) {
                        final earned = i < state.lastAwardedStars;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Icon(
                            Icons.star_rounded,
                            size: 46,
                            color: earned
                                ? const Color(0xFFFBBF24)
                                : Colors.white24,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Total Moves Used: ${state.moveCount == 0 ? state.blueprint.parMoves : state.moveCount} • Par Target: ${state.blueprint.parMoves}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF34D399),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              setState(() => _forceWinPreview = false);
                              notifier.restartCurrentLevel();
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFFEF3C7),
                              side: const BorderSide(color: Colors.white38),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 13),
                            ),
                            icon: const Icon(Icons.replay_rounded, size: 18),
                            label: const Text('REPLAY'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              setState(() => _forceWinPreview = false);
                              final nextLvl = (state.currentLevel <
                                      AquaLevelGenerator114.totalLevels)
                                  ? state.currentLevel + 1
                                  : 1;
                              notifier.loadLevel(nextLvl);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF59E0B),
                              foregroundColor: const Color(0xFF140F0A),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 13),
                            ),
                            icon: const Icon(Icons.skip_next_rounded, size: 20),
                            label: const Text(
                              'NEXT LEVEL',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 3. LEVEL SELECTION SCREEN ====================

  Widget _buildLevelSelectionScreen(AquaGameState114 state) {
    final notifier = ref.read(aquaGameProvider114.notifier);
    final levels = AquaLevelGenerator114.generateAllLevels();

    return Padding(
      key: const ValueKey('levels_114'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSubScreenHeader(
            title: 'LEVEL SELECTION MATRIX',
            subtitle:
                '${state.completedLevels.length} Completed • ${state.maxUnlockedLevel} Unlocked • 20 Total Levels',
          ),
          const SizedBox(height: 14),
          Expanded(
            child: GridView.builder(
              itemCount: levels.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 11,
                crossAxisSpacing: 11,
                childAspectRatio: 0.88,
              ),
              itemBuilder: (context, idx) {
                final bp = levels[idx];
                final lvl = bp.levelNumber;
                final isCompleted = state.completedLevels.contains(lvl);
                final isUnlocked =
                    lvl <= state.maxUnlockedLevel || isCompleted;
                final stars = state.starsByLevel[lvl] ?? 0;
                final best = state.bestMovesByLevel[lvl];

                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: isUnlocked
                      ? () {
                          notifier.loadLevel(lvl);
                          _navigateTo(AquaViewMode114.gameplay);
                        }
                      : null,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? const Color(0xFF34D399).withOpacity(0.16)
                          : isUnlocked
                              ? const Color(0xFFF59E0B).withOpacity(0.18)
                              : Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isCompleted
                            ? const Color(0xFF34D399)
                            : isUnlocked
                                ? const Color(0xFFFBBF24)
                                : Colors.white12,
                        width: 1.4,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '#$lvl',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: isUnlocked
                                    ? const Color(0xFFFEF3C7)
                                    : Colors.white38,
                              ),
                            ),
                            Icon(
                              isCompleted
                                  ? Icons.check_circle_rounded
                                  : isUnlocked
                                      ? Icons.lock_open_rounded
                                      : Icons.lock_rounded,
                              size: 14,
                              color: isCompleted
                                  ? const Color(0xFF34D399)
                                  : isUnlocked
                                      ? const Color(0xFFFBBF24)
                                      : Colors.white30,
                            ),
                          ],
                        ),
                        Text(
                          '${bp.colorCount} Elixirs',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: isUnlocked
                                ? const Color(0xFFD6C3B3)
                                : Colors.white30,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(3, (s) {
                            return Icon(
                              Icons.star_rounded,
                              size: 13,
                              color: s < stars
                                  ? const Color(0xFFFBBF24)
                                  : Colors.white24,
                            );
                          }),
                        ),
                        Text(
                          best != null ? 'Best: $best' : bp.difficulty,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 9.5,
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 4. ACHIEVEMENTS SCREEN ====================

  Widget _buildAchievementsScreen(AquaGameState114 state) {
    final badges = state.achievements;
    return Padding(
      key: const ValueKey('achievements_114'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSubScreenHeader(
            title: 'ALCHEMIST ACHIEVEMENTS & REWARDS',
            subtitle:
                '${state.completedLevels.length} Levels Solved • ${state.totalEarnedStars} Stars • ${state.totalPours} Total Pours',
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView.separated(
              itemCount: badges.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final b = badges[idx];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF261B12).withOpacity(0.95),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: b.unlocked
                          ? const Color(0xFFFBBF24)
                          : Colors.white12,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: b.accent.withOpacity(0.18),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(b.icon, color: b.accent, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              b.title,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFFEF3C7),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              b.description,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFD6C3B3),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: (b.unlocked
                                  ? const Color(0xFF34D399)
                                  : Colors.white)
                              .withOpacity(0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          b.unlocked ? 'UNLOCKED' : b.progressLabel,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            color: b.unlocked
                                ? const Color(0xFF34D399)
                                : Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 5. HOW TO PLAY SCREEN ====================

  Widget _buildHowToPlayScreen(AquaGameState114 state) {
    const rules = [
      {
        'title': '1. Tap Source, Then Destination Decanter',
        'body':
            'Tap any glass decanter to lift it. Tap a second decanter to watch it fly across the shelf, tilt, and pour a continuous liquid stream into the destination decanter.',
      },
      {
        'title': '2. Color Matching & Capacity Rules',
        'body':
            'Liquid can only be poured into an empty decanter or onto a layer of the exact same color, provided the destination decanter has empty room (max 4 layers).',
      },
      {
        'title': '3. Golden Stopper Seal',
        'body':
            'When a decanter holds 4 layers of a single pure elixir color, a Golden Alchemical Cork seals the bottle automatically.',
      },
      {
        'title': '4. Strategic Assistance Controls',
        'body':
            'Use Undo to reverse moves, Hint to highlight the optimal strategic pour, Restart to reset the puzzle, or Add Tube to summon an extra empty decanter.',
      },
    ];

    return Padding(
      key: const ValueKey('howto_114'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSubScreenHeader(
            title: 'HOW TO PLAY & SORTING RULES',
            subtitle: 'Master the Golden Temple Water Sort Mechanics',
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView.separated(
              itemCount: rules.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final r = rules[i];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF261B12).withOpacity(0.95),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: const Color(0xFFFBBF24).withOpacity(0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r['title']!,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFFBBF24),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        r['body']!,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: Color(0xFFD6C3B3),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 6. SETTINGS SCREEN ====================

  Widget _buildSettingsScreen(AquaGameState114 state) {
    final notifier = ref.read(aquaGameProvider114.notifier);
    return Padding(
      key: const ValueKey('settings_114'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSubScreenHeader(
            title: 'AUDIO, VIBRATION & STORAGE SETTINGS',
            subtitle: 'Persisted Automatically via SharedPreferences',
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF261B12).withOpacity(0.95),
              borderRadius: BorderRadius.circular(22),
              border:
                  Border.all(color: const Color(0xFFFBBF24).withOpacity(0.45)),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  activeColor: const Color(0xFFFBBF24),
                  secondary: const Icon(Icons.music_note_rounded,
                      color: Color(0xFFFBBF24)),
                  title: const Text(
                    'Background Music (BGM)',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text(
                    'Ambient laboratory synth loop on Home & Gameplay screens',
                  ),
                  value: state.bgmEnabled,
                  onChanged: notifier.toggleBgm,
                ),
                const Divider(color: Colors.white12),
                SwitchListTile(
                  activeColor: const Color(0xFFF97316),
                  secondary: const Icon(Icons.volume_up_rounded,
                      color: Color(0xFFF97316)),
                  title: const Text(
                    'Sound Effects (SFX)',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text(
                    'Water pouring stream, glass clink, error & victory fanfare',
                  ),
                  value: state.sfxEnabled,
                  onChanged: notifier.toggleSfx,
                ),
                const Divider(color: Colors.white12),
                SwitchListTile(
                  activeColor: const Color(0xFF34D399),
                  secondary: const Icon(Icons.vibration_rounded,
                      color: Color(0xFF34D399)),
                  title: const Text(
                    'Haptic Vibration Feedback',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text(
                    'Tactile vibration on bottle selection, invalid moves & completion',
                  ),
                  value: state.vibrationEnabled,
                  onChanged: notifier.toggleVibration,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubScreenHeader({
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF261B12).withOpacity(0.95),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFBBF24).withOpacity(0.45)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => _navigateTo(AquaViewMode114.home),
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Color(0xFFFBBF24), size: 18),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFFEF3C7),
                    letterSpacing: 0.8,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                      fontSize: 11.5, color: Color(0xFFD6C3B3)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPauseModal(BuildContext context) {
    final notifier = ref.read(aquaGameProvider114.notifier);
    notifier.setPaused(true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF261B12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFFFBBF24)),
        ),
        title: const Text(
          'GAME PAUSED',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Color(0xFFFBBF24),
          ),
        ),
        content: const Text(
          'Your current decanter positions and move history are safely preserved.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              notifier.setPaused(false);
              _navigateTo(AquaViewMode114.home);
            },
            child: const Text('MAIN MENU'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              notifier.restartCurrentLevel();
            },
            child: const Text('RESTART'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              notifier.setPaused(false);
            },
            child: const Text('RESUME'),
          ),
        ],
      ),
    );
  }

  void _showExitConfirmationDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF261B12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFFFB7185)),
        ),
        title: const Row(
          children: [
            Icon(Icons.exit_to_app_rounded, color: Color(0xFFFB7185)),
            SizedBox(width: 8),
            Text(
              'Exit AquaSort Alchemy?',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
            ),
          ],
        ),
        content: const Text(
          'All completed levels, stars, and current puzzle progress have been saved locally. Are you sure you want to exit?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('STAY'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              SystemNavigator.pop();
            },
            child: const Text('CONFIRM EXIT'),
          ),
        ],
      ),
    );
  }
}
