import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/game_state.dart';
import '../models/sector_data.dart';
import '../services/save_service.dart';
import 'game_engine.dart';

class GameRenderer extends CustomPainter {
  final GameEngine engine;
  final ui.Image? bgImage;
  final Map<String, ui.Image> heroSprites;

  GameRenderer({
    required this.engine,
    required this.bgImage,
    this.heroSprites = const {},
  }) : super(repaint: engine);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final quality = SaveService.instance.settings.graphicsQuality;
    final sector = engine.sector;
    final scale = size.height / sector.worldHeight;
    final viewWorldW = size.width / scale;

    // 1. Deep void backdrop
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF05080F),
    );

    // 2. 2.5D Parallax High-Res Sector Backdrop (seamless tiled mirror for smooth scrolling)
    if (bgImage != null) {
      final imgW = bgImage!.width.toDouble();
      final imgH = bgImage!.height.toDouble();
      final drawH = size.height;
      final drawW = drawH * (imgW / imgH);
      final parallaxX = -(engine.camX * scale * 0.22) % drawW;

      for (double x = parallaxX - drawW; x < size.width + drawW; x += drawW) {
        canvas.drawImageRect(
          bgImage!,
          Rect.fromLTWH(0, 0, imgW, imgH),
          Rect.fromLTWH(x, 0, drawW + 1, drawH),
          Paint()..filterQuality = quality == GraphicsQuality.low
              ? FilterQuality.low
              : FilterQuality.medium,
        );
      }
      // Subtle atmospheric tint over background for foreground readability
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              sector.fogColor.withValues(alpha: 0.35),
              Colors.black.withValues(alpha: 0.22),
              sector.fogColor.withValues(alpha: 0.62),
            ],
          ).createShader(Offset.zero & size),
      );
    }

    // 3. Midground 2.5D Parallax Industrial Pillars & Pipes (0.5x scroll)
    if (quality != GraphicsQuality.low) {
      _drawMidgroundParallax(canvas, size, scale, sector);
    }

    // 4. World-space camera transform with screen shake
    canvas.save();
    double shakeX = 0, shakeY = 0;
    if (engine.shakeTime > 0) {
      final rng = math.Random((engine.worldTime * 1000).toInt());
      shakeX = (rng.nextDouble() - 0.5) * 2 * engine.shakeIntensity;
      shakeY = (rng.nextDouble() - 0.5) * 2 * engine.shakeIntensity;
    }
    canvas.scale(scale, scale);
    canvas.translate(-engine.camX + shakeX, -engine.camY + shakeY);

    final visibleLeft = engine.camX - 160;
    final visibleRight = engine.camX + viewWorldW + 160;

    // 5. Platforms, Gates, Ladders, Secret Walls
    _drawPlatforms(canvas, sector, visibleLeft, visibleRight, quality);

    // 6. Pressure Plates, Checkpoints, Terminals, Exit Portal
    _drawWorldProps(canvas, sector, visibleLeft, visibleRight, quality);

    // 7. Lasers
    _drawLasers(canvas, sector, visibleLeft, visibleRight, quality);

    // 8. Pickups
    _drawPickups(canvas, sector, visibleLeft, visibleRight);

    // 9. Enemies & Multi-Part Bosses
    for (final e in engine.enemies) {
      if (!e.alive) continue;
      if (e.x + e.w < visibleLeft || e.x > visibleRight) continue;
      _drawEnemy(canvas, e, sector, quality);
    }

    // 10. Articulated Main Character (Exo-Suit Explorer)
    _drawPlayer(canvas, sector, quality);

    // 11. Projectiles
    for (final pr in engine.projectiles) {
      if (pr.x < visibleLeft || pr.x > visibleRight) continue;
      if (quality != GraphicsQuality.low) {
        canvas.drawCircle(
          Offset(pr.x, pr.y),
          pr.radius * 2.4,
          Paint()
            ..color = pr.color.withValues(alpha: 0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
      }
      canvas.drawCircle(Offset(pr.x, pr.y), pr.radius, Paint()..color = pr.color);
      canvas.drawCircle(
          Offset(pr.x, pr.y), pr.radius * 0.45, Paint()..color = Colors.white);
    }

    // 12. Particles
    for (final p in engine.particles) {
      if (p.x < visibleLeft || p.x > visibleRight) continue;
      final a = (p.life / p.maxLife).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(p.x, p.y),
        p.size,
        Paint()..color = p.color.withValues(alpha: a),
      );
    }

    // 13. Floating damage numbers
    for (final ft in engine.floatingTexts) {
      final tp = TextPainter(
        text: TextSpan(
          text: ft.text,
          style: TextStyle(
            color: ft.color.withValues(alpha: (ft.life / 1.3).clamp(0.0, 1.0)),
            fontSize: 15,
            fontWeight: FontWeight.bold,
            shadows: const [Shadow(color: Colors.black, blurRadius: 4)],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(ft.x - tp.width / 2, ft.y));
    }

    canvas.restore();

    // 14. Dynamic 2.5D Lighting, Visor Cone & Atmospheric Vignette
    _drawAtmosphereAndLighting(canvas, size, scale, sector, quality);
  }

  void _drawMidgroundParallax(
      Canvas canvas, Size size, double scale, SectorDef sector) {
    final pillarSpacing = 320.0 * scale;
    final offset = -(engine.camX * scale * 0.5) % pillarSpacing;
    final pillarPaint = Paint()..color = const Color(0xFF0A101B).withValues(alpha: 0.45);
    final rimPaint = Paint()
      ..color = sector.accentColor.withValues(alpha: 0.14)
      ..strokeWidth = 2;

    for (double x = offset - pillarSpacing;
        x < size.width + pillarSpacing;
        x += pillarSpacing) {
      final pw = 42 * scale;
      canvas.drawRect(Rect.fromLTWH(x, 0, pw, size.height), pillarPaint);
      canvas.drawLine(Offset(x + pw, 0), Offset(x + pw, size.height), rimPaint);
    }
  }

  void _drawPlatforms(Canvas canvas, SectorDef sector, double left, double right,
      GraphicsQuality quality) {
    for (final rp in engine.platforms) {
      if (rp.def.isSecretWall && rp.broken) continue;
      if (rp.def.linkedPuzzleId != null &&
          rp.def.openWhenSolved &&
          engine.saveData.solvedPuzzles.contains(rp.def.linkedPuzzleId)) {
        continue;
      }
      final r = rp.rect;
      if (r.right < left || r.left > right) continue;

      if (rp.def.isClimbable) {
        // Metallic maintenance ladder with glowing side rails
        final railPaint = Paint()
          ..color = const Color(0xFF64748B)
          ..strokeWidth = 4;
        canvas.drawLine(Offset(r.left + 6, r.top), Offset(r.left + 6, r.bottom), railPaint);
        canvas.drawLine(Offset(r.right - 6, r.top), Offset(r.right - 6, r.bottom), railPaint);
        final rungPaint = Paint()
          ..color = sector.accentColor.withValues(alpha: 0.7)
          ..strokeWidth = 3;
        for (double y = r.top + 14; y < r.bottom - 8; y += 22) {
          canvas.drawLine(Offset(r.left + 6, y), Offset(r.right - 6, y), rungPaint);
        }
        continue;
      }

      if (rp.def.isHazardFloor) {
        // Electrified plasma hazard floor
        canvas.drawRect(
          r,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFFFF6D00).withValues(alpha: 0.9),
                const Color(0xFF7C1D00),
              ],
            ).createShader(r),
        );
        // Animated electric arcs
        final arcPaint = Paint()
          ..color = const Color(0xFFFFEE58)
          ..strokeWidth = 2;
        for (double x = r.left + 10; x < r.right - 10; x += 48) {
          final h = 6 + math.sin(engine.worldTime * 14 + x) * 5;
          canvas.drawLine(Offset(x, r.top), Offset(x + 18, r.top - h), arcPaint);
        }
        continue;
      }

      if (rp.def.linkedPuzzleId != null) {
        // Locked high-security energy blast door
        canvas.drawRect(r, Paint()..color = const Color(0xFF1E293B));
        canvas.drawRect(
          r.deflate(4),
          Paint()
            ..color = Colors.redAccent.withValues(alpha: 0.35 + 0.2 * math.sin(engine.worldTime * 6))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
        for (double y = r.top + 16; y < r.bottom - 12; y += 28) {
          canvas.drawLine(
            Offset(r.left + 5, y),
            Offset(r.right - 5, y),
            Paint()..color = Colors.redAccent..strokeWidth = 2,
          );
        }
        continue;
      }

      if (rp.def.isSecretWall) {
        // Cracked breakable bulkhead
        canvas.drawRect(r, Paint()..color = const Color(0xFF283548));
        final crackPaint = Paint()
          ..color = sector.accentColor.withValues(alpha: 0.65)
          ..strokeWidth = 2;
        canvas.drawLine(Offset(r.left + 4, r.top + 18), Offset(r.right - 4, r.center.dy), crackPaint);
        canvas.drawLine(Offset(r.right - 4, r.center.dy), Offset(r.left + 6, r.bottom - 18), crackPaint);
        continue;
      }

      // Standard / Moving 2.5D Industrial Platform with metallic bevel & top rim light
      final bodyPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            sector.floorTopColor,
            const Color(0xFF0E1522),
          ],
        ).createShader(r);
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)), bodyPaint);

      // Top glowing steel trim
      canvas.drawRect(
        Rect.fromLTWH(r.left, r.top, r.width, 4),
        Paint()..color = sector.accentColor.withValues(alpha: rp.def.isMoving ? 0.95 : 0.45),
      );

      // Rivet/panel seams for industrial depth
      final seamPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.4)
        ..strokeWidth = 1.5;
      for (double x = r.left + 64; x < r.right - 16; x += 64) {
        canvas.drawLine(Offset(x, r.top + 5), Offset(x, math.min(r.bottom, r.top + 42)), seamPaint);
      }

      if (rp.def.isMoving) {
        // Thruster glow under moving platform
        canvas.drawRect(
          Rect.fromLTWH(r.left + 14, r.bottom, r.width - 28, 4),
          Paint()..color = sector.secondaryColor.withValues(alpha: 0.8),
        );
      }
    }
  }

  void _drawWorldProps(Canvas canvas, SectorDef sector, double left, double right,
      GraphicsQuality quality) {
    // Pressure plates
    for (final pl in sector.plates) {
      if (pl.x + 70 < left || pl.x > right) continue;
      final active = engine.activePlates.containsKey(pl.id);
      final r = Rect.fromLTWH(pl.x, active ? pl.y + 4 : pl.y, 60, active ? 8 : 12);
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(3)),
        Paint()..color = active ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
      );
    }

    // Checkpoints
    for (final cp in sector.checkpoints) {
      if (cp.x + 40 < left || cp.x - 40 > right) continue;
      final active = engine.saveData.checkpointId == cp.id;
      final c = active ? const Color(0xFF34D399) : const Color(0xFF64748B);
      canvas.drawRect(
        Rect.fromLTWH(cp.x - 5, cp.y - 10, 10, 70),
        Paint()..color = const Color(0xFF1E293B),
      );
      canvas.drawCircle(Offset(cp.x, cp.y - 12), 9, Paint()..color = c);
      if (active && quality != GraphicsQuality.low) {
        canvas.drawRect(
          Rect.fromLTWH(cp.x - 16, cp.y - 70, 32, 130),
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [c.withValues(alpha: 0.35), Colors.transparent],
            ).createShader(Rect.fromLTWH(cp.x - 16, cp.y - 70, 32, 130)),
        );
      }
    }

    // Interactive Terminals
    for (final t in sector.terminals) {
      if (t.x + 60 < left || t.x - 40 > right) continue;
      final solved = engine.saveData.solvedPuzzles.contains(t.id);
      final glow = solved ? const Color(0xFF10B981) : sector.accentColor;
      final base = Rect.fromLTWH(t.x - 16, t.y, 36, 60);
      canvas.drawRRect(
        RRect.fromRectAndRadius(base, const Radius.circular(4)),
        Paint()..color = const Color(0xFF1A2332),
      );
      // Screen
      final scr = Rect.fromLTWH(t.x - 12, t.y + 6, 28, 22);
      canvas.drawRect(scr, Paint()..color = glow.withValues(alpha: 0.85));
      if (quality != GraphicsQuality.low) {
        canvas.drawCircle(
          scr.center,
          36,
          Paint()
            ..color = glow.withValues(alpha: 0.16)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
        );
      }
    }

    // Sector Exit Portal
    if (sector.exitX + 80 >= left && sector.exitX - 80 <= right) {
      final unlocked = (sector.exitRequiredPuzzleId == null ||
              engine.saveData.solvedPuzzles.contains(sector.exitRequiredPuzzleId)) &&
          (sector.exitRequiredBossId == null ||
              engine.saveData.defeatedBosses.contains(sector.exitRequiredBossId));
      final portalColor = unlocked ? const Color(0xFF00E5FF) : const Color(0xFFEF4444);
      final gateRect = Rect.fromLTWH(sector.exitX - 34, sector.exitY, 68, 120);
      canvas.drawRRect(
        RRect.fromRectAndRadius(gateRect, const Radius.circular(8)),
        Paint()..color = const Color(0xFF0F172A),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(gateRect.deflate(6), const Radius.circular(6)),
        Paint()
          ..shader = RadialGradient(
            colors: [
              portalColor.withValues(alpha: unlocked ? 0.85 : 0.3),
              portalColor.withValues(alpha: 0.08),
            ],
          ).createShader(gateRect),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(gateRect, const Radius.circular(8)),
        Paint()
          ..color = portalColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  void _drawLasers(Canvas canvas, SectorDef sector, double left, double right,
      GraphicsQuality quality) {
    for (final l in sector.lasers) {
      if (l.x + 40 < left || l.x - 40 > right) continue;
      final active = engine.isLaserActive(l);
      // Emitter box
      canvas.drawRect(
        Rect.fromCenter(center: Offset(l.x, l.y), width: 16, height: 12),
        Paint()..color = const Color(0xFF334155),
      );
      if (!active) continue;
      final p1 = Offset(l.x, l.y);
      final p2 = l.vertical ? Offset(l.x, l.y + l.length) : Offset(l.x + l.length, l.y);
      if (quality != GraphicsQuality.low) {
        canvas.drawLine(
          p1,
          p2,
          Paint()
            ..color = const Color(0xFFFF1744).withValues(alpha: 0.45)
            ..strokeWidth = 14
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
      }
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = const Color(0xFFFF1744)
          ..strokeWidth = 4,
      );
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = Colors.white
          ..strokeWidth = 1.5,
      );
    }
  }

  void _drawPickups(Canvas canvas, SectorDef sector, double left, double right) {
    for (final pk in sector.pickups) {
      if (engine.collectedPickups.contains(pk.id)) continue;
      if (pk.kind == 'log' &&
          pk.logId != null &&
          engine.saveData.collectedLogs.contains(pk.logId)) {
        continue;
      }
      if (pk.kind == 'double_jump' && engine.saveData.hasDoubleJump) continue;
      if (pk.kind == 'energy_weapon' && engine.saveData.hasEnergyWeapon) continue;
      if (pk.kind == 'phase_dash' && engine.saveData.hasPhaseDash) continue;
      if (pk.x < left || pk.x > right) continue;

      final bob = math.sin(engine.worldTime * 4 + pk.x * 0.05) * 6;
      final pos = Offset(pk.x, pk.y + bob);
      Color c;
      switch (pk.kind) {
        case 'health':
          c = const Color(0xFF22C55E);
          break;
        case 'energy':
          c = const Color(0xFF38BDF8);
          break;
        case 'log':
          c = const Color(0xFFFBBF24);
          break;
        case 'double_jump':
        case 'energy_weapon':
        case 'phase_dash':
          c = const Color(0xFFE879F9);
          break;
        default:
          c = const Color(0xFF00E5FF);
      }
      canvas.drawCircle(pos, 18, Paint()..color = c.withValues(alpha: 0.22));
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(engine.worldTime * 1.6);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: 14, height: 14),
        Paint()..color = c,
      );
      canvas.restore();
      canvas.drawCircle(pos, 4, Paint()..color = Colors.white);
    }
  }

  void _drawPlayer(Canvas canvas, SectorDef sector, GraphicsQuality quality) {
    final flash = engine.invulnTimer > 0 && ((engine.worldTime * 18).floor() % 2 == 0);
    if (flash && !engine.gameOver) return;

    final cx = engine.px + engine.pw / 2;
    final bottom = engine.py + engine.ph;
    final f = engine.facing.toDouble();
    final t = engine.animTime;

    canvas.save();
    canvas.translate(cx, bottom);
    canvas.scale(f, 1.0);

    final isLow = engine.isCrouching || engine.isSliding;
    final isMoving = engine.animState == PlayerAnimState.walk ||
        engine.animState == PlayerAnimState.run;
    final runCycle = isMoving
        ? math.sin(t * (engine.animState == PlayerAnimState.run ? 15 : 10))
        : 0.0;
    final bob = engine.animState == PlayerAnimState.idle
        ? math.sin(t * 3.0) * 1.4
        : (isMoving ? runCycle.abs() * 3.2 : 0.0);

    // Ground contact shadow
    if (engine.onGround) {
      canvas.drawOval(
        Rect.fromCenter(
            center: const Offset(0, 1), width: isLow ? 52 : 38, height: 9),
        Paint()..color = Colors.black.withValues(alpha: 0.55),
      );
    }

    // Select the matching 3D-rendered hero sprite
    String spriteKey = 'idle';
    if (engine.meleeTimer > 0) {
      spriteKey = 'attack';
    } else if (isLow) {
      spriteKey = 'crouch';
    } else if (!engine.onGround) {
      spriteKey = 'jump';
    } else if (isMoving) {
      spriteKey = 'run';
    }

    final ui.Image? sprite = heroSprites[spriteKey] ?? heroSprites['idle'];

    // Jetpack thruster glow when jumping or phase-dashing
    if ((!engine.onGround && engine.vy < 0) || engine.dashTimer > 0) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(-18, -32), width: 16, height: 24),
        Paint()
          ..color = const Color(0xFF00E5FF).withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }

    if (sprite != null) {
      // Dynamic squash/stretch & stride lean for fluid 60fps animation
      double scaleX = 1.0;
      double scaleY = 1.0;
      double tilt = 0.0;

      if (engine.landAnimTimer > 0) {
        scaleX = 1.12;
        scaleY = 0.88;
      } else if (!engine.onGround && engine.vy < -120) {
        scaleX = 0.94;
        scaleY = 1.07;
      } else if (isMoving) {
        tilt = 0.04 + runCycle * 0.045;
      }

      final targetH = isLow ? 48.0 : 76.0;
      final aspect = sprite.width / sprite.height;
      final drawW = targetH * aspect;
      final drawH = targetH;

      canvas.save();
      canvas.translate(0, -bob);
      canvas.rotate(tilt);
      canvas.scale(scaleX, scaleY);

      // Subtle cyan rim aura so the 3D hero pops cleanly against dark 2.5D backdrops
      if (quality != GraphicsQuality.low) {
        canvas.drawOval(
          Rect.fromCenter(
              center: Offset(0, -drawH * 0.52),
              width: drawW * 0.85,
              height: drawH * 0.85),
          Paint()
            ..color = sector.accentColor.withValues(alpha: 0.14)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
        );
      }

      // Offset slightly forward during melee lunge
      final xOffset = spriteKey == 'attack' ? 12.0 : 0.0;
      canvas.drawImageRect(
        sprite,
        Rect.fromLTWH(0, 0, sprite.width.toDouble(), sprite.height.toDouble()),
        Rect.fromLTWH(-drawW / 2 + xOffset, -drawH + 2, drawW, drawH),
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();
    } else {
      // Fallback silhouette while asset loads (first frame)
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(-14, -engine.ph, 28, engine.ph),
            const Radius.circular(6)),
        Paint()..color = const Color(0xFF334155),
      );
    }

    // Melee Plasma Blade Slash Arc overlay
    if (engine.meleeTimer > 0) {
      final alpha = (engine.meleeTimer / 0.24).clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCenter(center: const Offset(20, -38), width: 76, height: 64),
        -1.15,
        2.1,
        false,
        Paint()
          ..color = const Color(0xFF00F0FF).withValues(alpha: alpha * 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }

    canvas.restore();
  }

  void _drawEnemy(Canvas canvas, RuntimeEnemy e, SectorDef sector, GraphicsQuality quality) {
    final r = e.rect;
    final hurt = e.hurtTimer > 0;
    final primary = hurt ? Colors.white : const Color(0xFF1E293B);
    final eyeColor = e.def.kind == EnemyKind.bossOmegaZero
        ? const Color(0xFFFBBF24)
        : const Color(0xFFFF2E55);

    canvas.save();
    canvas.translate(r.center.dx, r.center.dy);

    switch (e.def.kind) {
      case EnemyKind.securityDrone:
        // Hovering mechanical drone with scanner eye
        canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: e.w, height: e.h * 0.78),
            Paint()..color = primary);
        canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: e.w, height: e.h * 0.78),
            Paint()
              ..color = eyeColor.withValues(alpha: 0.7)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2);
        canvas.drawCircle(Offset(e.facing * 9.0, 0), 6, Paint()..color = eyeColor);
        canvas.drawCircle(Offset(e.facing * 9.0, 0), 2.5, Paint()..color = Colors.white);
        break;

      case EnemyKind.hunterRobot:
        // Agile quadruped/biped cyber-hunter
        final stride = math.sin(e.animTime * 11) * 8;
        final legP = Paint()
          ..color = const Color(0xFF475569)
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(-6, 6), Offset(-10 - stride, e.h / 2), legP);
        canvas.drawLine(const Offset(6, 6), Offset(10 + stride, e.h / 2), legP);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: const Offset(0, -6), width: e.w * 0.85, height: 32),
              const Radius.circular(6)),
          Paint()..color = primary,
        );
        // Visor slit
        canvas.drawRect(
            Rect.fromLTWH(e.facing > 0 ? 4 : -18, -14, 14, 5), Paint()..color = eyeColor);
        break;

      case EnemyKind.heavyGuard:
        // Massive armored juggernaut + front energy shield
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: e.w, height: e.h),
              const Radius.circular(8)),
          Paint()..color = hurt ? Colors.white : const Color(0xFF334155),
        );
        // Shoulder pauldrons
        canvas.drawRect(
            Rect.fromLTWH(-e.w / 2 - 4, -e.h / 2 + 4, e.w + 8, 16),
            Paint()..color = const Color(0xFF475569));
        // Glowing visor
        canvas.drawRect(
            Rect.fromLTWH(e.facing > 0 ? 4 : -20, -e.h / 2 + 18, 16, 6),
            Paint()..color = const Color(0xFFFF9800));
        // Front reactive shield
        final shieldX = e.facing > 0 ? e.w / 2 + 4 : -e.w / 2 - 8;
        canvas.drawRect(
          Rect.fromLTWH(shieldX, -e.h / 2 + 6, 5, e.h - 12),
          Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.85),
        );
        break;

      case EnemyKind.bossWarden:
      case EnemyKind.bossCoreSentinel:
      case EnemyKind.bossOmegaZero:
        // Multi-part Boss with rotating energy rings & phase glow
        final ringColor = e.def.kind == EnemyKind.bossOmegaZero
            ? const Color(0xFFFBBF24)
            : sector.accentColor;
        if (quality != GraphicsQuality.low) {
          canvas.drawCircle(
            Offset.zero,
            e.w * 0.85,
            Paint()
              ..color = ringColor.withValues(alpha: 0.18 + e.bossPhase * 0.06)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
          );
        }
        // Rotating outer quantum rings
        canvas.save();
        canvas.rotate(e.animTime * (1.2 + e.bossPhase * 0.5));
        canvas.drawCircle(
          Offset.zero,
          e.w * 0.56,
          Paint()
            ..color = ringColor.withValues(alpha: 0.8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4,
        );
        canvas.restore();

        // Boss armored core chassis
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: e.w * 0.78, height: e.h * 0.78),
              const Radius.circular(14)),
          Paint()..color = primary,
        );
        canvas.drawCircle(Offset.zero, 18 + e.bossPhase * 2.0, Paint()..color = eyeColor);
        canvas.drawCircle(Offset.zero, 8, Paint()..color = Colors.white);
        break;
    }

    canvas.restore();

    // Enemy HP bar (non-boss; bosses use the cinematic top HUD bar)
    if (!e.isBoss && e.hp < e.maxHp) {
      final bw = e.w;
      final bx = r.left;
      final by = r.top - 10;
      canvas.drawRect(Rect.fromLTWH(bx, by, bw, 4), Paint()..color = Colors.black54);
      canvas.drawRect(
        Rect.fromLTWH(bx, by, bw * (e.hp / e.maxHp).clamp(0.0, 1.0), 4),
        Paint()..color = const Color(0xFFFF3B5C),
      );
    }
  }

  void _drawAtmosphereAndLighting(
      Canvas canvas, Size size, double scale, SectorDef sector, GraphicsQuality quality) {
    // Player visor light pool on screen space
    final screenPx = (engine.px + engine.pw / 2 - engine.camX) * scale;
    final screenPy = (engine.py + engine.ph * 0.35 - engine.camY) * scale;

    if (quality != GraphicsQuality.low) {
      final lightRadius = sector.index == 3 ? 250.0 * scale : 170.0 * scale;
      canvas.drawCircle(
        Offset(screenPx, screenPy),
        lightRadius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              sector.accentColor.withValues(alpha: 0.16),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(
              center: Offset(screenPx, screenPy), radius: lightRadius)),
      );
    }

    // Cinematic Vignette + Sector Ambient Darkness
    final vigAlpha = (sector.ambientDarkness + 0.18).clamp(0.25, 0.82);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(
            ((screenPx / size.width) * 2 - 1).clamp(-0.6, 0.6),
            ((screenPy / size.height) * 2 - 1).clamp(-0.6, 0.6),
          ),
          radius: sector.index == 3 ? 0.68 : 1.05,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: vigAlpha),
          ],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant GameRenderer oldDelegate) => true;
}
