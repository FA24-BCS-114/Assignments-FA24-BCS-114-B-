import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/level_blueprints.dart';
import '../engine/breaker_engine.dart';
import '../models/game_models.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/neon_theme.dart';
import '../widgets/arena_painter.dart';
import '../widgets/neon_widgets.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({
    super.key,
    required this.mode,
    this.levelNumber = 1,
    this.injectedEngine,
  });

  final GameMode mode;
  final int levelNumber;
  final BreakerEngine? injectedEngine;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with SingleTickerProviderStateMixin {
  late BreakerEngine _engine;
  late final AudioService _audio;
  late final bool _ownsEngine;
  late Ticker _ticker;
  Duration _lastTick = Duration.zero;
  List<String> _newlyUnlockedAchievements = const <String>[];

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioServiceProvider);
    final settings = ref.read(progressProvider).settings;
    _audio.configure(
      bgm: settings.bgmEnabled,
      sfx: settings.sfxEnabled,
      haptics: settings.hapticsEnabled,
    );
    _audio.startBgm();

    if (widget.injectedEngine != null) {
      _engine = widget.injectedEngine!;
      _ownsEngine = false;
    } else {
      _engine = BreakerEngine(
        mode: widget.mode,
        levelNumber: widget.levelNumber,
        audio: _audio,
        onMatchEnded: _handleMatchEnded,
      );
      _ownsEngine = true;
    }

    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }
    final dt = (elapsed - _lastTick).inMicroseconds / 1000000.0;
    _lastTick = elapsed;
    _engine.step(dt);
  }

  Future<void> _handleMatchEnded(BreakerEngine engine) async {
    final notifier = ref.read(progressProvider.notifier);
    final unlocked = await notifier.recordMatchStats(
      mode: engine.mode,
      score: engine.score,
      bricksDestroyed: engine.bricksDestroyedCount,
      bombsTriggered: engine.bombsTriggeredCount,
      maxCombo: engine.maxCombo,
      maxBalls: engine.maxBallsAchieved,
      completedLevel: engine.mode == GameMode.campaign &&
              engine.phase == GamePhase.victory
          ? engine.levelNumber
          : null,
      earnedStars:
          engine.phase == GamePhase.victory ? engine.earnedStars : null,
      endlessWave: engine.mode == GameMode.endless ? engine.wave : null,
    );
    if (mounted && unlocked.isNotEmpty) {
      setState(() {
        _newlyUnlockedAchievements = unlocked;
      });
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _audio.stopBgm();
    if (_ownsEngine) {
      _engine.dispose();
    }
    super.dispose();
  }

  Offset _toArenaPos(Offset localPosition, Size renderSize) {
    final x = (localPosition.dx / renderSize.width) * BreakerEngine.arenaWidth;
    final y =
        (localPosition.dy / renderSize.height) * BreakerEngine.arenaHeight;
    return Offset(
      x.clamp(0.0, BreakerEngine.arenaWidth),
      y.clamp(0.0, BreakerEngine.arenaHeight),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider);
    final settings = progress.settings;
    final audio = ref.read(audioServiceProvider);

    return Scaffold(
      backgroundColor: NeonPalette.obsidian,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _engine,
          builder: (context, _) {
            return Column(
              children: [
                // Top HUD Bar
                _buildTopHud(progress, settings, audio),

                // Main 3D Arena
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio:
                            BreakerEngine.arenaWidth / BreakerEngine.arenaHeight,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: _engine.fireballActive
                                  ? NeonPalette.amber
                                  : NeonPalette.cyan.withOpacity(0.65),
                              width: 2.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (_engine.fireballActive
                                        ? NeonPalette.amber
                                        : NeonPalette.cyan)
                                    .withOpacity(0.18),
                                blurRadius: 20,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final arenaSize = constraints.biggest;
                                    return GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onPanStart: (details) => _engine.beginAim(
                                        _toArenaPos(
                                          details.localPosition,
                                          arenaSize,
                                        ),
                                      ),
                                      onPanUpdate: (details) =>
                                          _engine.updateAim(
                                        _toArenaPos(
                                          details.localPosition,
                                          arenaSize,
                                        ),
                                      ),
                                      onPanEnd: (_) => _engine.fireVolley(),
                                      onTapDown: (details) => _engine.beginAim(
                                        _toArenaPos(
                                          details.localPosition,
                                          arenaSize,
                                        ),
                                      ),
                                      onTapUp: (_) => _engine.fireVolley(),
                                      child: CustomPaint(
                                        painter: ArenaPainter(
                                          engine: _engine,
                                          showTrajectoryGuide:
                                              settings.trajectoryGuideEnabled,
                                        ),
                                      ),
                                    );
                                  },
                                ),

                                // Live Combo / Mode Floating Indicator
                                if (_engine.turnCombo >= 3 &&
                                    _engine.phase == GamePhase.firing)
                                  Positioned(
                                    top: 10,
                                    right: 12,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: NeonPalette.amber.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: NeonPalette.amber,
                                        ),
                                      ),
                                      child: Text(
                                        '${_engine.turnCombo}x COMBO!',
                                        style: NeonTheme.display(
                                          size: 11.5,
                                          color: NeonPalette.amber,
                                        ),
                                      ),
                                    ),
                                  ),

                                // Fireball Active Banner
                                if (_engine.fireballActive)
                                  Positioned(
                                    top: 10,
                                    left: 12,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            NeonPalette.crimson.withOpacity(0.25),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: NeonPalette.amber,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.local_fire_department_rounded,
                                            size: 14,
                                            color: NeonPalette.amber,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '2x FIREBALL',
                                            style: NeonTheme.display(
                                              size: 10.5,
                                              color: NeonPalette.amber,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                // Overlays (Pause / Victory / Game Over)
                                if (_engine.phase == GamePhase.paused)
                                  _buildPauseOverlay(),
                                if (_engine.phase == GamePhase.victory)
                                  _buildVictoryOverlay(progress),
                                if (_engine.phase == GamePhase.gameOver)
                                  _buildGameOverOverlay(progress),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Bottom Tactical Controls & Boosters
                _buildBottomControls(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopHud(
    PlayerProgress progress,
    GameSettings settings,
    AudioService audio,
  ) {
    final titleText = _engine.mode == GameMode.campaign
        ? 'LVL ${_engine.levelNumber} • ${_engine.currentBlueprint?.name ?? ''}'
        : 'ENDLESS • WAVE ${_engine.wave}';
    final bestScore = _engine.mode == GameMode.campaign
        ? (progress.levelBestScores[_engine.levelNumber] ?? progress.highScore)
        : progress.endlessBestScore;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
      child: Row(
        children: [
          _HudIconBtn(
            icon: Icons.pause_rounded,
            tooltip: 'Pause',
            onTap: _engine.togglePause,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: NeonGlassCard(
              accentColor: _engine.mode == GameMode.endless
                  ? NeonPalette.magenta
                  : NeonPalette.cyan,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          titleText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: NeonTheme.display(
                            size: 10.5,
                            color: _engine.mode == GameMode.endless
                                ? NeonPalette.magenta
                                : NeonPalette.cyan,
                            letterSpacing: 0.9,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              '${_engine.score}',
                              style: NeonTheme.display(
                                size: 17,
                                color: NeonPalette.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'BEST $bestScore',
                              style: NeonTheme.body(
                                size: 11.5,
                                weight: FontWeight.w700,
                                color: NeonPalette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: NeonPalette.lime.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: NeonPalette.lime.withOpacity(0.6),
                      ),
                    ),
                    child: Text(
                      '${_engine.ownedBalls} Balls',
                      style: NeonTheme.display(
                        size: 11,
                        color: NeonPalette.lime,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _HudIconBtn(
            icon: settings.sfxEnabled
                ? Icons.volume_up_rounded
                : Icons.volume_off_rounded,
            tooltip: 'Toggle Sound',
            accent:
                settings.sfxEnabled ? NeonPalette.cyan : NeonPalette.crimson,
            onTap: () {
              final next = settings.copyWith(
                sfxEnabled: !settings.sfxEnabled,
                bgmEnabled: !settings.sfxEnabled,
              );
              ref.read(progressProvider.notifier).updateSettings(next);
              audio.configure(
                bgm: next.bgmEnabled,
                sfx: next.sfxEnabled,
                haptics: next.hapticsEnabled,
              );
              if (next.bgmEnabled) {
                audio.startBgm();
              } else {
                audio.stopBgm();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    final isFiring = _engine.phase == GamePhase.firing;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Action Bar (Recall / 2x Speed during flight, or Hint during aiming)
          if (isFiring)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: NeonBevelButton(
                      compact: true,
                      label: _engine.fastForward ? '2x SPEED ON' : '2x SPEED',
                      icon: Icons.fast_forward_rounded,
                      color: _engine.fastForward
                          ? NeonPalette.amber
                          : NeonPalette.cyan,
                      onPressed: _engine.toggleFastForward,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: NeonBevelButton(
                      compact: true,
                      label: 'RECALL BALLS',
                      icon: Icons.arrow_downward_rounded,
                      color: NeonPalette.magenta,
                      onPressed: _engine.recallBalls,
                    ),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                'DRAG ON ARENA TO AIM • RELEASE TO FIRE VOLLEY',
                style: NeonTheme.display(
                  size: 10,
                  color: NeonPalette.textSecondary,
                  letterSpacing: 1.2,
                ),
              ),
            ),

          // Tactical Boosters Row
          Row(
            children: [
              Expanded(
                child: _BoosterButton(
                  label: '2x FIREBALL',
                  charges: _engine.fireballCharges,
                  active: _engine.fireballActive,
                  icon: Icons.local_fire_department_rounded,
                  color: NeonPalette.amber,
                  onTap: _engine.activateFireball,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _BoosterButton(
                  label: '+5 SURGE',
                  charges: _engine.ballSurgeCharges,
                  active: false,
                  icon: Icons.add_circle_outline_rounded,
                  color: NeonPalette.lime,
                  onTap: _engine.activateBallSurge,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _BoosterButton(
                  label: 'ROW BLAST',
                  charges: _engine.rowBlastCharges,
                  active: false,
                  icon: Icons.flash_on_rounded,
                  color: NeonPalette.crimson,
                  onTap: _engine.activateRowBlast,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPauseOverlay() {
    return _ModalBackdrop(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.pause_circle_filled_rounded,
            size: 46,
            color: NeonPalette.cyan,
          ),
          const SizedBox(height: 10),
          Text(
            'GAME PAUSED',
            style: NeonTheme.display(size: 22, letterSpacing: 2.0),
          ),
          const SizedBox(height: 18),
          NeonBevelButton(
            label: 'RESUME',
            icon: Icons.play_arrow_rounded,
            color: NeonPalette.cyan,
            onPressed: _engine.togglePause,
          ),
          const SizedBox(height: 10),
          NeonBevelButton(
            label: 'RESTART',
            icon: Icons.refresh_rounded,
            color: NeonPalette.amber,
            onPressed: () {
              setState(() => _newlyUnlockedAchievements = const []);
              _engine.restart();
            },
          ),
          const SizedBox(height: 10),
          NeonBevelButton(
            label: 'EXIT TO HOME',
            icon: Icons.home_rounded,
            color: NeonPalette.magenta,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildVictoryOverlay(PlayerProgress progress) {
    final hasNext = _engine.levelNumber < LevelBlueprints.totalLevels;
    final bestScore = [
      _engine.score,
      progress.levelBestScores[_engine.levelNumber] ?? 0,
      progress.highScore,
    ].reduce((a, b) => a > b ? a : b);

    return _ModalBackdrop(
      accent: NeonPalette.amber,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'STAGE CLEARED!',
            style: NeonTheme.display(
              size: 22,
              color: NeonPalette.amber,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Level ${_engine.levelNumber} • ${_engine.currentBlueprint?.name ?? ''}',
            style: NeonTheme.body(size: 14, color: NeonPalette.textSecondary),
          ),
          const SizedBox(height: 14),
          StarRow(stars: _engine.earnedStars, size: 38),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _OverlayStat(
                  label: 'SCORE',
                  value: '${_engine.score}',
                  color: NeonPalette.cyan,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _OverlayStat(
                  label: 'HIGH SCORE',
                  value: '$bestScore',
                  color: NeonPalette.amber,
                ),
              ),
            ],
          ),
          if (_newlyUnlockedAchievements.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: NeonPalette.lime.withOpacity(0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: NeonPalette.lime.withOpacity(0.6)),
              ),
              child: Text(
                'MEDAL UNLOCKED: ${_newlyUnlockedAchievements.join(', ')}',
                textAlign: TextAlign.center,
                style: NeonTheme.display(size: 10.5, color: NeonPalette.lime),
              ),
            ),
          ],
          const SizedBox(height: 18),
          if (hasNext) ...[
            NeonBevelButton(
              label: 'NEXT LEVEL',
              icon: Icons.arrow_forward_rounded,
              color: NeonPalette.lime,
              onPressed: () {
                setState(() => _newlyUnlockedAchievements = const []);
                _engine.restart(newLevel: _engine.levelNumber + 1);
              },
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: NeonBevelButton(
                  compact: true,
                  label: 'REPLAY',
                  icon: Icons.refresh_rounded,
                  color: NeonPalette.cyan,
                  onPressed: () {
                    setState(() => _newlyUnlockedAchievements = const []);
                    _engine.restart();
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NeonBevelButton(
                  compact: true,
                  label: 'HOME',
                  icon: Icons.home_rounded,
                  color: NeonPalette.magenta,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGameOverOverlay(PlayerProgress progress) {
    final bestScore = _engine.mode == GameMode.endless
        ? (progress.endlessBestScore > _engine.score
            ? progress.endlessBestScore
            : _engine.score)
        : (progress.highScore > _engine.score
            ? progress.highScore
            : _engine.score);

    return _ModalBackdrop(
      accent: NeonPalette.crimson,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 44,
            color: NeonPalette.crimson,
          ),
          const SizedBox(height: 8),
          Text(
            'BREACH DETECTED',
            style: NeonTheme.display(
              size: 20,
              color: NeonPalette.crimson,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _engine.mode == GameMode.endless
                ? 'Endless Mode • Reached Wave ${_engine.wave}'
                : 'Stage ${_engine.levelNumber} • Bricks crossed danger line',
            textAlign: TextAlign.center,
            style: NeonTheme.body(size: 13.5, color: NeonPalette.textSecondary),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _OverlayStat(
                  label: 'FINAL SCORE',
                  value: '${_engine.score}',
                  color: NeonPalette.cyan,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _OverlayStat(
                  label: 'BEST',
                  value: '$bestScore',
                  color: NeonPalette.amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          NeonBevelButton(
            label: 'TRY AGAIN',
            icon: Icons.refresh_rounded,
            color: NeonPalette.cyan,
            onPressed: () {
              setState(() => _newlyUnlockedAchievements = const []);
              _engine.restart();
            },
          ),
          const SizedBox(height: 10),
          NeonBevelButton(
            label: 'HOME MENU',
            icon: Icons.home_rounded,
            color: NeonPalette.magenta,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _HudIconBtn extends StatelessWidget {
  const _HudIconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.accent = NeonPalette.cyan,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: NeonPalette.panelGlass,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accent.withOpacity(0.55)),
          ),
          child: Icon(icon, color: accent, size: 22),
        ),
      ),
    );
  }
}

class _BoosterButton extends StatelessWidget {
  const _BoosterButton({
    required this.label,
    required this.charges,
    required this.active,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final int charges;
  final bool active;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final available = charges > 0 && !active;
    final borderColor = active
        ? color
        : (available ? color.withOpacity(0.7) : NeonPalette.panelBorder);

    return InkWell(
      onTap: available ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: active
              ? color.withOpacity(0.28)
              : (available
                  ? NeonPalette.panelGlass
                  : NeonPalette.graphite.withOpacity(0.6)),
          border: Border.all(color: borderColor, width: active ? 2 : 1.2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: available || active ? color : NeonPalette.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  active ? 'ON' : 'x$charges',
                  style: NeonTheme.display(
                    size: 11,
                    color:
                        available || active ? color : NeonPalette.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NeonTheme.display(
                size: 9.5,
                color: available || active
                    ? NeonPalette.textPrimary
                    : NeonPalette.textSecondary,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModalBackdrop extends StatelessWidget {
  const _ModalBackdrop({
    required this.child,
    this.accent = NeonPalette.cyan,
  });

  final Widget child;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: NeonPalette.obsidian.withOpacity(0.84),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(20),
      child: NeonGlassCard(
        accentColor: accent,
        padding: const EdgeInsets.all(20),
        child: child,
      ),
    );
  }
}

class _OverlayStat extends StatelessWidget {
  const _OverlayStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: NeonPalette.obsidian.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: NeonTheme.body(
              size: 11,
              weight: FontWeight.w700,
              color: NeonPalette.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: NeonTheme.display(size: 18, color: color),
          ),
        ],
      ),
    );
  }
}
