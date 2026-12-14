import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../game/physics_world.dart';
import '../models/game_settings.dart';
import '../state/game_provider.dart';
import '../theme/toybox_theme.dart';
import '../widgets/toybox_painter.dart';
import 'settings_screen.dart';

/// Playable 60fps endless wooden toybox obstacle arena with multi-input support.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late final PhysicsWorld _world;
  final FocusNode _focusNode = FocusNode();

  Duration? _lastTickTime;
  bool _isPaused = false;
  bool _recordedRun = false;
  bool _initializedWorld = false;
  List<String> _newlyUnlocked = const [];

  bool _touchLeft = false;
  bool _touchRight = false;
  bool _touchGust = false;

  bool _keyLeft = false;
  bool _keyRight = false;
  bool _keyGust = false;

  GameProvider? _provider;

  @override
  void initState() {
    super.initState();
    _world = PhysicsWorld();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = context.read<GameProvider>();
    _provider = provider;
    provider.onExternalShockwave = _triggerShockwave;
    if (!_initializedWorld) {
      _initializedWorld = true;
      _resetWorldWithSettings(provider.settings);
    }
  }

  void _resetWorldWithSettings(GameSettings settings) {
    _world.reset(
      level: settings.selectedLevel,
      trailLv: settings.effectLevel(UpgradeableEffect.cometTrail),
      magnetLv: settings.effectLevel(UpgradeableEffect.coinMagnet),
      shockwaveLv: settings.effectLevel(UpgradeableEffect.shockwaveMastery),
      gustLv: settings.effectLevel(UpgradeableEffect.windTurbine),
    );
  }

  void _triggerShockwave() {
    if (_isPaused || _world.isGameOver) return;
    final events = <PhysicsEvent>[];
    if (_world.triggerShockwave(events)) {
      _provider?.handlePhysicsEvents(events);
      if (mounted) setState(() {});
    }
  }

  void _onTick(Duration elapsed) {
    final prev = _lastTickTime;
    _lastTickTime = elapsed;
    if (prev == null || _isPaused || _world.isGameOver) return;

    final dt = (elapsed - prev).inMicroseconds / 1000000.0;
    final provider = _provider;
    if (provider == null) return;
    final settings = provider.settings;

    double steer = 0.0;
    if (settings.usesSensors) {
      steer += provider.tiltSteer;
    }
    if (settings.controlScheme != ControlScheme.sensors) {
      if (_touchLeft || _keyLeft) steer -= 1.0;
      if (_touchRight || _keyRight) steer += 1.0;
    }
    steer = steer.clamp(-1.0, 1.0);

    final gustRequested = _touchGust ||
        _keyGust ||
        (settings.micGustEnabled && provider.micGustActive);

    final events = _world.step(
      dt,
      steerInput: steer,
      gustRequested: gustRequested,
      speedMultiplier: settings.gameSpeed.multiplier,
    );

    if (events.isNotEmpty) {
      provider.handlePhysicsEvents(events);
    }

    if (_world.isGameOver && !_recordedRun) {
      _recordedRun = true;
      provider
          .recordRunResult(
        distanceMeters: _world.distanceMeters,
        score: _world.totalScore,
        coins: _world.coinsCollected,
      )
          .then((unlocked) {
        if (mounted && unlocked.isNotEmpty) {
          setState(() => _newlyUnlocked = unlocked);
        }
      });
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _restartRun() {
    HapticFeedback.mediumImpact();
    final settings = _provider?.settings ?? const GameSettings();
    setState(() {
      _resetWorldWithSettings(settings);
      _isPaused = false;
      _recordedRun = false;
      _newlyUnlocked = const [];
      _lastTickTime = null;
    });
    _focusNode.requestFocus();
  }

  KeyEventResult _handleKeyEvent(FocusNode _, KeyEvent event) {
    final isDown = event is KeyDownEvent || event is KeyRepeatEvent;
    final isUp = event is KeyUpEvent;
    if (!isDown && !isUp) return KeyEventResult.ignored;

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      _keyLeft = isDown;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.keyD) {
      _keyRight = isDown;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.keyW ||
        key == LogicalKeyboardKey.space) {
      _keyGust = isDown;
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent &&
        (key == LogicalKeyboardKey.shiftLeft ||
            key == LogicalKeyboardKey.shiftRight ||
            key == LogicalKeyboardKey.keyE ||
            key == LogicalKeyboardKey.enter)) {
      _triggerShockwave();
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent &&
        (key == LogicalKeyboardKey.escape || key == LogicalKeyboardKey.keyP)) {
      if (!_world.isGameOver) {
        setState(() => _isPaused = !_isPaused);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    if (_provider?.onExternalShockwave == _triggerShockwave) {
      _provider?.onExternalShockwave = null;
    }
    _ticker.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final settings = provider.settings;

    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: ToyboxTheme.walnutDark,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  _TopHudBar(
                    distanceMeters: _world.distanceMeters,
                    score: _world.totalScore,
                    coins: _world.coinsCollected,
                    gustEnergy: _world.gustEnergy,
                    shockwaveReady: _world.shockwaveCooldown <= 0,
                    hasShield: _world.hasShield,
                    onPause: () {
                      HapticFeedback.selectionClick();
                      setState(() => _isPaused = !_isPaused);
                    },
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: ClipRect(
                            child: CustomPaint(
                              painter: ToyboxPainter(
                                world: _world,
                                skin: settings.selectedSkin,
                                background: settings.selectedBackground,
                              ),
                            ),
                          ),
                        ),
                        if (_isPaused && !_world.isGameOver)
                          _PauseOverlay(
                            scheme: settings.controlScheme,
                            onResume: () {
                              setState(() => _isPaused = false);
                              _focusNode.requestFocus();
                            },
                            onRestart: _restartRun,
                            onOpenControls: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const SettingsScreen(),
                                ),
                              );
                            },
                            onExit: () => Navigator.of(context).pop(),
                          ),
                        if (_world.isGameOver)
                          _GameOverOverlay(
                            distanceMeters: _world.distanceMeters,
                            score: _world.totalScore,
                            coins: _world.coinsCollected,
                            bestDistance: settings.bestDistanceMeters,
                            newlyUnlocked: _newlyUnlocked,
                            onRestart: _restartRun,
                            onExit: () => Navigator.of(context).pop(),
                          ),
                      ],
                    ),
                  ),
                  if (settings.usesTouchButtons)
                    _TouchControlDeck(
                      gustEnergy: _world.gustEnergy,
                      shockwaveCooldown: _world.shockwaveCooldown,
                      onLeftChanged: (down) => _touchLeft = down,
                      onRightChanged: (down) => _touchRight = down,
                      onGustChanged: (down) => _touchGust = down,
                      onShockwave: _triggerShockwave,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopHudBar extends StatelessWidget {
  const _TopHudBar({
    required this.distanceMeters,
    required this.score,
    required this.coins,
    required this.gustEnergy,
    required this.shockwaveReady,
    required this.hasShield,
    required this.onPause,
  });

  final int distanceMeters;
  final int score;
  final int coins;
  final double gustEnergy;
  final bool shockwaveReady;
  final bool hasShield;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ToyboxTheme.walnutMid,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _HudBadge(
            icon: Icons.straighten_rounded,
            text: '${distanceMeters}m',
            color: ToyboxTheme.cardCream,
          ),
          const SizedBox(width: 8),
          _HudBadge(
            icon: Icons.star_rounded,
            text: '$score',
            color: ToyboxTheme.brassBright,
          ),
          const SizedBox(width: 8),
          _HudBadge(
            icon: Icons.toll_rounded,
            text: '$coins',
            color: ToyboxTheme.brassBright,
          ),
          if (hasShield) ...[
            const SizedBox(width: 6),
            const Icon(Icons.shield_rounded,
                color: ToyboxTheme.windSky, size: 18),
          ],
          const Spacer(),
          SizedBox(
            width: 56,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'GUST',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: ToyboxTheme.cardCream,
                  ),
                ),
                const SizedBox(height: 2),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: gustEnergy,
                    minHeight: 6,
                    backgroundColor: ToyboxTheme.walnutDark,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      ToyboxTheme.windSky,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Icon(
            Icons.waves_rounded,
            size: 18,
            color: shockwaveReady
                ? ToyboxTheme.brassBright
                : const Color(0x66FFF8EC),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Pause',
            onPressed: onPause,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.pause_rounded, color: ToyboxTheme.cardCream),
          ),
        ],
      ),
    );
  }
}

class _HudBadge extends StatelessWidget {
  const _HudBadge({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 3),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _TouchControlDeck extends StatelessWidget {
  const _TouchControlDeck({
    required this.gustEnergy,
    required this.shockwaveCooldown,
    required this.onLeftChanged,
    required this.onRightChanged,
    required this.onGustChanged,
    required this.onShockwave,
  });

  final double gustEnergy;
  final double shockwaveCooldown;
  final ValueChanged<bool> onLeftChanged;
  final ValueChanged<bool> onRightChanged;
  final ValueChanged<bool> onGustChanged;
  final VoidCallback onShockwave;

  @override
  Widget build(BuildContext context) {
    final pulseReady = shockwaveCooldown <= 0;
    return Container(
      color: ToyboxTheme.walnutMid,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Row(
        children: [
          _HoldPaddleButton(
            icon: Icons.arrow_back_rounded,
            label: 'LEFT',
            color: ToyboxTheme.cardCream,
            onHoldChanged: onLeftChanged,
          ),
          const SizedBox(width: 8),
          _HoldPaddleButton(
            icon: Icons.arrow_forward_rounded,
            label: 'RIGHT',
            color: ToyboxTheme.cardCream,
            onHoldChanged: onRightChanged,
          ),
          const Spacer(),
          _HoldPaddleButton(
            icon: Icons.air_rounded,
            label: 'GUST',
            color: gustEnergy > 0.1
                ? ToyboxTheme.windSky
                : const Color(0x88FFF8EC),
            onHoldChanged: onGustChanged,
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: pulseReady ? onShockwave : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: pulseReady
                  ? ToyboxTheme.brassBright
                  : ToyboxTheme.walnutDark,
              foregroundColor: ToyboxTheme.walnutDark,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
            child: Text(
              pulseReady ? 'PULSE' : '${shockwaveCooldown.ceil()}s',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _HoldPaddleButton extends StatelessWidget {
  const _HoldPaddleButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onHoldChanged,
  });

  final IconData icon;
  final String label;
  final Color color;
  final ValueChanged<bool> onHoldChanged;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => onHoldChanged(true),
      onPointerUp: (_) => onHoldChanged(false),
      onPointerCancel: (_) => onHoldChanged(false),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: ToyboxTheme.walnutDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ToyboxTheme.woodBorder, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PauseOverlay extends StatelessWidget {
  const _PauseOverlay({
    required this.scheme,
    required this.onResume,
    required this.onRestart,
    required this.onOpenControls,
    required this.onExit,
  });

  final ControlScheme scheme;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onOpenControls;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0x994A2C16),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: WoodCard(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'PAUSED',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: ToyboxTheme.walnutDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Controls: ${scheme.label}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: ToyboxTheme.walnutMid),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: onResume,
              style: ElevatedButton.styleFrom(
                backgroundColor: ToyboxTheme.feltGreen,
              ),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Resume'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: onOpenControls,
              icon: const Icon(Icons.tune_rounded),
              label: const Text('Controller Settings'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: onRestart,
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Restart Run'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: onExit,
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameOverOverlay extends StatelessWidget {
  const _GameOverOverlay({
    required this.distanceMeters,
    required this.score,
    required this.coins,
    required this.bestDistance,
    required this.newlyUnlocked,
    required this.onRestart,
    required this.onExit,
  });

  final int distanceMeters;
  final int score;
  final int coins;
  final int bestDistance;
  final List<String> newlyUnlocked;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final isNewBest = distanceMeters > 0 && distanceMeters >= bestDistance;
    return Container(
      color: const Color(0xA64A2C16),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: WoodCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: ToyboxTheme.hazardRed,
              size: 44,
            ),
            const SizedBox(height: 8),
            const Text(
              'RUN COMPLETE!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w800,
                color: ToyboxTheme.walnutDark,
              ),
            ),
            if (isNewBest)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  'NEW BEST DEPTH!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: ToyboxTheme.feltGreen,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              'Depth: $distanceMeters m  •  Score: $score  •  +$coins Coins',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: ToyboxTheme.walnutMid,
              ),
            ),
            if (newlyUnlocked.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE9FE),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF7C3AED)),
                ),
                child: Column(
                  children: [
                    const Text(
                      'NEW REWARDS UNLOCKED!',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF6D28D9),
                      ),
                    ),
                    const SizedBox(height: 4),
                    for (final item in newlyUnlocked)
                      Text(
                        item,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onRestart,
              style: ElevatedButton.styleFrom(
                backgroundColor: ToyboxTheme.feltGreen,
              ),
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Play Again'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: onExit,
              child: const Text('Back to Toybox Home'),
            ),
          ],
        ),
      ),
    );
  }
}
