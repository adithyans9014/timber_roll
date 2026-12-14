# TimberRoll

A cross-platform **Endless Wooden Toybox Physics Obstacle Runner** built with Flutter for **Android**, **Windows**, and **Linux**.

## Gameplay & Mechanics
- **Playful Wooden Toybox Arena**: Guide a rolling marble downward through procedurally generated birch ramps, bouncy felt bumpers, breakable balsa crates, spinning wooden windmills, and patrolling saw hazards.
- **Multi-Input Controller Support** *(switchable anytime)*:
  - **Hybrid (Default)**: Combines motion sensors, touch paddles, and keyboard simultaneously.
  - **Tilt Sensors (Android)**: Accelerometer + gyroscope steering with adjustable sensitivity, invert tilt, and shake-to-shockwave.
  - **Optional Mic Blow / Clap (Android)**: Blow to generate an upward Wind Gust or clap to trigger a Shockwave Pulse.
  - **On-Screen Touch Paddles**: Left / Right / Gust / Pulse wooden buttons.
  - **Keyboard (Windows & Linux)**: `←`/`→` or `A`/`D` to steer, `↑`/`W`/`Space` for Updraft Gust, `Shift`/`E`/`Enter` for Shockwave Pulse, `P`/`Esc` to pause.
- **Toybox Workshop (Shop, Themes, Effects & Levels)**:
  - **9 Marbles** (6 coin-shop marbles + 3 **Rare/Mythic** marbles unlocked at Level depth milestones).
  - **6 Arena Backgrounds** (including **Sage Felt**, **Slate Blueprint**, **Cherry Mahogany**, plus **Rare** **Midnight Workshop** and **Aurora Conservatory** unlocked via Levels).
  - **4 Gradually Upgradeable Effects (`Lv 0..5`)**: **Comet Trail**, **Gear Magnet**, **Pulse Amplifier**, and **Wind Turbine** with escalating coin upgrade costs each level.
  - **4 Progressive Levels**: **Sunlit Birch Toybox**, **Pine Canopy Mill** (`100 m`), **Clockwork Foundry** (`220 m`), and **Starlight Attic** (`380 m`).
- **Custom Wooden Toybox App Icon**: Adaptive and legacy Android launcher icons configured under `android/app/src/main/res/`.

## Project Structure
- `lib/game/physics_world.dart` — Pure-Dart 2D endless wooden toybox physics engine
- `lib/models/game_settings.dart` — Controls, levels, marbles, backgrounds, and escalating upgrades
- `lib/services/` — Local `SharedPreferences` persistence & cross-platform sensor/audio/haptic bridge
- `lib/state/game_provider.dart` — Motion smoothing, unlocks, shop purchases, and audio/haptics
- `lib/screens/` — `HomeScreen`, `GameScreen`, `SkinsScreen` (Toybox Workshop), `SettingsScreen`
- `lib/widgets/toybox_painter.dart` — Custom wooden toybox, comet trail, magnet aura, and marble renderer

## Running & Building

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
# On Windows / Linux (requires CMake & C++ desktop toolchain):
flutter build windows --release
flutter build linux --release
```
