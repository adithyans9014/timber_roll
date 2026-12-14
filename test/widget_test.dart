import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timber_roll/game/physics_world.dart';
import 'package:timber_roll/main.dart';
import 'package:timber_roll/models/game_settings.dart';
import 'package:timber_roll/services/platform_bridge.dart';
import 'package:timber_roll/services/storage_service.dart';
import 'package:timber_roll/state/game_provider.dart';

class FakeStorage implements GameStorage {
  GameSettings stored = const GameSettings();

  @override
  Future<GameSettings> loadSettings() async => stored;

  @override
  Future<void> saveSettings(GameSettings settings) async {
    stored = settings;
  }
}

class FakePlatformBridge implements PlatformBridge {
  final _motionController = StreamController<MotionSample>.broadcast();
  int tonesPlayed = 0;
  int vibrations = 0;
  bool micRunning = false;
  double mockMicLevel = 0.0;

  void emitMotion(MotionSample sample) => _motionController.add(sample);

  @override
  Stream<MotionSample> get motionStream => _motionController.stream;

  @override
  bool get supportsMicSensor => true;

  @override
  bool get supportsMotionSensors => true;

  @override
  Future<bool> hasSensorHardware() async => true;

  @override
  Future<bool> startMicMonitor({required bool requestPermission}) async {
    micRunning = true;
    return true;
  }

  @override
  Future<void> stopMicMonitor() async {
    micRunning = false;
  }

  @override
  Future<double> getMicLevel() async => mockMicLevel;

  @override
  Future<void> playTone({required int freqHz, int durationMs = 45}) async {
    tonesPlayed++;
  }

  @override
  Future<void> vibratePulse({int durationMs = 25, int amplitude = 140}) async {
    vibrations++;
  }

  @override
  void dispose() {
    _motionController.close();
  }
}

void main() {
  group('PhysicsWorld', () {
    test('marble accelerates with gravity, steers, gusts, and advances distance',
        () {
      final world = PhysicsWorld(seed: 12)..reset();
      final startX = world.marbleX;
      final startY = world.marbleY;

      for (var i = 0; i < 30; i++) {
        world.step(1 / 60, steerInput: 1.0, gustRequested: false);
      }

      expect(world.marbleX, greaterThan(startX));
      expect(world.marbleY, greaterThan(startY));
      expect(world.distanceMeters, greaterThan(0));

      final energyBeforeGust = world.gustEnergy;
      world.step(1 / 60, steerInput: 0.0, gustRequested: true);
      expect(world.gustEnergy, lessThan(energyBeforeGust));
    });

    test('Shockwave Pulse shatters nearby BalsaCrate and awards bonus points',
        () {
      final world = PhysicsWorld(seed: 3)
        ..reset(shockwaveLv: 3);
      final crate = BalsaCrate(x: world.marbleX + 4.2, y: world.marbleY);
      world.crates.add(crate);

      final events = <PhysicsEvent>[];
      final fired = world.triggerShockwave(events);
      expect(fired, isTrue);
      expect(crate.broken, isTrue);
      expect(world.bonusScore, greaterThanOrEqualTo(10));
      expect(events, contains(PhysicsEvent.shockwave));
      expect(events, contains(PhysicsEvent.crateBreak));
    });

    test('Gear Magnet pulls nearby coins toward marble', () {
      final world = PhysicsWorld(seed: 7)..reset(magnetLv: 4);
      final coin = ToyPickup(
        x: world.marbleX + 2.2,
        y: world.marbleY,
        isShield: false,
      );
      world.pickups.add(coin);

      final beforeX = coin.x;
      world.step(1 / 60, steerInput: 0.0, gustRequested: false);
      expect(coin.x, lessThan(beforeX));
    });

    test('Shield absorbs one hazard collision before game over', () {
      final world = PhysicsWorld(seed: 5)..reset();
      world.hasShield = true;
      world.hazards.add(SawHazard(x: world.marbleX, y: world.marbleY));

      final events = world.step(1 / 60, steerInput: 0.0, gustRequested: false);
      expect(world.isGameOver, isFalse);
      expect(world.hasShield, isFalse);
      expect(events, contains(PhysicsEvent.shieldSave));
    });
  });

  group('Shop, Upgrades & Level Rewards', () {
    test('Effect upgrade costs scale gradually and persist across JSON',
        () async {
      final storage = FakeStorage()
        ..stored = const GameSettings(totalCoins: 500);
      final provider = GameProvider(
        storage: storage,
        platformBridge: FakePlatformBridge(),
      );
      await provider.initialize();

      final lv0Cost = UpgradeableEffect.cometTrail.costForNextLevel(0);
      final lv1Cost = UpgradeableEffect.cometTrail.costForNextLevel(1);
      final lv2Cost = UpgradeableEffect.cometTrail.costForNextLevel(2);
      expect(lv1Cost, greaterThan(lv0Cost));
      expect(lv2Cost, greaterThan(lv1Cost));

      expect(await provider.upgradeEffect(UpgradeableEffect.cometTrail), isTrue);
      expect(provider.settings.effectLevel(UpgradeableEffect.cometTrail), 1);
      expect(provider.settings.totalCoins, 500 - lv0Cost);

      expect(await provider.upgradeEffect(UpgradeableEffect.cometTrail), isTrue);
      expect(provider.settings.effectLevel(UpgradeableEffect.cometTrail), 2);
      expect(provider.settings.totalCoins, 500 - lv0Cost - lv1Cost);

      final roundTripped = GameSettings.fromJson(storage.stored.toJson());
      expect(roundTripped.effectLevel(UpgradeableEffect.cometTrail), 2);
    });

    test('Background purchase & Level milestones unlock Rare rewards', () async {
      final storage = FakeStorage()
        ..stored = const GameSettings(totalCoins: 100);
      final provider = GameProvider(
        storage: storage,
        platformBridge: FakePlatformBridge(),
      );
      await provider.initialize();

      // Rare background locked before milestone
      expect(
        await provider.selectOrUnlockBackground(ToyboxBackground.midnightWorkshop),
        isFalse,
      );

      // Buy standard background
      expect(
        await provider.selectOrUnlockBackground(ToyboxBackground.sageFelt),
        isTrue,
      );
      expect(provider.settings.selectedBackground, ToyboxBackground.sageFelt);
      expect(provider.settings.totalCoins, 65);

      // Reach 230 m -> unlocks Pine Canopy + Clockwork Foundry + Rare items!
      final unlocked = await provider.recordRunResult(
        distanceMeters: 230,
        score: 520,
        coins: 20,
      );

      expect(unlocked, isNotEmpty);
      expect(
        provider.settings.unlockedLevels,
        containsAll([GameLevel.pineCanopy, GameLevel.clockworkFoundry]),
      );
      expect(
        provider.settings.unlockedSkins,
        containsAll([MarbleSkin.amberHoney, MarbleSkin.clockworkCopper]),
      );
      expect(
        provider.settings.unlockedBackgrounds,
        contains(ToyboxBackground.midnightWorkshop),
      );
    });

    test('Motion stream steers marble and triggers shake shockwave', () async {
      final bridge = FakePlatformBridge();
      final provider = GameProvider(
        storage: FakeStorage(),
        platformBridge: bridge,
      );
      await provider.initialize();

      var shockwaves = 0;
      provider.onExternalShockwave = () => shockwaves++;

      bridge.emitMotion(
        const MotionSample(accelX: -22.0, accelY: 0, accelZ: 9.8, gyroY: 0),
      );
      await Future<void>.delayed(Duration.zero);

      expect(provider.tiltSteer, greaterThan(0));
      expect(shockwaves, 1);
    });
  });

  group('UI Widgets', () {
    testWidgets('Workshop tabs, Upgrades, Controls, and GameScreen render cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final provider = GameProvider(
        storage: FakeStorage()..stored = const GameSettings(totalCoins: 120),
        platformBridge: FakePlatformBridge(),
      );
      await provider.initialize();

      await tester.pumpWidget(TimberRollApp(provider: provider));
      await tester.pump();

      expect(find.text('TIMBER ROLL'), findsOneWidget);

      await tester.tap(find.text('Workshop'));
      await tester.pumpAndSettle();
      expect(find.text('Toybox Workshop'), findsOneWidget);
      expect(find.text('Themes'), findsOneWidget);
      expect(find.text('Effects'), findsOneWidget);
      expect(find.text('Levels'), findsOneWidget);

      await tester.tap(find.text('Effects'));
      await tester.pumpAndSettle();
      expect(find.text('Comet Trail'), findsOneWidget);
      await tester.tap(find.text('Buy 25 🪙'));
      await tester.pumpAndSettle();
      expect(provider.settings.effectLevel(UpgradeableEffect.cometTrail), 1);
      expect(
        find.text('Up ${UpgradeableEffect.cometTrail.costForNextLevel(1)} 🪙'),
        findsOneWidget,
      );

      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.text('PLAY ENDLESS RUN'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('LEFT'), findsOneWidget);
      expect(find.text('RIGHT'), findsOneWidget);
      expect(find.text('PULSE'), findsOneWidget);
    });
  });
}
