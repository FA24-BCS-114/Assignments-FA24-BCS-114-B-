# NeonForge 3D Breaker 114 — Brick Breaker Ball Shooting Game

**Course:** Mobile Application Development (MAD) — Quiz 4  
**Student:** Harry (`FA24-BCS-114`, Section B)  
**Package:** `neon_forge_breaker_114` (`pk.edu.comsats.fa24bcs114.neon_forge_breaker_114`)  
**Framework:** Flutter 3.24.3 • Dart 3.5.3 • Riverpod • Custom 3D-Style `CustomPainter` Engine • Native Android `SoundPool` + `MediaPlayer`

---

## Overview

**NeonForge 3D Breaker 114** is a commercial-grade 2D Brick Breaker & Ball Shooting arcade game crafted with a **Dark Cyber-Arcade Glass-Bevel 3D** visual identity. Every numbered block is rendered as a 3D extruded beveled brick with cast drop-shadows, dynamic HP-tier neon gradients, specular rim highlights, glowing fracture cracks, and special hardware emblems.

### Key Features

1. **3D-Style Arcade Visual Engine (`ArenaPainter`)**:
   - **3D Beveled Extruded Bricks:** Cast drop shadows, shaded 3D bottom & right extruded walls, glossy face sheen, dynamic HP-tier color shifts (`Cyan → Lime → Amber → Magenta → Crimson → Violet`), procedural fracture cracks, and impact hit-flashes.
   - **Glossy 3D Spheres & Neon Motion Trails:** Multi-stop `RadialGradient` shaded spheres with specular highlights and fading velocity tails (transforming into blazing solar-gold spheres during **2× Fireball**).
   - **Laser Trajectory Sight:** Dotted glowing aim guide with **live wall-bounce reflection preview** and target impact reticle.
   - **Juicy Arcade FX:** 3D tumbling shatter debris shards, expanding neon shockwave rings, horizontal & vertical plasma laser beams, floating `+pts` / `xCOMBO!` popups, and screen-shake micro-impulses on 3×3 bomb blasts.
2. **12 Handcrafted Progressive Levels + Endless Overdrive**:
   - 12 distinct geometric campaign formations (*Neon Gateway, Twin Towers, Cyber Pyramid, Diamond Vault, Plasma Gate, Checker Matrix, Hex Core, Fortress Wall, Vortex Spiral, Laser Citadel, Obsidian Monolith, Boss Reactor*) with 1–3 Star ratings and progressive unlock tracking.
   - **Endless Overdrive Mode** with infinite escalating HP waves, Bomb/Armored/Laser blocks, and persistent Best Wave / High Score tracking.
3. **60 FPS Physics & Multi-Ball Combat (`BreakerEngine`)**:
   - Drag anywhere on the arena to aim (safely clamped launch angles prevent infinite horizontal loops); release to unleash a smooth rapid-fire stream of balls.
   - Sub-stepped circle-vs-AABB collision with accurate penetration-axis reflection, anti-horizontal-stall vertical nudge, and first-returned-ball turret repositioning.
   - **Multi-Ball System:** Collect glowing `+1` Extra Ball orbs on the board to grow your volley (`12 Balls`, `18 Balls`, etc.).
4. **On-Board Power-Ups & Tactical HUD Boosters**:
   - **Board Pickups & Special Bricks:** `+1` Ball Orb, Horizontal/Vertical Plasma Lasers, Armored Titanium Blocks, and **3×3 Explosive Bomb Bricks**.
   - **HUD Boosters:** **2× Fireball** (double damage), **+5 Ball Surge** (instant volley expansion), and **Row Blast** (clears lowest danger row).
   - **Live Controls:** Pause/Resume, Restart, **2× Fast Forward**, **Recall Balls**, and instant Sound Mute.
5. **Native Android Audio Engine + Haptics**:
   - Custom `MethodChannel('neon_forge_114/audio')` in Kotlin (`MainActivity.kt`) combining `SoundPool` low-latency SFX (`shoot`, `bounce`, `break`, `powerup`, `victory`, `gameover`) with looping `MediaPlayer` synthwave BGM (`bgm.wav`), with graceful fallback in unit tests and non-Android targets.
6. **Local Persistence & Achievements (`StorageService`)**:
   - `SharedPreferences` persists high scores, endless best wave/score, unlocked levels, per-level star ratings, total bricks shattered, audio/haptic/guide settings, and 7 unlockable Achievement medals across restarts.

---

## App Screenshots

### 1. Home Arcade & 12-Stage Campaign Progression
<p align="center">
  <img src="Screenshots/01_home_neon_arcade.png" width="240" alt="Home Screen — NeonForge 3D Breaker 114" />
  &nbsp;&nbsp;
  <img src="Screenshots/02_levels_progression_map.png" width="240" alt="12-Level Campaign Progression Map" />
</p>

### 2. Laser Wall-Bounce Aiming & Multi-Ball Power-Up Action
<p align="center">
  <img src="Screenshots/03_aiming_laser_trajectory.png" width="240" alt="Laser Aiming Trajectory with Wall-Bounce Reflection" />
  &nbsp;&nbsp;
  <img src="Screenshots/04_multiball_action_and_powerups.png" width="240" alt="Multi-Ball Action, Plasma Laser, Shockwave & Combo FX" />
</p>

### 3. Endless Overdrive, Stage Victory & Audio Settings
<p align="center">
  <img src="Screenshots/05_endless_mode_high_wave.png" width="240" alt="Endless Mode Wave 6 with Active 2x Fireball" />
  &nbsp;&nbsp;
  <img src="Screenshots/06_level_victory_and_stars.png" width="240" alt="Stage Cleared Victory Overlay with 3 Stars" />
  &nbsp;&nbsp;
  <img src="Screenshots/07_settings_and_how_to_play.png" width="240" alt="Audio, Haptics & Gameplay Settings" />
</p>

---

## Project Architecture

```text
Quiz 4/
├── android/app/src/main/
│   ├── AndroidManifest.xml                  # Label: "NeonForge 3D 114"
│   └── kotlin/.../MainActivity.kt           # Native SoundPool SFX + MediaPlayer BGM MethodChannel
├── assets/audio/                            # 7 WAV tracks (bgm, shoot, bounce, break, powerup, victory, gameover)
├── lib/
│   ├── main.dart                            # ProviderScope bootstrap & offline-safe GoogleFonts config
│   ├── theme/neon_theme.dart                # Cyber-Arcade palette & typography helpers
│   ├── models/game_models.dart              # Brick, Ball, Pickup, FX, Blueprint, Progress & Settings models
│   ├── data/level_blueprints.dart           # 12 handcrafted levels, EndlessWaveGenerator & Achievements catalog
│   ├── services/
│   │   ├── audio_service.dart               # MethodChannel bridge + HapticFeedback fallback
│   │   └── storage_service.dart             # SharedPreferences persistence + Riverpod ProgressNotifier
│   ├── engine/breaker_engine.dart           # 60 FPS sub-stepped physics, collisions, lasers, bombs & boosters
│   ├── widgets/
│   │   ├── arena_painter.dart               # 3D beveled bricks, glossy spheres, laser guide & particle FX
│   │   └── neon_widgets.dart                # 3D beveled buttons, glass cards, mini 3D brick icons & stars
│   └── screens/
│       ├── home_screen.dart                 # Animated 3D hero logo, stats strip & mode launcher
│       ├── levels_screen.dart               # 12-level grid with star ratings & unlock status
│       ├── game_screen.dart                 # 3D Arena, live HUD, tactical boosters & game overlays
│       ├── achievements_screen.dart         # 7 unlockable medals with live progress bars
│       ├── how_to_play_screen.dart          # Visual 3D brick & power-up field manual
│       └── settings_screen.dart             # BGM, SFX, Haptics, Trajectory Guide & Reset Progress
├── test/neon_forge_114_test.dart            # Physics, power-ups, persistence & multi-screen widget tests
└── Screenshots/                             # 7 verified 860×1800 functional app screenshots
```

---

## Running & Testing

```bash
flutter pub get --offline
flutter test --no-pub -r expanded
flutter run
```
