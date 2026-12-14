import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../game/physics_world.dart';
import '../models/game_settings.dart';
import '../services/platform_bridge.dart';
import '../services/storage_service.dart';

/// Central state controller for TimberRoll settings, sensors, shop, levels & upgrades.
class GameProvider extends ChangeNotifier {
  GameProvider({
    GameStorage? storage,
    PlatformBridge? platformBridge,
  })  : _storage = storage ?? LocalStorageService(),
        _bridge = platformBridge ?? NativePlatformBridge();

  final GameStorage _storage;
  final PlatformBridge _bridge;

  GameSettings _settings = const GameSettings();
  bool _isLoaded = false;
  bool _hasMotionHardware = false;
  bool _micActive = false;

  double _smoothedTiltSteer = 0.0;
  double _micLevel = 0.0;
  bool _micGustActive = false;
  DateTime? _lastShakeAt;
  DateTime? _lastClapAt;

  VoidCallback? onExternalShockwave;

  StreamSubscription<MotionSample>? _motionSub;
  Timer? _micPollTimer;

  bool get isLoaded => _isLoaded;
  GameSettings get settings => _settings;
  bool get hasMotionHardware => _hasMotionHardware;
  bool get supportsMicSensor => _bridge.supportsMicSensor;
  bool get micActive => _micActive;
  double get tiltSteer => _smoothedTiltSteer;
  double get micLevel => _micLevel;
  bool get micGustActive => _micGustActive;

  Future<void> initialize() async {
    if (_isLoaded) return;
    _settings = await _storage.loadSettings();
    _hasMotionHardware = await _bridge.hasSensorHardware();
    _isLoaded = true;
    notifyListeners();

    _syncMotionListener();
    if (_settings.micGustEnabled && _bridge.supportsMicSensor) {
      await setMicEnabled(true, requestPermission: false);
    }
  }

  void _syncMotionListener() {
    if (_settings.usesSensors && _bridge.supportsMotionSensors) {
      _motionSub ??= _bridge.motionStream.listen(_handleMotionSample);
    } else {
      _motionSub?.cancel();
      _motionSub = null;
      _smoothedTiltSteer = 0.0;
    }
  }

  void _handleMotionSample(MotionSample sample) {
    final sign = _settings.invertTilt ? -1.0 : 1.0;
    final rawSteer =
        ((-sample.accelX / 5.4) + (-sample.gyroY * 0.12)) *
            _settings.tiltSensitivity *
            sign;
    final clamped = rawSteer.clamp(-1.0, 1.0);
    _smoothedTiltSteer = _smoothedTiltSteer * 0.65 + clamped * 0.35;

    if (_settings.shakeShockwaveEnabled) {
      final totalMag = math.sqrt(
        sample.accelX * sample.accelX +
            sample.accelY * sample.accelY +
            sample.accelZ * sample.accelZ,
      );
      if ((totalMag - 9.81).abs() > 10.5) {
        final now = DateTime.now();
        if (_lastShakeAt == null ||
            now.difference(_lastShakeAt!).inMilliseconds > 900) {
          _lastShakeAt = now;
          onExternalShockwave?.call();
        }
      }
    }
    notifyListeners();
  }

  Future<bool> setMicEnabled(
    bool enabled, {
    bool requestPermission = true,
  }) async {
    if (!enabled) {
      _micPollTimer?.cancel();
      _micPollTimer = null;
      _micActive = false;
      _micGustActive = false;
      _micLevel = 0.0;
      await _bridge.stopMicMonitor();
      await updateSettings(_settings.copyWith(micGustEnabled: false));
      return false;
    }

    final started =
        await _bridge.startMicMonitor(requestPermission: requestPermission);
    _micActive = started;
    if (started) {
      _micPollTimer?.cancel();
      _micPollTimer = Timer.periodic(
        const Duration(milliseconds: 70),
        (_) => _pollMic(),
      );
      await updateSettings(_settings.copyWith(micGustEnabled: true));
    } else {
      await updateSettings(_settings.copyWith(micGustEnabled: false));
    }
    return started;
  }

  Future<void> _pollMic() async {
    if (!_micActive) return;
    final level = await _bridge.getMicLevel();
    _micLevel = level;
    _micGustActive = level >= 0.24;
    if (level >= 0.72) {
      final now = DateTime.now();
      if (_lastClapAt == null ||
          now.difference(_lastClapAt!).inMilliseconds > 850) {
        _lastClapAt = now;
        onExternalShockwave?.call();
      }
    }
    notifyListeners();
  }

  void handlePhysicsEvents(List<PhysicsEvent> events) {
    for (final event in events) {
      switch (event) {
        case PhysicsEvent.woodBump:
          if (_settings.soundEnabled) {
            _bridge.playTone(freqHz: 240, durationMs: 26);
          }
          if (_settings.hapticsEnabled) {
            _bridge.vibratePulse(durationMs: 14, amplitude: 90);
          }
        case PhysicsEvent.bumperPop:
          if (_settings.soundEnabled) {
            _bridge.playTone(freqHz: 580, durationMs: 42);
          }
          if (_settings.hapticsEnabled) {
            _bridge.vibratePulse(durationMs: 26, amplitude: 170);
          }
        case PhysicsEvent.coinCollect:
          if (_settings.soundEnabled) {
            _bridge.playTone(freqHz: 880, durationMs: 48);
          }
          if (_settings.hapticsEnabled) {
            _bridge.vibratePulse(durationMs: 18, amplitude: 130);
          }
        case PhysicsEvent.crateBreak:
          if (_settings.soundEnabled) {
            _bridge.playTone(freqHz: 320, durationMs: 55);
          }
          if (_settings.hapticsEnabled) {
            _bridge.vibratePulse(durationMs: 36, amplitude: 200);
          }
        case PhysicsEvent.shieldCollect:
          if (_settings.soundEnabled) {
            _bridge.playTone(freqHz: 740, durationMs: 65);
          }
          if (_settings.hapticsEnabled) {
            _bridge.vibratePulse(durationMs: 32, amplitude: 160);
          }
        case PhysicsEvent.shieldSave:
          if (_settings.soundEnabled) {
            _bridge.playTone(freqHz: 460, durationMs: 85);
          }
          if (_settings.hapticsEnabled) {
            _bridge.vibratePulse(durationMs: 55, amplitude: 230);
          }
        case PhysicsEvent.shockwave:
          if (_settings.soundEnabled) {
            _bridge.playTone(freqHz: 390, durationMs: 90);
          }
          if (_settings.hapticsEnabled) {
            _bridge.vibratePulse(durationMs: 48, amplitude: 220);
          }
        case PhysicsEvent.gameOver:
          if (_settings.soundEnabled) {
            _bridge.playTone(freqHz: 175, durationMs: 160);
          }
          if (_settings.hapticsEnabled) {
            _bridge.vibratePulse(durationMs: 90, amplitude: 255);
          }
      }
    }
  }

  /// Records a completed run and unlocks any newly reached Levels + Rare rewards.
  Future<List<String>> recordRunResult({
    required int distanceMeters,
    required int score,
    required int coins,
  }) async {
    final newBestDepth = math.max(_settings.bestDistanceMeters, distanceMeters);
    final newBestScore = math.max(_settings.bestScore, score);

    final unlockedLevels = Set<GameLevel>.from(_settings.unlockedLevels);
    final unlockedSkins = Set<MarbleSkin>.from(_settings.unlockedSkins);
    final unlockedBgs = Set<ToyboxBackground>.from(_settings.unlockedBackgrounds);
    final newlyUnlocked = <String>[];

    for (final level in GameLevel.values) {
      if (newBestDepth >= level.unlockDepthMeters &&
          !unlockedLevels.contains(level)) {
        unlockedLevels.add(level);
        newlyUnlocked.add('Level: ${level.title}');
      }
    }

    for (final skin in MarbleSkin.values) {
      if (skin.unlockLevel != null &&
          unlockedLevels.contains(skin.unlockLevel) &&
          !unlockedSkins.contains(skin)) {
        unlockedSkins.add(skin);
        newlyUnlocked.add('Rare Marble: ${skin.label}');
      }
    }

    for (final bg in ToyboxBackground.values) {
      if (bg.unlockLevel != null &&
          unlockedLevels.contains(bg.unlockLevel) &&
          !unlockedBgs.contains(bg)) {
        unlockedBgs.add(bg);
        newlyUnlocked.add('Rare Background: ${bg.label}');
      }
    }

    final next = _settings.copyWith(
      bestDistanceMeters: newBestDepth,
      bestScore: newBestScore,
      totalCoins: _settings.totalCoins + coins,
      runsPlayed: _settings.runsPlayed + 1,
      unlockedLevels: unlockedLevels,
      unlockedSkins: unlockedSkins,
      unlockedBackgrounds: unlockedBgs,
    );
    await updateSettings(next);
    return newlyUnlocked;
  }

  Future<bool> selectLevel(GameLevel level) async {
    if (!_settings.unlockedLevels.contains(level)) return false;
    await updateSettings(_settings.copyWith(selectedLevel: level));
    return true;
  }

  Future<bool> selectOrUnlockSkin(MarbleSkin skin) async {
    if (_settings.unlockedSkins.contains(skin)) {
      await updateSettings(_settings.copyWith(selectedSkin: skin));
      return true;
    }
    if (skin.isRare || _settings.totalCoins < skin.cost) return false;
    final unlocked = Set<MarbleSkin>.from(_settings.unlockedSkins)..add(skin);
    await updateSettings(
      _settings.copyWith(
        totalCoins: _settings.totalCoins - skin.cost,
        unlockedSkins: unlocked,
        selectedSkin: skin,
      ),
    );
    return true;
  }

  Future<bool> selectOrUnlockBackground(ToyboxBackground bg) async {
    if (_settings.unlockedBackgrounds.contains(bg)) {
      await updateSettings(_settings.copyWith(selectedBackground: bg));
      return true;
    }
    if (bg.isRare || _settings.totalCoins < bg.cost) return false;
    final unlocked =
        Set<ToyboxBackground>.from(_settings.unlockedBackgrounds)..add(bg);
    await updateSettings(
      _settings.copyWith(
        totalCoins: _settings.totalCoins - bg.cost,
        unlockedBackgrounds: unlocked,
        selectedBackground: bg,
      ),
    );
    return true;
  }

  /// Purchases (Lv 0 -> 1) or gradually upgrades an [UpgradeableEffect].
  Future<bool> upgradeEffect(UpgradeableEffect effect) async {
    final current = _settings.effectLevel(effect);
    if (current >= effect.maxLevel) return false;
    final cost = effect.costForNextLevel(current);
    if (_settings.totalCoins < cost) return false;

    final updatedEffects = Map<UpgradeableEffect, int>.from(_settings.effectLevels)
      ..[effect] = current + 1;

    await updateSettings(
      _settings.copyWith(
        totalCoins: _settings.totalCoins - cost,
        effectLevels: updatedEffects,
      ),
    );
    return true;
  }

  Future<void> updateSettings(GameSettings next) async {
    _settings = next;
    _syncMotionListener();
    notifyListeners();
    await _storage.saveSettings(next);
  }

  @override
  void dispose() {
    _motionSub?.cancel();
    _micPollTimer?.cancel();
    _bridge.dispose();
    super.dispose();
  }
}
