import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../game/physics_world.dart';
import '../models/game_settings.dart';
import '../theme/toybox_theme.dart';

/// Renders the customized Toybox background, props, active effects, and marble.
class ToyboxPainter extends CustomPainter {
  ToyboxPainter({
    required this.world,
    required this.skin,
    required this.background,
  });

  final PhysicsWorld world;
  final MarbleSkin skin;
  final ToyboxBackground background;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / PhysicsWorld.arenaWidth;
    final visibleHeight = size.height / scale;

    // 1. Background gradient
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [background.bgTop, background.bgBottom],
        ).createShader(Offset.zero & size),
    );

    canvas.save();
    canvas.scale(scale, scale);

    final seamPaint = Paint()
      ..color = background.seamColor
      ..strokeWidth = 0.04;
    for (double x = 2.0; x < PhysicsWorld.arenaWidth; x += 2.0) {
      canvas.drawLine(Offset(x, 0), Offset(x, visibleHeight), seamPaint);
    }

    final camOffset = world.cameraY;
    final firstMark = (camOffset / 3.0).floor() * 3.0;
    for (double wy = firstMark; wy < camOffset + visibleHeight + 3.0; wy += 3.0) {
      final sy = wy - camOffset;
      canvas.drawLine(
        Offset(PhysicsWorld.wallMargin, sy),
        Offset(PhysicsWorld.arenaWidth - PhysicsWorld.wallMargin, sy),
        Paint()
          ..color = background.seamColor
          ..strokeWidth = 0.03,
      );
    }

    // 2. World-space props
    canvas.save();
    canvas.translate(0, -camOffset);

    if (world.isGusting) {
      final streakCount = 3 + world.gustLevel;
      final windPaint = Paint()
        ..color = ToyboxTheme.windSky.withValues(alpha: 0.38)
        ..strokeWidth = 0.08
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < streakCount; i++) {
        final offset = (i - (streakCount - 1) / 2.0) * 0.26;
        final wx = world.marbleX + offset;
        final wy = world.marbleY + 0.5;
        canvas.drawLine(
          Offset(wx, wy),
          Offset(wx, wy + 0.9 + world.gustLevel * 0.14),
          windPaint,
        );
      }
    }

    // Magnet aura ring when Coin Magnet effect is owned
    if (world.magnetLevel > 0) {
      canvas.drawCircle(
        Offset(world.marbleX, world.marbleY),
        world.magnetRadius,
        Paint()
          ..color = ToyboxTheme.windSky.withValues(alpha: 0.15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.05,
      );
    }

    // Comet Trail effect behind marble
    if (world.trailPoints.length > 1) {
      final total = world.trailPoints.length;
      for (var i = 0; i < total; i++) {
        final pt = world.trailPoints[i];
        final t = (i + 1) / total;
        canvas.drawCircle(
          Offset(pt.x, pt.y),
          PhysicsWorld.marbleRadius * t * 0.82,
          Paint()
            ..color = skin.primaryColor.withValues(alpha: t * 0.42),
        );
      }
    }

    for (final plank in world.planks) {
      _drawPlank(
        canvas,
        plank.x,
        plank.y,
        plank.halfWidth,
        plank.halfHeight,
        plank.angle,
      );
    }

    for (final mill in world.windmills) {
      _drawPlank(
        canvas,
        mill.x,
        mill.y,
        mill.bladeHalfLength,
        mill.bladeHalfThickness,
        mill.angle,
      );
      _drawPlank(
        canvas,
        mill.x,
        mill.y,
        mill.bladeHalfLength,
        mill.bladeHalfThickness,
        mill.angle + math.pi / 2,
      );
      canvas.drawCircle(
        Offset(mill.x, mill.y),
        0.24,
        Paint()..color = ToyboxTheme.brassGold,
      );
      canvas.drawCircle(
        Offset(mill.x, mill.y),
        0.1,
        Paint()..color = background.railEdgeColor,
      );
    }

    for (final crate in world.crates) {
      if (!crate.broken) {
        _drawCrate(canvas, crate);
      }
    }

    for (final bumper in world.bumpers) {
      _drawBumper(canvas, bumper);
    }

    for (final item in world.pickups) {
      if (!item.collected) {
        _drawPickup(canvas, item);
      }
    }

    for (final saw in world.hazards) {
      if (!saw.destroyed) {
        _drawSaw(canvas, saw);
      }
    }

    if (world.shockwaveTimer > 0) {
      final progress = 1.0 - (world.shockwaveTimer / 0.45);
      final ringRadius = 0.4 + progress * (world.shockwaveMaxRadius - 0.3);
      canvas.drawCircle(
        Offset(world.shockwaveOriginX, world.shockwaveOriginY),
        ringRadius,
        Paint()
          ..color = ToyboxTheme.brassBright
              .withValues(alpha: (1.0 - progress).clamp(0.0, 1.0) * 0.88)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.14 + world.shockwaveLevel * 0.02,
      );
    }

    for (final p in world.particles) {
      final alpha = (p.life / p.maxLife).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(p.x, p.y),
        p.size,
        Paint()..color = Color(p.colorValue).withValues(alpha: alpha),
      );
    }

    _drawMarble(canvas);

    canvas.restore();

    // 3. Left & Right frame rails
    final railPaint = Paint()..color = background.railColor;
    final railEdgePaint = Paint()
      ..color = background.railEdgeColor
      ..strokeWidth = 0.06;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, PhysicsWorld.wallMargin, visibleHeight),
      railPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        PhysicsWorld.arenaWidth - PhysicsWorld.wallMargin,
        0,
        PhysicsWorld.wallMargin,
        visibleHeight,
      ),
      railPaint,
    );
    canvas.drawLine(
      const Offset(PhysicsWorld.wallMargin, 0),
      Offset(PhysicsWorld.wallMargin, visibleHeight),
      railEdgePaint,
    );
    canvas.drawLine(
      const Offset(PhysicsWorld.arenaWidth - PhysicsWorld.wallMargin, 0),
      Offset(PhysicsWorld.arenaWidth - PhysicsWorld.wallMargin, visibleHeight),
      railEdgePaint,
    );

    _drawTopCeiling(canvas);

    canvas.restore();
  }

  void _drawPlank(
    Canvas canvas,
    double x,
    double y,
    double halfW,
    double halfH,
    double angle,
  ) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle);

    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: halfW * 2, height: halfH * 2),
      const Radius.circular(0.1),
    );
    canvas.drawRRect(
      rect.shift(const Offset(0, 0.08)),
      Paint()..color = const Color(0x33000000),
    );
    canvas.drawRRect(rect, Paint()..color = background.plankColor);
    canvas.drawRRect(
      rect,
      Paint()
        ..color = background.railEdgeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.05,
    );
    final boltPaint = Paint()..color = ToyboxTheme.brassBright;
    if (halfW > 0.7) {
      canvas.drawCircle(Offset(-halfW + 0.22, 0), 0.07, boltPaint);
      canvas.drawCircle(Offset(halfW - 0.22, 0), 0.07, boltPaint);
    }
    canvas.restore();
  }

  void _drawCrate(Canvas canvas, BalsaCrate crate) {
    final s = crate.halfSize * 2;
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(crate.x, crate.y),
        width: s,
        height: s,
      ),
      const Radius.circular(0.08),
    );
    canvas.drawRRect(rect, Paint()..color = const Color(0xFFD99B52));
    final stroke = Paint()
      ..color = ToyboxTheme.walnutDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.06;
    canvas.drawRRect(rect, stroke);
    canvas.drawLine(
      Offset(crate.x - crate.halfSize + 0.1, crate.y - crate.halfSize + 0.1),
      Offset(crate.x + crate.halfSize - 0.1, crate.y + crate.halfSize - 0.1),
      stroke,
    );
    canvas.drawLine(
      Offset(crate.x + crate.halfSize - 0.1, crate.y - crate.halfSize + 0.1),
      Offset(crate.x - crate.halfSize + 0.1, crate.y + crate.halfSize - 0.1),
      stroke,
    );
  }

  void _drawBumper(Canvas canvas, FeltBumper bumper) {
    final r = bumper.radius * (1.0 + bumper.hitPulse * 0.16);
    canvas.drawCircle(
      Offset(bumper.x, bumper.y + 0.06),
      r,
      Paint()..color = const Color(0x33000000),
    );
    canvas.drawCircle(
      Offset(bumper.x, bumper.y),
      r,
      Paint()..color = ToyboxTheme.feltGreen,
    );
    canvas.drawCircle(
      Offset(bumper.x, bumper.y),
      r * 0.62,
      Paint()..color = ToyboxTheme.brassBright,
    );
    canvas.drawCircle(
      Offset(bumper.x, bumper.y),
      r,
      Paint()
        ..color = ToyboxTheme.walnutDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.06,
    );
  }

  void _drawPickup(Canvas canvas, ToyPickup item) {
    if (item.isShield) {
      canvas.drawCircle(
        Offset(item.x, item.y),
        0.34,
        Paint()..color = ToyboxTheme.windSky.withValues(alpha: 0.22),
      );
      canvas.drawCircle(
        Offset(item.x, item.y),
        0.26,
        Paint()
          ..color = ToyboxTheme.windSky
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.08,
      );
    } else {
      canvas.drawCircle(
        Offset(item.x, item.y),
        0.26,
        Paint()..color = ToyboxTheme.brassBright,
      );
      canvas.drawCircle(
        Offset(item.x, item.y),
        0.13,
        Paint()..color = const Color(0xFFB45309),
      );
      canvas.drawCircle(
        Offset(item.x, item.y),
        0.26,
        Paint()
          ..color = ToyboxTheme.walnutDark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.04,
      );
    }
  }

  void _drawSaw(Canvas canvas, SawHazard saw) {
    canvas.save();
    canvas.translate(saw.x, saw.y);
    canvas.rotate(saw.spinAngle);

    final toothPath = Path();
    const teeth = 10;
    for (var i = 0; i < teeth * 2; i++) {
      final a = i * math.pi / teeth;
      final r = i.isEven ? saw.radius : saw.radius * 0.72;
      final px = math.cos(a) * r;
      final py = math.sin(a) * r;
      if (i == 0) {
        toothPath.moveTo(px, py);
      } else {
        toothPath.lineTo(px, py);
      }
    }
    toothPath.close();

    canvas.drawPath(toothPath, Paint()..color = ToyboxTheme.hazardRed);
    canvas.drawCircle(
      Offset.zero,
      saw.radius * 0.34,
      Paint()..color = ToyboxTheme.walnutDark,
    );
    canvas.restore();
  }

  void _drawMarble(Canvas canvas) {
    final blinkSkip = world.invulnerableTimer > 0 &&
        ((world.invulnerableTimer * 12).floor() % 2 == 0);
    if (blinkSkip) return;

    canvas.save();
    canvas.translate(world.marbleX, world.marbleY);

    if (world.hasShield) {
      canvas.drawCircle(
        Offset.zero,
        PhysicsWorld.marbleRadius + 0.14,
        Paint()..color = ToyboxTheme.windSky.withValues(alpha: 0.25),
      );
      canvas.drawCircle(
        Offset.zero,
        PhysicsWorld.marbleRadius + 0.14,
        Paint()
          ..color = ToyboxTheme.windSky
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.06,
      );
    }

    final sx = 1.0 + world.squash * 0.18;
    final sy = 1.0 - world.squash * 0.15;
    canvas.scale(sx, sy);

    final r = PhysicsWorld.marbleRadius;
    canvas.drawCircle(
      const Offset(0.04, 0.07),
      r,
      Paint()..color = const Color(0x40000000),
    );

    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            skin.highlightColor,
            skin.primaryColor,
            skin.shadowColor,
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );

    canvas.save();
    canvas.rotate(world.marbleAngle);
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: r * 0.68),
      0.2,
      1.6,
      false,
      Paint()
        ..color = skin.highlightColor.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.07
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..color = ToyboxTheme.walnutDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.05,
    );
    canvas.restore();
  }

  void _drawTopCeiling(Canvas canvas) {
    canvas.drawRect(
      Rect.fromLTWH(
        PhysicsWorld.wallMargin,
        0,
        PhysicsWorld.arenaWidth - PhysicsWorld.wallMargin * 2,
        0.38,
      ),
      Paint()..color = background.railEdgeColor,
    );
    final spikePaint = Paint()..color = ToyboxTheme.hazardRed;
    for (double x = PhysicsWorld.wallMargin + 0.15;
        x < PhysicsWorld.arenaWidth - PhysicsWorld.wallMargin - 0.15;
        x += 0.5) {
      final path = Path()
        ..moveTo(x, 0.36)
        ..lineTo(x + 0.25, 0.62)
        ..lineTo(x + 0.5, 0.36)
        ..close();
      canvas.drawPath(path, spikePaint);
    }
  }

  @override
  bool shouldRepaint(covariant ToyboxPainter oldDelegate) => true;
}
