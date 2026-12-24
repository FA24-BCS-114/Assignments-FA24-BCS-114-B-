import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:neon_forge_breaker_114/data/level_blueprints.dart';
import 'package:neon_forge_breaker_114/engine/breaker_engine.dart';
import 'package:neon_forge_breaker_114/main.dart';
import 'package:neon_forge_breaker_114/models/game_models.dart';
import 'package:neon_forge_breaker_114/screens/achievements_screen.dart';
import 'package:neon_forge_breaker_114/screens/game_screen.dart';
import 'package:neon_forge_breaker_114/screens/how_to_play_screen.dart';
import 'package:neon_forge_breaker_114/screens/levels_screen.dart';
import 'package:neon_forge_breaker_114/screens/settings_screen.dart';
import 'package:neon_forge_breaker_114/services/storage_service.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Physics, Collision, Scoring & Multi-Ball Engine', () {
    test('Aim angle clamps safely and computes wall-bounce trajectory preview',
        () {
      final engine = BreakerEngine(mode: GameMode.campaign, levelNumber: 1);
      // Extreme near-horizontal angle should be clamped strictly upward
      engine.setAimAngle(-0.01);
      expect(engine.aimAngle, lessThanOrEqualTo(-0.20));
      expect(engine.trajectoryPoints.length, greaterThanOrEqualTo(2));

      // Bank shot toward right wall should produce a reflection segment
      engine.setAimAngle(-0.42);
      expect(engine.trajectoryPoints.length, greaterThanOrEqualTo(3));
      engine.dispose();
    });

    test('Ball collides with brick, reflects, decrements HP, destroys & scores',
        () {
      final engine = BreakerEngine(mode: GameMode.campaign, levelNumber: 1);
      engine.bricks
        ..clear()
        ..add(Brick(id: 101, row: 4, col: 3, hp: 2, maxHp: 2));
      engine.pickups.clear();
      engine.ownedBalls = 1;

      // Aim straight up at (row 4, col 3)
      engine.launcherX = engine.cellCenter(4, 3).dx;
      engine.setAimAngle(-math.pi / 2);
      engine.fireVolley();

      expect(engine.phase, GamePhase.firing);
      expect(engine.balls.length, 1);

      var reflectedDownward = false;
      for (var i = 0; i < 120; i++) {
        engine.step(0.016);
        if (engine.balls.isNotEmpty && engine.balls.first.vy > 0) {
          reflectedDownward = true;
          break;
        }
      }

      expect(reflectedDownward, isTrue);
      expect(engine.bricks.first.hp, 1);
      expect(engine.score, greaterThan(0));
      expect(engine.turnCombo, greaterThanOrEqualTo(1));

      // Recall to finish turn, then fire again to destroy brick & trigger victory
      engine.recallBalls();
      expect(engine.phase, GamePhase.aiming);

      engine.setAimAngle(-math.pi / 2);
      engine.fireVolley();
      for (var i = 0; i < 200; i++) {
        engine.step(0.016);
        if (engine.phase == GamePhase.victory) break;
      }

      expect(engine.bricksDestroyedCount, 1);
      expect(engine.phase, GamePhase.victory);
      expect(engine.earnedStars, inInclusiveRange(1, 3));
      engine.dispose();
    });

    test('Multi-ball +1 orb collection increases owned ball count', () {
      final engine = BreakerEngine(mode: GameMode.campaign, levelNumber: 1);
      engine.bricks.clear();
      engine.bricks.add(Brick(id: 200, row: 0, col: 0, hp: 50, maxHp: 50));
      engine.pickups
        ..clear()
        ..add(
          BoardPickup(
            id: 201,
            row: 5,
            col: 3,
            type: PickupType.extraBall,
          ),
        );
      engine.ownedBalls = 4;
      engine.launcherX = engine.cellCenter(5, 3).dx;
      engine.setAimAngle(-math.pi / 2);
      engine.fireVolley();

      for (var i = 0; i < 150; i++) {
        engine.step(0.016);
        if (engine.pickups.first.collected) break;
      }
      expect(engine.pickups.first.collected, isTrue);

      engine.recallBalls();
      expect(engine.ownedBalls, 5);
      expect(engine.maxBallsAchieved, greaterThanOrEqualTo(5));
      engine.dispose();
    });
  });

  group('Power-Ups & Tactical Boosters', () {
    test('Horizontal Laser pickup damages all bricks in its row', () {
      final engine = BreakerEngine(mode: GameMode.campaign, levelNumber: 1);
      engine.bricks
        ..clear()
        ..add(Brick(id: 1, row: 4, col: 0, hp: 5, maxHp: 5))
        ..add(Brick(id: 2, row: 4, col: 6, hp: 5, maxHp: 5));
      engine.pickups
        ..clear()
        ..add(
          BoardPickup(
            id: 3,
            row: 4,
            col: 3,
            type: PickupType.horizontalLaser,
          ),
        );
      engine.ownedBalls = 1;
      engine.launcherX = engine.cellCenter(4, 3).dx;
      engine.setAimAngle(-math.pi / 2);
      engine.fireVolley();

      for (var i = 0; i < 100; i++) {
        engine.step(0.016);
        if (engine.laserBeams.isNotEmpty) break;
      }

      expect(engine.laserBeams, isNotEmpty);
      expect(engine.bricks[0].hp, lessThan(5));
      expect(engine.bricks[1].hp, lessThan(5));
      engine.dispose();
    });

    test('Bomb brick triggers 3x3 blast damaging surrounding bricks', () {
      final engine = BreakerEngine(mode: GameMode.campaign, levelNumber: 1);
      engine.bricks
        ..clear()
        ..add(Brick(id: 10, row: 4, col: 3, hp: 1, maxHp: 1, type: BrickType.bomb))
        ..add(Brick(id: 11, row: 3, col: 3, hp: 10, maxHp: 10))
        ..add(Brick(id: 12, row: 4, col: 2, hp: 10, maxHp: 10))
        ..add(Brick(id: 13, row: 4, col: 4, hp: 10, maxHp: 10))
        ..add(Brick(id: 14, row: 0, col: 0, hp: 10, maxHp: 10)); // outside 3x3
      engine.pickups.clear();
      engine.ownedBalls = 1;
      engine.launcherX = engine.cellCenter(4, 3).dx;
      engine.setAimAngle(-math.pi / 2);
      engine.fireVolley();

      for (var i = 0; i < 100; i++) {
        engine.step(0.016);
        if (engine.bombsTriggeredCount > 0) break;
      }

      expect(engine.bombsTriggeredCount, 1);
      expect(engine.bricks.firstWhere((b) => b.id == 11).hp, lessThan(10));
      expect(engine.bricks.firstWhere((b) => b.id == 12).hp, lessThan(10));
      expect(engine.bricks.firstWhere((b) => b.id == 13).hp, lessThan(10));
      expect(engine.bricks.firstWhere((b) => b.id == 14).hp, 10);
      engine.dispose();
    });

    test('2x Fireball deals double damage, +5 Surge & Row Blast work properly',
        () {
      final engine = BreakerEngine(mode: GameMode.campaign, levelNumber: 1);
      engine.bricks
        ..clear()
        ..add(Brick(id: 21, row: 4, col: 3, hp: 10, maxHp: 10))
        ..add(Brick(id: 22, row: 6, col: 1, hp: 6, maxHp: 6));
      engine.pickups.clear();
      engine.ownedBalls = 1;

      // +5 Ball Surge
      expect(engine.activateBallSurge(), isTrue);
      expect(engine.ownedBalls, 6);

      // Row Blast targets lowest row (row 6)
      expect(engine.activateRowBlast(), isTrue);
      expect(engine.bricks.where((b) => b.id == 22), isEmpty);

      // 2x Fireball deals 2 damage on single ball impact
      engine.ownedBalls = 1;
      expect(engine.activateFireball(), isTrue);
      expect(engine.fireballActive, isTrue);

      engine.launcherX = engine.cellCenter(4, 3).dx;
      engine.setAimAngle(-math.pi / 2);
      engine.fireVolley();

      for (var i = 0; i < 100; i++) {
        engine.step(0.016);
        if (engine.bricks.first.hp < 10) break;
      }
      expect(engine.bricks.first.hp, 8);
      engine.dispose();
    });
  });

  group('Levels, Endless Mode & Game Over', () {
    test('All 12 campaign blueprints are distinct and valid', () {
      expect(LevelBlueprints.all.length, 12);
      final names = LevelBlueprints.all.map((b) => b.name).toSet();
      expect(names.length, 12);

      for (var i = 0; i < 12; i++) {
        final bp = LevelBlueprints.all[i];
        expect(bp.levelNumber, i + 1);
        expect(bp.bricks, isNotEmpty);
        for (final b in bp.bricks) {
          expect(b.row, inInclusiveRange(0, BreakerEngine.dangerRow - 1));
          expect(b.col, inInclusiveRange(0, BreakerEngine.cols - 1));
          expect(b.hp, greaterThan(0));
        }
      }
    });

    test('Endless Mode spawns escalating waves and triggers Game Over on breach',
        () {
      final engine = BreakerEngine(mode: GameMode.endless, randomSeed: 42);
      final initialWave = engine.wave;
      expect(engine.bricks, isNotEmpty);

      // Simulate turns descending rows until breach at dangerRow
      var safety = 0;
      while (engine.phase != GamePhase.gameOver && safety < 15) {
        engine.setAimAngle(-0.35);
        engine.fireVolley();
        engine.recallBalls();
        safety++;
      }

      expect(engine.wave, greaterThan(initialWave));
      expect(engine.phase, GamePhase.gameOver);
      engine.dispose();
    });
  });

  group('Local Storage Persistence', () {
    test('SharedPreferences persists scores, stars, unlocks, settings & medals',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage = StorageService(prefs);
      final notifier = ProgressNotifier(storage);

      await notifier.updateSettings(
        const GameSettings(
          bgmEnabled: false,
          sfxEnabled: true,
          hapticsEnabled: false,
          trajectoryGuideEnabled: true,
        ),
      );

      final unlocked = await notifier.recordMatchStats(
        mode: GameMode.campaign,
        score: 4200,
        bricksDestroyed: 22,
        bombsTriggered: 5,
        maxCombo: 12,
        maxBalls: 16,
        completedLevel: 1,
        earnedStars: 3,
      );

      expect(unlocked, isNotEmpty);

      // Reload from fresh StorageService instance
      final reloaded = StorageService(prefs).loadProgress();
      expect(reloaded.highScore, 4200);
      expect(reloaded.maxUnlockedLevel, 2);
      expect(reloaded.levelStars[1], 3);
      expect(reloaded.levelBestScores[1], 4200);
      expect(reloaded.totalBricksDestroyed, 22);
      expect(reloaded.settings.bgmEnabled, isFalse);
      expect(reloaded.settings.hapticsEnabled, isFalse);
      expect(
        reloaded.unlockedAchievements,
        containsAll([
          AchievementCatalog.firstBlood,
          AchievementCatalog.multiBallMaster,
          AchievementCatalog.comboKing,
          AchievementCatalog.demolitionExpert,
        ]),
      );
    });
  });

  group('UI Widget Tests', () {
    Future<SharedPreferences> setupPrefs() async {
      SharedPreferences.setMockInitialValues({});
      return SharedPreferences.getInstance();
    }

    testWidgets('Home Screen renders hero logo, stats and navigation buttons',
        (tester) async {
      tester.view.physicalSize = const Size(860, 1800);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      final prefs = await setupPrefs();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const NeonForgeApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('NEONFORGE'), findsOneWidget);
      expect(find.text('PLAY CAMPAIGN'), findsOneWidget);
      expect(find.text('ENDLESS OVERDRIVE'), findsOneWidget);
      expect(find.text('LEVELS'), findsOneWidget);
      expect(find.text('HOW TO PLAY'), findsOneWidget);
      expect(find.text('SETTINGS'), findsOneWidget);
    });

    testWidgets('Levels, Gameplay, Settings, How to Play & Achievements render',
        (tester) async {
      tester.view.physicalSize = const Size(860, 1800);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      final prefs = await setupPrefs();

      // Levels Screen
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(home: LevelsScreen()),
        ),
      );
      await tester.pump();
      expect(find.text('CAMPAIGN STAGES'), findsOneWidget);
      expect(find.text('Neon Gateway'), findsOneWidget);

      // Gameplay Screen
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(
            home: GameScreen(mode: GameMode.campaign, levelNumber: 1),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('2x FIREBALL'), findsOneWidget);
      expect(find.text('+5 SURGE'), findsOneWidget);
      expect(find.text('ROW BLAST'), findsOneWidget);

      // Settings Screen
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(home: SettingsScreen()),
        ),
      );
      await tester.pump();
      expect(find.text('AUDIO & HAPTICS'), findsOneWidget);
      expect(find.text('Background Music (BGM)'), findsOneWidget);

      // How to Play Screen
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(home: HowToPlayScreen()),
        ),
      );
      await tester.pump();
      expect(find.text('HOW TO PLAY'), findsOneWidget);
      expect(find.text('3x3 Plasma Bomb Brick'), findsOneWidget);

      // Achievements Screen
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const MaterialApp(home: AchievementsScreen()),
        ),
      );
      await tester.pump();
      expect(find.text('ACHIEVEMENTS'), findsOneWidget);
      expect(find.text('First Ignition'), findsOneWidget);
    });
  });
}
