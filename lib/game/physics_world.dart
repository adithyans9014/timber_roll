import 'dart:math' as math;

import '../models/game_settings.dart';

double _hypot(double dx, double dy) => math.sqrt(dx * dx + dy * dy);

/// Tactile sound/haptic events emitted by the physics simulation.
enum PhysicsEvent {
  woodBump,
  bumperPop,
  coinCollect,
  crateBreak,
  shieldCollect,
  shieldSave,
  shockwave,
  gameOver,
}

/// Solid or angled wooden shelf.
class PlankObstacle {
  PlankObstacle({
    required this.x,
    required this.y,
    required this.halfWidth,
    required this.halfHeight,
    required this.angle,
  });

  double x;
  double y;
  final double halfWidth;
  final double halfHeight;
  final double angle;
}

/// Breakable wooden crate (shatters on fast impact or Shockwave Pulse).
class BalsaCrate {
  BalsaCrate({
    required this.x,
    required this.y,
    this.halfSize = 0.52,
    this.broken = false,
  });

  double x;
  double y;
  final double halfSize;
  bool broken;
}

/// Bouncy felt pinball peg.
class FeltBumper {
  FeltBumper({
    required this.x,
    required this.y,
    this.radius = 0.56,
  });

  final double x;
  final double y;
  final double radius;
  double hitPulse = 0.0;
}

/// Rotating 2-blade wooden toy windmill.
class WindmillObstacle {
  WindmillObstacle({
    required this.x,
    required this.y,
    this.bladeHalfLength = 1.65,
    this.bladeHalfThickness = 0.16,
    this.angle = 0.0,
    this.angularSpeed = 1.8,
  });

  final double x;
  final double y;
  final double bladeHalfLength;
  final double bladeHalfThickness;
  double angle;
  final double angularSpeed;
}

/// Red-painted hazard sawblade.
class SawHazard {
  SawHazard({
    required this.x,
    required this.y,
    this.radius = 0.44,
    this.patrolAmp = 0.0,
    this.patrolSpeed = 1.5,
    this.phase = 0.0,
    this.destroyed = false,
  }) : patrolOriginX = x;

  double x;
  double y;
  final double radius;
  final double patrolOriginX;
  final double patrolAmp;
  final double patrolSpeed;
  final double phase;
  double spinAngle = 0.0;
  bool destroyed;
}

/// Collectible brass gear coin or shield ring.
class ToyPickup {
  ToyPickup({
    required this.x,
    required this.y,
    required this.isShield,
    this.collected = false,
  });

  double x;
  double y;
  final bool isShield;
  bool collected;
}

/// Wood splinter / sparkle burst particle.
class ToyParticle {
  ToyParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.life,
    required this.maxLife,
    required this.colorValue,
    required this.size,
  });

  double x;
  double y;
  double vx;
  double vy;
  double life;
  final double maxLife;
  final int colorValue;
  final double size;
}

/// Pure-Dart 2D endless wooden toybox physics world with level & effect upgrades.
class PhysicsWorld {
  PhysicsWorld({int? seed}) : _random = math.Random(seed);

  static const double arenaWidth = 10.0;
  static const double wallMargin = 0.45;
  static const double marbleRadius = 0.36;

  final math.Random _random;

  // Active level & upgrade levels for the run
  GameLevel activeLevel = GameLevel.birchToybox;
  int trailLevel = 0;
  int magnetLevel = 0;
  int shockwaveLevel = 0;
  int gustLevel = 0;

  // Marble kinematics
  double marbleX = 5.0;
  double marbleY = 3.2;
  double vx = 0.0;
  double vy = 0.0;
  double marbleAngle = 0.0;
  double squash = 0.0;

  // Camera & progression
  double cameraY = 0.0;
  double maxReachedY = 3.2;
  double elapsedTime = 0.0;
  int bonusScore = 0;
  int coinsCollected = 0;
  bool hasShield = false;
  double invulnerableTimer = 0.0;
  bool isGameOver = false;

  // Ability meters
  double gustEnergy = 1.0; // 0..1
  bool isGusting = false;
  double shockwaveCooldown = 0.0;
  double shockwaveTimer = 0.0;
  double shockwaveOriginX = 5.0;
  double shockwaveOriginY = 3.2;

  final List<({double x, double y})> trailPoints = [];

  double _nextSpawnY = 6.2;
  int _chunkIndex = 0;
  double _lastBumpSfxTime = -1.0;

  final List<PlankObstacle> planks = [];
  final List<BalsaCrate> crates = [];
  final List<FeltBumper> bumpers = [];
  final List<WindmillObstacle> windmills = [];
  final List<SawHazard> hazards = [];
  final List<ToyPickup> pickups = [];
  final List<ToyParticle> particles = [];

  int get distanceMeters =>
      ((maxReachedY - 3.2).clamp(0.0, 999999.0) * 1.4).floor();

  int get totalScore {
    final base = distanceMeters * 2 + bonusScore;
    final trailMult = 1.0 + trailLevel * 0.05;
    return (base * trailMult).round();
  }

  double get shockwaveMaxRadius => 3.4 + shockwaveLevel * 0.65;
  double get shockwaveCooldownDuration =>
      (2.6 - shockwaveLevel * 0.25).clamp(1.2, 2.6);
  double get magnetRadius =>
      magnetLevel <= 0 ? 0.0 : 1.2 + magnetLevel * 0.65;

  void reset({
    GameLevel level = GameLevel.birchToybox,
    int trailLv = 0,
    int magnetLv = 0,
    int shockwaveLv = 0,
    int gustLv = 0,
  }) {
    activeLevel = level;
    trailLevel = trailLv;
    magnetLevel = magnetLv;
    shockwaveLevel = shockwaveLv;
    gustLevel = gustLv;

    marbleX = 5.0;
    marbleY = 3.2;
    vx = 0.0;
    vy = 0.0;
    marbleAngle = 0.0;
    squash = 0.0;
    cameraY = 0.0;
    maxReachedY = 3.2;
    elapsedTime = 0.0;
    bonusScore = 0;
    coinsCollected = 0;
    hasShield = false;
    invulnerableTimer = 0.0;
    isGameOver = false;
    gustEnergy = 1.0;
    isGusting = false;
    shockwaveCooldown = 0.0;
    shockwaveTimer = 0.0;
    _nextSpawnY = 6.2;
    _chunkIndex = 0;
    _lastBumpSfxTime = -1.0;

    planks.clear();
    crates.clear();
    bumpers.clear();
    windmills.clear();
    hazards.clear();
    pickups.clear();
    particles.clear();
    trailPoints.clear();

    planks.add(
      PlankObstacle(
        x: 3.4,
        y: 5.0,
        halfWidth: 2.3,
        halfHeight: 0.22,
        angle: 0.16,
      ),
    );
    pickups.add(ToyPickup(x: 4.5, y: 4.2, isShield: false));

    while (_nextSpawnY < 28.0) {
      _spawnNextChunk();
    }
  }

  /// Triggers an expanding Shockwave Pulse scaled by [shockwaveLevel].
  bool triggerShockwave(List<PhysicsEvent> events) {
    if (isGameOver || shockwaveCooldown > 0.0) return false;
    shockwaveCooldown = shockwaveCooldownDuration;
    shockwaveTimer = 0.45;
    shockwaveOriginX = marbleX;
    shockwaveOriginY = marbleY;
    events.add(PhysicsEvent.shockwave);

    final pulseRadius = shockwaveMaxRadius;
    for (final crate in crates) {
      if (crate.broken) continue;
      final dist = _hypot(crate.x - marbleX, crate.y - marbleY);
      if (dist <= pulseRadius) {
        crate.broken = true;
        bonusScore += 10;
        _spawnBurst(crate.x, crate.y, 0xFFD97706, count: 10);
        events.add(PhysicsEvent.crateBreak);
      }
    }

    for (final saw in hazards) {
      if (saw.destroyed) continue;
      final dist = _hypot(saw.x - marbleX, saw.y - marbleY);
      if (dist <= pulseRadius) {
        saw.destroyed = true;
        bonusScore += 15;
        _spawnBurst(saw.x, saw.y, 0xFFEF4444, count: 12);
      }
    }

    return true;
  }

  List<PhysicsEvent> step(
    double dtSeconds, {
    required double steerInput,
    required bool gustRequested,
    double speedMultiplier = 1.0,
  }) {
    final events = <PhysicsEvent>[];
    if (isGameOver) return events;

    final dt = dtSeconds.clamp(0.0, 0.033);
    final effectiveSpeed = speedMultiplier * activeLevel.speedFactor;
    elapsedTime += dt;
    if (invulnerableTimer > 0) {
      invulnerableTimer = math.max(0.0, invulnerableTimer - dt);
    }
    if (shockwaveCooldown > 0) {
      shockwaveCooldown = math.max(0.0, shockwaveCooldown - dt);
    }
    if (shockwaveTimer > 0) {
      shockwaveTimer = math.max(0.0, shockwaveTimer - dt);
    }
    if (squash > 0) {
      squash = math.max(0.0, squash - dt * 4.5);
    }

    // Wind gust energy upgraded by gustLevel
    final drainRate = 0.65 * (1.0 - gustLevel * 0.08);
    final rechargeRate = 0.36 + gustLevel * 0.08;
    isGusting = gustRequested && gustEnergy > 0.04;
    if (isGusting) {
      gustEnergy = math.max(0.0, gustEnergy - dt * drainRate);
    } else {
      gustEnergy = math.min(1.0, gustEnergy + dt * rechargeRate);
    }

    const substeps = 2;
    final subDt = dt / substeps;
    final clampedSteer = steerInput.clamp(-1.0, 1.0);

    for (var s = 0; s < substeps; s++) {
      vy += 17.2 * effectiveSpeed * subDt;
      vx += clampedSteer * 29.0 * effectiveSpeed * subDt;

      if (isGusting) {
        vy -= (38.0 + gustLevel * 4.5) * subDt;
      }

      vx *= math.pow(0.45, subDt).toDouble();
      vx = vx.clamp(-9.8, 9.8);
      vy = vy.clamp(-12.0, 14.5 * effectiveSpeed);

      marbleX += vx * subDt;
      marbleY += vy * subDt;
      marbleAngle += (vx / marbleRadius) * subDt;

      final minX = wallMargin + marbleRadius;
      final maxX = arenaWidth - wallMargin - marbleRadius;
      if (marbleX < minX) {
        marbleX = minX;
        if (vx < -2.2) _emitBump(events);
        vx = vx.abs() * 0.45;
      } else if (marbleX > maxX) {
        marbleX = maxX;
        if (vx > 2.2) _emitBump(events);
        vx = -vx.abs() * 0.45;
      }

      final windBoost = isGusting ? 2.4 : 1.0;
      for (final mill in windmills) {
        mill.angle += mill.angularSpeed * windBoost * subDt;
      }
      for (final saw in hazards) {
        if (saw.destroyed) continue;
        saw.spinAngle += 5.0 * subDt;
        if (saw.patrolAmp > 0) {
          saw.x = saw.patrolOriginX +
              math.sin(elapsedTime * saw.patrolSpeed + saw.phase) *
                  saw.patrolAmp;
        }
      }

      for (final plank in planks) {
        _resolveBoxCollision(
          boxX: plank.x,
          boxY: plank.y,
          halfW: plank.halfWidth,
          halfH: plank.halfHeight,
          angle: plank.angle,
          restitution: 0.34,
          events: events,
        );
      }

      for (final crate in crates) {
        if (crate.broken) continue;
        final hitSpeed = _hypot(vx, vy);
        final hit = _resolveBoxCollision(
          boxX: crate.x,
          boxY: crate.y,
          halfW: crate.halfSize,
          halfH: crate.halfSize,
          angle: 0,
          restitution: 0.28,
          events: events,
        );
        if (hit && hitSpeed >= 8.2) {
          crate.broken = true;
          bonusScore += 10;
          _spawnBurst(crate.x, crate.y, 0xFFD97706, count: 10);
          events.add(PhysicsEvent.crateBreak);
        }
      }

      for (final mill in windmills) {
        for (final offsetAngle in [0.0, math.pi / 2]) {
          _resolveBoxCollision(
            boxX: mill.x,
            boxY: mill.y,
            halfW: mill.bladeHalfLength,
            halfH: mill.bladeHalfThickness,
            angle: mill.angle + offsetAngle,
            restitution: 0.55,
            events: events,
          );
        }
      }

      for (final bumper in bumpers) {
        if (bumper.hitPulse > 0) {
          bumper.hitPulse = math.max(0.0, bumper.hitPulse - subDt * 4.0);
        }
        final dx = marbleX - bumper.x;
        final dy = marbleY - bumper.y;
        final dist = _hypot(dx, dy);
        final minDist = marbleRadius + bumper.radius;
        if (dist < minDist && dist > 0.0001) {
          final nx = dx / dist;
          final ny = dy / dist;
          marbleX = bumper.x + nx * minDist;
          marbleY = bumper.y + ny * minDist;
          final speed = math.max(_hypot(vx, vy), 6.2);
          vx = nx * speed * 1.08;
          vy = ny * speed * 1.08 - 2.0;
          bumper.hitPulse = 1.0;
          squash = 1.0;
          bonusScore += 5;
          _spawnBurst(
            bumper.x + nx * bumper.radius,
            bumper.y + ny * bumper.radius,
            0xFF16A34A,
            count: 6,
          );
          events.add(PhysicsEvent.bumperPop);
        }
      }

      // Coin Magnet attraction + pickup collection
      final mRadius = magnetRadius;
      for (final item in pickups) {
        if (item.collected) continue;
        final dx = marbleX - item.x;
        final dy = marbleY - item.y;
        final dist = _hypot(dx, dy);

        if (mRadius > 0 && dist <= mRadius && dist > 0.01) {
          final pull = (4.5 + magnetLevel * 2.2) * subDt;
          item.x += (dx / dist) * pull;
          item.y += (dy / dist) * pull;
        }

        if (dist <= marbleRadius + 0.44) {
          item.collected = true;
          if (item.isShield) {
            hasShield = true;
            bonusScore += 15;
            _spawnBurst(item.x, item.y, 0xFF0EA5E9, count: 10);
            events.add(PhysicsEvent.shieldCollect);
          } else {
            coinsCollected += activeLevel.coinMultiplier;
            bonusScore += 10 * activeLevel.coinMultiplier;
            _spawnBurst(item.x, item.y, 0xFFFBBF24, count: 7);
            events.add(PhysicsEvent.coinCollect);
          }
        }
      }

      if (invulnerableTimer <= 0) {
        for (final saw in hazards) {
          if (saw.destroyed) continue;
          final dist = _hypot(marbleX - saw.x, marbleY - saw.y);
          if (dist < marbleRadius + saw.radius * 0.88) {
            if (hasShield) {
              hasShield = false;
              invulnerableTimer = 1.1;
              saw.destroyed = true;
              vy = -5.0;
              _spawnBurst(saw.x, saw.y, 0xFF0EA5E9, count: 12);
              events.add(PhysicsEvent.shieldSave);
            } else {
              isGameOver = true;
              _spawnBurst(marbleX, marbleY, 0xFFDC2626, count: 18);
              events.add(PhysicsEvent.gameOver);
              return events;
            }
          }
        }
      }
    }

    // Comet trail tracking
    if (trailLevel > 0) {
      trailPoints.add((x: marbleX, y: marbleY));
      final maxLen = 8 + trailLevel * 4;
      while (trailPoints.length > maxLen) {
        trailPoints.removeAt(0);
      }
    } else if (trailPoints.isNotEmpty) {
      trailPoints.clear();
    }

    if (marbleY > maxReachedY) {
      maxReachedY = marbleY;
    }

    final difficultyRamp = 1.0 + (distanceMeters / 350.0).clamp(0.0, 0.75);
    final minScroll = 1.45 * effectiveSpeed * difficultyRamp;
    cameraY = math.max(cameraY + minScroll * dt, marbleY - 5.2);

    final ceilingY = cameraY + 0.45;
    if (marbleY - marbleRadius <= ceilingY) {
      if (hasShield) {
        hasShield = false;
        invulnerableTimer = 1.1;
        marbleY = ceilingY + marbleRadius + 0.35;
        vy = 7.5;
        events.add(PhysicsEvent.shieldSave);
      } else if (invulnerableTimer <= 0) {
        isGameOver = true;
        _spawnBurst(marbleX, marbleY, 0xFFDC2626, count: 18);
        events.add(PhysicsEvent.gameOver);
        return events;
      }
    }

    while (_nextSpawnY < cameraY + 24.0) {
      _spawnNextChunk();
    }
    _pruneAbove(cameraY - 6.0);
    _updateParticles(dt);

    return events;
  }

  bool _resolveBoxCollision({
    required double boxX,
    required double boxY,
    required double halfW,
    required double halfH,
    required double angle,
    required double restitution,
    required List<PhysicsEvent> events,
  }) {
    final cosA = math.cos(-angle);
    final sinA = math.sin(-angle);
    final relX = marbleX - boxX;
    final relY = marbleY - boxY;

    final localX = relX * cosA - relY * sinA;
    final localY = relX * sinA + relY * cosA;

    final closestX = localX.clamp(-halfW, halfW);
    final closestY = localY.clamp(-halfH, halfH);

    final dx = localX - closestX;
    final dy = localY - closestY;
    final distSq = dx * dx + dy * dy;

    if (distSq >= marbleRadius * marbleRadius) return false;

    double localNx;
    double localNy;
    double penetration;

    if (distSq > 0.000001) {
      final dist = math.sqrt(distSq);
      localNx = dx / dist;
      localNy = dy / dist;
      penetration = marbleRadius - dist;
    } else {
      final overlapX = halfW - localX.abs();
      final overlapY = halfH - localY.abs();
      if (overlapX < overlapY) {
        localNx = localX >= 0 ? 1.0 : -1.0;
        localNy = 0.0;
        penetration = overlapX + marbleRadius;
      } else {
        localNx = 0.0;
        localNy = localY >= 0 ? 1.0 : -1.0;
        penetration = overlapY + marbleRadius;
      }
    }

    final cosW = math.cos(angle);
    final sinW = math.sin(angle);
    final nx = localNx * cosW - localNy * sinW;
    final ny = localNx * sinW + localNy * cosW;

    marbleX += nx * penetration;
    marbleY += ny * penetration;

    final vn = vx * nx + vy * ny;
    if (vn < 0) {
      if (vn < -2.6) {
        squash = ((-vn) / 11.0).clamp(0.25, 1.0);
        _emitBump(events);
      }
      vx -= (1.0 + restitution) * vn * nx;
      vy -= (1.0 + restitution) * vn * ny;
    }
    return true;
  }

  void _emitBump(List<PhysicsEvent> events) {
    if (elapsedTime - _lastBumpSfxTime >= 0.09) {
      _lastBumpSfxTime = elapsedTime;
      events.add(PhysicsEvent.woodBump);
    }
  }

  void _spawnNextChunk() {
    final y = _nextSpawnY;
    final pattern = _chunkIndex % 4;
    final difficulty = (_chunkIndex / 25.0).clamp(0.0, 1.0);
    final levelSpeedBoost = activeLevel.speedFactor;

    switch (pattern) {
      case 0:
        final leftGap = _random.nextBool();
        planks.add(
          PlankObstacle(
            x: leftGap ? 6.7 : 3.3,
            y: y,
            halfWidth: 2.35,
            halfHeight: 0.2,
            angle: leftGap ? -0.18 : 0.18,
          ),
        );
        pickups.add(
          ToyPickup(
            x: leftGap ? 2.2 : 7.8,
            y: y + 0.1,
            isShield: false,
          ),
        );
        planks.add(
          PlankObstacle(
            x: leftGap ? 3.1 : 6.9,
            y: y + 2.3,
            halfWidth: 2.2,
            halfHeight: 0.2,
            angle: leftGap ? 0.16 : -0.16,
          ),
        );
        pickups.add(ToyPickup(x: 5.0, y: y + 1.2, isShield: false));
      case 1:
        bumpers.add(FeltBumper(x: 2.9, y: y + 0.2));
        bumpers.add(FeltBumper(x: 7.1, y: y + 0.2));
        bumpers.add(FeltBumper(x: 5.0, y: y + 1.8));
        crates.add(BalsaCrate(x: 5.0, y: y - 0.1));
        pickups.add(ToyPickup(x: 5.0, y: y + 0.85, isShield: false));
        if (_chunkIndex > 2 &&
            _random.nextDouble() < 0.45 + difficulty * 0.4) {
          hazards.add(
            SawHazard(
              x: 5.0,
              y: y + 3.1,
              patrolAmp: 2.2,
              patrolSpeed: (1.4 + difficulty) * levelSpeedBoost,
              phase: _chunkIndex.toDouble(),
            ),
          );
        }
      case 2:
        windmills.add(
          WindmillObstacle(
            x: 5.0,
            y: y + 1.1,
            angularSpeed:
                (_random.nextBool() ? 1.85 : -1.85) * levelSpeedBoost,
          ),
        );
        planks.add(
          PlankObstacle(
            x: 1.9,
            y: y + 2.2,
            halfWidth: 1.25,
            halfHeight: 0.19,
            angle: 0.22,
          ),
        );
        planks.add(
          PlankObstacle(
            x: 8.1,
            y: y + 2.2,
            halfWidth: 1.25,
            halfHeight: 0.19,
            angle: -0.22,
          ),
        );
        pickups.add(
          ToyPickup(
            x: _random.nextBool() ? 2.1 : 7.9,
            y: y + 1.1,
            isShield: _chunkIndex % 7 == 2 && !hasShield,
          ),
        );
      case 3:
        planks.add(
          PlankObstacle(
            x: 2.2,
            y: y + 0.3,
            halfWidth: 1.5,
            halfHeight: 0.2,
            angle: 0.12,
          ),
        );
        planks.add(
          PlankObstacle(
            x: 7.8,
            y: y + 0.3,
            halfWidth: 1.5,
            halfHeight: 0.2,
            angle: -0.12,
          ),
        );
        crates.add(BalsaCrate(x: 5.0, y: y + 0.3));
        hazards.add(
          SawHazard(
            x: _random.nextBool() ? 2.6 : 7.4,
            y: y + 2.3,
            patrolAmp: 1.2,
            patrolSpeed: (1.7 + difficulty * 0.8) * levelSpeedBoost,
          ),
        );
        pickups.add(ToyPickup(x: 5.0, y: y + 1.8, isShield: false));
        if (activeLevel != GameLevel.birchToybox) {
          pickups.add(ToyPickup(x: 5.0, y: y - 0.6, isShield: false));
        }
    }

    _chunkIndex++;
    _nextSpawnY += 4.6;
  }

  void _spawnBurst(double x, double y, int colorValue, {int count = 8}) {
    for (var i = 0; i < count; i++) {
      final angle = _random.nextDouble() * math.pi * 2;
      final speed = 1.5 + _random.nextDouble() * 4.5;
      final life = 0.3 + _random.nextDouble() * 0.35;
      particles.add(
        ToyParticle(
          x: x,
          y: y,
          vx: math.cos(angle) * speed,
          vy: math.sin(angle) * speed,
          life: life,
          maxLife: life,
          colorValue: colorValue,
          size: 0.08 + _random.nextDouble() * 0.09,
        ),
      );
    }
  }

  void _updateParticles(double dt) {
    for (final p in particles) {
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy += 8.0 * dt;
      p.life -= dt;
    }
    particles.removeWhere((p) => p.life <= 0);
  }

  void _pruneAbove(double cutoffY) {
    planks.removeWhere((p) => p.y < cutoffY);
    crates.removeWhere((c) => c.broken || c.y < cutoffY);
    bumpers.removeWhere((b) => b.y < cutoffY);
    windmills.removeWhere((w) => w.y < cutoffY);
    hazards.removeWhere((h) => h.destroyed || h.y < cutoffY);
    pickups.removeWhere((p) => p.collected || p.y < cutoffY);
  }
}
