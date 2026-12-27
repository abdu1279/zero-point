import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/audio_log.dart';
import '../models/game_state.dart';
import '../models/sector_data.dart';
import '../services/audio_service.dart';
import '../services/save_service.dart';

enum PlayerAnimState {
  idle,
  walk,
  run,
  jump,
  fall,
  land,
  crouch,
  slide,
  climb,
  melee,
  shoot,
  hurt,
  dead,
  interact,
}

class RuntimePlatform {
  final PlatformDef def;
  double x, y, vx = 0, vy = 0;
  double phase = 0;
  bool broken = false; // for secret walls

  RuntimePlatform(this.def)
      : x = def.x,
        y = def.y;

  Rect get rect => Rect.fromLTWH(x, y, def.w, def.h);
}

class RuntimeEnemy {
  final EnemySpawnDef def;
  double x, y, w, h;
  double vx = 0, vy = 0;
  double hp, maxHp;
  int facing = -1;
  bool alive = true;
  double stateTimer = 0;
  double attackCooldown = 0;
  double hurtTimer = 0;
  double telegraphTimer = 0;
  String aiState = 'patrol'; // patrol, chase, telegraph, attack, dodge, stunned
  int bossPhase = 1;
  bool bossIntroTriggered = false;
  double animTime = 0;

  RuntimeEnemy(this.def)
      : x = def.x,
        y = def.y,
        w = _sizeFor(def.kind).width,
        h = _sizeFor(def.kind).height,
        hp = _hpFor(def.kind),
        maxHp = _hpFor(def.kind);

  bool get isBoss =>
      def.kind == EnemyKind.bossWarden ||
      def.kind == EnemyKind.bossCoreSentinel ||
      def.kind == EnemyKind.bossOmegaZero;

  Rect get rect => Rect.fromLTWH(x, y, w, h);

  static Size _sizeFor(EnemyKind k) {
    switch (k) {
      case EnemyKind.securityDrone:
        return const Size(44, 34);
      case EnemyKind.hunterRobot:
        return const Size(46, 60);
      case EnemyKind.heavyGuard:
        return const Size(58, 72);
      case EnemyKind.bossWarden:
        return const Size(86, 102);
      case EnemyKind.bossCoreSentinel:
        return const Size(96, 96);
      case EnemyKind.bossOmegaZero:
        return const Size(112, 118);
    }
  }

  static double _hpFor(EnemyKind k) {
    switch (k) {
      case EnemyKind.securityDrone:
        return 55;
      case EnemyKind.hunterRobot:
        return 95;
      case EnemyKind.heavyGuard:
        return 150;
      case EnemyKind.bossWarden:
        return 360;
      case EnemyKind.bossCoreSentinel:
        return 460;
      case EnemyKind.bossOmegaZero:
        return 620;
    }
  }
}

class Projectile {
  double x, y, vx, vy;
  final bool fromPlayer;
  final double damage;
  final Color color;
  final double radius;
  double life;

  Projectile({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.fromPlayer,
    required this.damage,
    required this.color,
    this.radius = 6,
    this.life = 2.2,
  });
}

class Particle {
  double x, y, vx, vy, life, maxLife, size;
  Color color;
  bool gravity;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.life,
    required this.size,
    required this.color,
    this.gravity = true,
  }) : maxLife = life;
}

class FloatingText {
  double x, y, vy, life;
  final String text;
  final Color color;
  FloatingText(this.x, this.y, this.text, this.color)
      : vy = -42,
        life = 1.3;
}

class CinematicSequence {
  final String titleAr;
  final String titleEn;
  final List<String> linesAr;
  final List<String> linesEn;
  final bool isEnding;
  int currentIndex = 0;

  CinematicSequence({
    required this.titleAr,
    required this.titleEn,
    required this.linesAr,
    required this.linesEn,
    this.isEnding = false,
  });
}

class GameEngine extends ChangeNotifier {
  final math.Random _rng = math.Random();

  SaveData saveData;
  late SectorDef sector;

  // Player physics & state
  double px = 120, py = 500;
  double vx = 0, vy = 0;
  double pw = 36, ph = 62;
  int facing = 1;
  bool onGround = false;
  bool onClimbable = false;
  bool isCrouching = false;
  bool isSliding = false;
  double slideTimer = 0;
  double coyoteTimer = 0;
  double jumpBufferTimer = 0;
  int airJumpsLeft = 0;
  double invulnTimer = 0;
  double meleeTimer = 0;
  double meleeCooldown = 0;
  bool meleeHitApplied = false;
  double shootCooldown = 0;
  double dashCooldown = 0;
  double dashTimer = 0;
  double landAnimTimer = 0;
  double interactAnimTimer = 0;
  double stepSoundTimer = 0;
  double animTime = 0;
  PlayerAnimState animState = PlayerAnimState.idle;

  // Controls state
  double inputMoveX = 0; // -1..1
  double inputMoveY = 0; // -1..1 (for climbing / crouch)
  bool inputCrouch = false;

  // Camera
  double camX = 0, camY = 0;
  double shakeTime = 0, shakeIntensity = 0;
  double hitstopTimer = 0;

  // World runtime entities
  List<RuntimePlatform> platforms = [];
  List<RuntimeEnemy> enemies = [];
  List<Projectile> projectiles = [];
  List<Particle> particles = [];
  List<FloatingText> floatingTexts = [];
  Set<String> collectedPickups = {};
  Map<String, double> activePlates = {};
  double worldTime = 0;
  double _playTimeAccum = 0;

  // UI & Narrative hooks
  bool paused = false;
  bool gameOver = false;
  bool victory = false;
  TerminalDef? activePuzzle;
  CinematicSequence? activeCinematic;
  String? interactPromptAr;
  String? interactPromptEn;
  VoidCallback? _currentInteractAction;
  String? bannerMessageAr;
  String? bannerMessageEn;
  double bannerTimer = 0;
  RuntimeEnemy? activeBoss;

  GameEngine(this.saveData) {
    loadSector(saveData.currentSector,
        useCheckpoint: true, showIntro: !saveData.seenIntroCinematic);
  }

  bool get isArabic => SaveService.instance.settings.language == AppLanguage.ar;

  String tr(String ar, String en) => isArabic ? ar : en;

  void loadSector(
    int sectorNumber, {
    bool useCheckpoint = false,
    bool showIntro = true,
  }) {
    final idx = (sectorNumber - 1).clamp(0, kSectors.length - 1);
    sector = kSectors[idx];

    if (useCheckpoint && saveData.currentSector == sector.index) {
      px = saveData.checkpointX;
      py = saveData.checkpointY;
    } else {
      px = sector.spawnX;
      py = sector.spawnY;
      saveData = saveData.copyWith(
        currentSector: sector.index,
        checkpointX: sector.spawnX,
        checkpointY: sector.spawnY,
        checkpointId: 's${sector.index}_start',
      );
      SaveService.instance.saveGame(saveData);
    }

    vx = 0;
    vy = 0;
    facing = 1;
    onGround = false;
    onClimbable = false;
    isCrouching = false;
    isSliding = false;
    invulnTimer = 0.6;
    gameOver = false;
    activeBoss = null;
    projectiles.clear();
    particles.clear();
    floatingTexts.clear();
    activePlates.clear();

    platforms = sector.platforms.map((p) => RuntimePlatform(p)).toList();
    enemies = sector.enemies
        .where((e) => !saveData.defeatedBosses.contains(e.id))
        .map((e) => RuntimeEnemy(e))
        .toList();

    // Seed ambient dust particles
    final dustCount = _particleBudget(28);
    for (int i = 0; i < dustCount; i++) {
      particles.add(Particle(
        x: _rng.nextDouble() * sector.worldWidth,
        y: 80 + _rng.nextDouble() * 520,
        vx: (_rng.nextDouble() - 0.5) * 14,
        vy: -6 - _rng.nextDouble() * 12,
        life: 3 + _rng.nextDouble() * 4,
        size: 1.5 + _rng.nextDouble() * 2.2,
        color: sector.accentColor.withValues(alpha: 0.45),
        gravity: false,
      ));
    }

    camX = (px - 320).clamp(0, math.max(0, sector.worldWidth - 800));
    camY = 0;

    AudioService.instance.playBgm('bgm_sector_${sector.index}.wav');

    if (showIntro) {
      activeCinematic = CinematicSequence(
        titleAr: sector.nameAr,
        titleEn: sector.nameEn,
        linesAr: sector.introLinesAr,
        linesEn: sector.introLinesEn,
      );
      if (!saveData.seenIntroCinematic) {
        saveData = saveData.copyWith(seenIntroCinematic: true);
        SaveService.instance.saveGame(saveData);
      }
    } else {
      showBanner(sector.nameAr, sector.nameEn);
    }
    notifyListeners();
  }

  int _particleBudget(int base) {
    switch (SaveService.instance.settings.graphicsQuality) {
      case GraphicsQuality.low:
        return (base * 0.35).round().clamp(2, base);
      case GraphicsQuality.medium:
        return (base * 0.65).round().clamp(4, base);
      case GraphicsQuality.high:
        return base;
    }
  }

  void showBanner(String ar, String en, {double duration = 3.2}) {
    bannerMessageAr = ar;
    bannerMessageEn = en;
    bannerTimer = duration;
    notifyListeners();
  }

  void advanceCinematic() {
    if (activeCinematic == null) return;
    AudioService.instance.playSfx('sfx_ui.wav');
    activeCinematic!.currentIndex++;
    if (activeCinematic!.currentIndex >= activeCinematic!.linesAr.length) {
      final wasEnding = activeCinematic!.isEnding;
      activeCinematic = null;
      if (wasEnding) {
        victory = true;
      }
    }
    notifyListeners();
  }

  void skipCinematic() {
    if (activeCinematic == null) return;
    final wasEnding = activeCinematic!.isEnding;
    activeCinematic = null;
    if (wasEnding) {
      victory = true;
    }
    notifyListeners();
  }

  // --- Player Input Actions ---
  void triggerJump() {
    if (paused || gameOver || activePuzzle != null || activeCinematic != null) {
      return;
    }
    jumpBufferTimer = 0.20;
    // Execute immediately on the same frame if grounded, in coyote time, or climbing
    if (onGround || coyoteTimer > 0 || onClimbable) {
      _performGroundJump();
    } else if (airJumpsLeft > 0) {
      _performAirJump();
    }
  }

  void _performGroundJump() {
    if (isCrouching || isSliding) {
      isCrouching = false;
      isSliding = false;
      if (ph != 62.0) {
        py -= (62.0 - ph);
        ph = 62.0;
      }
    }
    onClimbable = false;
    onGround = false;
    coyoteTimer = 0;
    jumpBufferTimer = 0;
    vy = -620;
    AudioService.instance.playSfx('sfx_jump.wav');
    _spawnBurst(px + pw / 2, py + ph, 8, Colors.white70, speed: 110);
  }

  void _performAirJump() {
    airJumpsLeft--;
    jumpBufferTimer = 0;
    vy = -565;
    AudioService.instance.playSfx('sfx_jump.wav', volumeScale: 1.1);
    _spawnBurst(px + pw / 2, py + ph, 12, sector.accentColor, speed: 150);
  }

  void triggerMelee() {
    if (paused || gameOver || activePuzzle != null || activeCinematic != null) {
      return;
    }
    if (meleeCooldown > 0) return;
    meleeTimer = 0.24;
    meleeCooldown = 0.34;
    meleeHitApplied = false;
    AudioService.instance.playSfx('sfx_melee.wav');
    _spawnBurst(
      px + (facing > 0 ? pw + 18 : -18),
      py + ph * 0.42,
      8,
      sector.accentColor,
      speed: 140,
    );
  }

  void triggerSpecial() {
    if (paused || gameOver || activePuzzle != null || activeCinematic != null) {
      return;
    }
    // If Energy Weapon is unlocked and enough energy, fire plasma pulse
    if (saveData.hasEnergyWeapon) {
      if (shootCooldown > 0) return;
      if (saveData.energy < 14) {
        showBanner('الطاقة غير كافية!', 'Insufficient Energy!', duration: 1.4);
        return;
      }
      saveData = saveData.copyWith(energy: (saveData.energy - 14).clamp(0, saveData.maxEnergy));
      shootCooldown = 0.28;
      AudioService.instance.playSfx('sfx_laser.wav');
      final bx = facing > 0 ? px + pw + 6 : px - 6;
      final by = py + ph * 0.42;
      projectiles.add(Projectile(
        x: bx,
        y: by,
        vx: facing * 640,
        vy: 0,
        fromPlayer: true,
        damage: 34,
        color: const Color(0xFF00F0FF),
        radius: 7,
      ));
      _spawnBurst(bx, by, 6, const Color(0xFF00F0FF), speed: 120);
      return;
    }

    // Otherwise perform a tactical Slide / Dash
    triggerSlideOrDash();
  }

  void triggerSlideOrDash() {
    if (paused || gameOver || activePuzzle != null || activeCinematic != null) {
      return;
    }
    if (saveData.hasPhaseDash && dashCooldown <= 0 && saveData.energy >= 18) {
      saveData = saveData.copyWith(energy: (saveData.energy - 18).clamp(0, saveData.maxEnergy));
      dashTimer = 0.20;
      dashCooldown = 0.9;
      invulnTimer = math.max(invulnTimer, 0.26);
      vx = facing * 620;
      vy = 0;
      AudioService.instance.playSfx('sfx_jump.wav', volumeScale: 0.9);
      _spawnBurst(px + pw / 2, py + ph / 2, 12, const Color(0xFFA855F7), speed: 180);
      return;
    }
    if (onGround && !isSliding) {
      isSliding = true;
      slideTimer = 0.38;
      vx = facing * 430;
      AudioService.instance.playSfx('sfx_step.wav');
    }
  }

  void triggerInteract() {
    if (paused || gameOver || activePuzzle != null || activeCinematic != null) {
      return;
    }
    if (_currentInteractAction != null) {
      interactAnimTimer = 0.35;
      AudioService.instance.playSfx('sfx_ui.wav');
      _currentInteractAction!.call();
    }
  }

  void onPuzzleSolved(String puzzleId) {
    activePuzzle = null;
    if (!saveData.solvedPuzzles.contains(puzzleId)) {
      final updated = [...saveData.solvedPuzzles, puzzleId];
      saveData = saveData.copyWith(solvedPuzzles: updated);
      SaveService.instance.saveGame(saveData);
    }
    AudioService.instance.playSfx('sfx_door.wav');
    addShake(0.35, 6);
    showBanner('تم فتح البوابة بنجاح!', 'Security Gate Unlocked!');
    notifyListeners();
  }

  void closePuzzle() {
    activePuzzle = null;
    notifyListeners();
  }

  void restartCheckpoint() {
    paused = false;
    gameOver = false;
    saveData = saveData.copyWith(
      health: saveData.maxHealth,
      energy: saveData.maxEnergy,
    );
    loadSector(saveData.currentSector, useCheckpoint: true, showIntro: false);
  }

  void addShake(double duration, double intensity) {
    shakeTime = math.max(shakeTime, duration);
    shakeIntensity = math.max(shakeIntensity, intensity);
  }

  // =========================================================================
  // MAIN SIMULATION TICK (60 FPS target, clamped dt)
  // =========================================================================
  void update(double dt, Size viewport) {
    if (paused || gameOver || victory || activePuzzle != null || activeCinematic != null) {
      return;
    }
    dt = dt.clamp(0.0, 0.045);

    if (hitstopTimer > 0) {
      hitstopTimer -= dt;
      return;
    }

    worldTime += dt;
    animTime += dt;
    _playTimeAccum += dt;
    if (_playTimeAccum >= 1.0) {
      _playTimeAccum -= 1.0;
      saveData = saveData.copyWith(playTimeSeconds: saveData.playTimeSeconds + 1);
    }

    if (bannerTimer > 0) bannerTimer -= dt;
    if (shakeTime > 0) shakeTime -= dt;
    if (invulnTimer > 0) invulnTimer -= dt;
    if (meleeTimer > 0) meleeTimer -= dt;
    if (meleeCooldown > 0) meleeCooldown -= dt;
    if (shootCooldown > 0) shootCooldown -= dt;
    if (dashCooldown > 0) dashCooldown -= dt;
    if (dashTimer > 0) dashTimer -= dt;
    if (landAnimTimer > 0) landAnimTimer -= dt;
    if (interactAnimTimer > 0) interactAnimTimer -= dt;
    if (coyoteTimer > 0) coyoteTimer -= dt;
    if (jumpBufferTimer > 0) jumpBufferTimer -= dt;

    // Passive energy regeneration
    if (saveData.energy < saveData.maxEnergy) {
      saveData = saveData.copyWith(
        energy: (saveData.energy + 7.5 * dt).clamp(0, saveData.maxEnergy),
      );
    }

    // Update pressure plate timers
    for (final k in activePlates.keys.toList()) {
      activePlates[k] = activePlates[k]! - dt;
      if (activePlates[k]! <= 0) activePlates.remove(k);
    }

    _updatePlatforms(dt);
    _updatePlayer(dt);
    _updateLasers();
    _updateEnemies(dt);
    _updateProjectiles(dt);
    _updatePickupsAndInteractables();
    _updateParticles(dt);
    _updateCamera(dt, viewport);

    notifyListeners();
  }

  void _updatePlatforms(double dt) {
    for (final p in platforms) {
      if (p.def.isMoving) {
        final oldX = p.x;
        final oldY = p.y;
        p.phase += dt * p.def.moveSpeed;
        final t = (math.sin(p.phase) + 1) * 0.5;
        p.x = p.def.x + p.def.moveDx * t;
        p.y = p.def.y + p.def.moveDy * t;
        p.vx = (p.x - oldX) / math.max(dt, 0.001);
        p.vy = (p.y - oldY) / math.max(dt, 0.001);
      }
    }
  }

  bool _isPlatformSolid(RuntimePlatform p) {
    if (p.def.isClimbable) return false;
    if (p.def.isSecretWall && p.broken) return false;
    if (p.def.linkedPuzzleId != null && p.def.openWhenSolved) {
      if (saveData.solvedPuzzles.contains(p.def.linkedPuzzleId)) return false;
    }
    return true;
  }

  void _updatePlayer(double dt) {
    final wasOnGround = onGround;

    // Check climbable overlap
    final pRect = Rect.fromLTWH(px, py, pw, ph);
    bool touchingClimbable = false;
    for (final p in platforms) {
      if (p.def.isClimbable && pRect.overlaps(p.rect)) {
        touchingClimbable = true;
        break;
      }
    }

    if (touchingClimbable && (inputMoveY.abs() > 0.35 || onClimbable)) {
      onClimbable = true;
      vy = inputMoveY * 210;
      vx = inputMoveX * 150;
      airJumpsLeft = saveData.hasDoubleJump ? 1 : 0;
    } else {
      onClimbable = false;
    }

    if (!onClimbable) {
      // Crouch / Slide height
      if (isSliding) {
        slideTimer -= dt;
        if (slideTimer <= 0) {
          isSliding = false;
        }
      }
      isCrouching = !isSliding && onGround && (inputCrouch || inputMoveY > 0.55);
      final targetH = (isCrouching || isSliding) ? 38.0 : 62.0;
      if (targetH != ph) {
        py += (ph - targetH);
        ph = targetH;
      }

      if (dashTimer > 0) {
        // Phase dash keeps constant burst speed
      } else if (!isSliding) {
        final maxSpeed = isCrouching ? 125.0 : 285.0;
        final targetVx = inputMoveX * maxSpeed;
        final accel = onGround ? 2200.0 : 1400.0;
        if (vx < targetVx) {
          vx = math.min(targetVx, vx + accel * dt);
        } else if (vx > targetVx) {
          vx = math.max(targetVx, vx - accel * dt);
        }
      }

      if (inputMoveX.abs() > 0.1 && !isSliding) {
        facing = inputMoveX > 0 ? 1 : -1;
      }

      // Gravity
      if (dashTimer <= 0) {
        vy = (vy + 1420 * dt).clamp(-900.0, 820.0);
      }

      // Buffered jump execution (coyote time + double jump)
      if (jumpBufferTimer > 0) {
        if (onGround || coyoteTimer > 0) {
          _performGroundJump();
        } else if (airJumpsLeft > 0) {
          _performAirJump();
        }
      }
    }

    // Horizontal collision
    px += vx * dt;
    px = px.clamp(12.0, sector.worldWidth - pw - 12.0);
    for (final p in platforms) {
      if (!_isPlatformSolid(p)) continue;
      final r = Rect.fromLTWH(px, py, pw, ph);
      if (r.overlaps(p.rect)) {
        if (vx > 0) {
          px = p.rect.left - pw;
        } else if (vx < 0) {
          px = p.rect.right;
        }
        vx = 0;
      }
    }

    // Vertical collision
    py += vy * dt;
    onGround = false;
    for (final p in platforms) {
      if (!_isPlatformSolid(p)) continue;
      final r = Rect.fromLTWH(px, py, pw, ph);
      if (r.overlaps(p.rect)) {
        if (p.def.isHazardFloor) {
          damagePlayer(25, knockX: -facing * 220);
        }
        if (vy >= 0) {
          py = p.rect.top - ph;
          vy = 0;
          onGround = true;
          coyoteTimer = 0.16;
          airJumpsLeft = saveData.hasDoubleJump ? 1 : 0;
          // Ride moving platforms smoothly
          if (p.def.isMoving) {
            px += p.vx * dt;
          }
        } else if (vy < 0) {
          py = p.rect.bottom;
          vy = 0;
        }
      }
    }

    // Landing feedback
    if (onGround && !wasOnGround) {
      landAnimTimer = 0.14;
      AudioService.instance.playSfx('sfx_land.wav', volumeScale: 0.75);
      _spawnBurst(px + pw / 2, py + ph, 5, Colors.white38, speed: 70);
    }

    // Footstep audio
    if (onGround && vx.abs() > 75 && !isSliding) {
      stepSoundTimer -= dt;
      if (stepSoundTimer <= 0) {
        stepSoundTimer = vx.abs() > 210 ? 0.27 : 0.38;
        AudioService.instance.playSfx('sfx_step.wav', volumeScale: 0.45);
      }
    }

    // Pit fall death/respawn damage
    if (py > sector.worldHeight + 80) {
      damagePlayer(35);
      if (!gameOver) {
        px = saveData.checkpointX;
        py = saveData.checkpointY;
        vx = 0;
        vy = 0;
      }
    }

    // Melee hit check
    if (meleeTimer > 0.08 && !meleeHitApplied) {
      final hitRect = Rect.fromLTWH(
        facing > 0 ? px + pw - 4 : px - 52,
        py + 4,
        56,
        ph - 8,
      );
      // Break secret walls with melee!
      for (final p in platforms) {
        if (p.def.isSecretWall && !p.broken && hitRect.overlaps(p.rect)) {
          p.broken = true;
          meleeHitApplied = true;
          AudioService.instance.playSfx('sfx_hit.wav');
          addShake(0.22, 5);
          _spawnBurst(p.rect.center.dx, p.rect.center.dy, 16, sector.accentColor, speed: 200);
          showBanner('اكتشفت ممرًا سريًا!', 'Secret Passage Discovered!');
        }
      }
      // Hit enemies
      for (final e in enemies) {
        if (!e.alive) continue;
        if (hitRect.overlaps(e.rect)) {
          _damageEnemy(e, 30, fromEnergy: false);
          meleeHitApplied = true;
        }
      }
    }

    // Update animation state
    if (gameOver) {
      animState = PlayerAnimState.dead;
    } else if (invulnTimer > 0.65) {
      animState = PlayerAnimState.hurt;
    } else if (meleeTimer > 0) {
      animState = PlayerAnimState.melee;
    } else if (shootCooldown > 0.14) {
      animState = PlayerAnimState.shoot;
    } else if (interactAnimTimer > 0) {
      animState = PlayerAnimState.interact;
    } else if (onClimbable) {
      animState = PlayerAnimState.climb;
    } else if (isSliding) {
      animState = PlayerAnimState.slide;
    } else if (isCrouching) {
      animState = PlayerAnimState.crouch;
    } else if (!onGround) {
      animState = vy < 0 ? PlayerAnimState.jump : PlayerAnimState.fall;
    } else if (landAnimTimer > 0) {
      animState = PlayerAnimState.land;
    } else if (vx.abs() > 200) {
      animState = PlayerAnimState.run;
    } else if (vx.abs() > 25) {
      animState = PlayerAnimState.walk;
    } else {
      animState = PlayerAnimState.idle;
    }
  }

  bool isLaserActive(LaserDef l) {
    if (l.disabledByPuzzleId != null &&
        saveData.solvedPuzzles.contains(l.disabledByPuzzleId)) {
      return false;
    }
    if (l.disabledByPlateId != null &&
        activePlates.containsKey(l.disabledByPlateId)) {
      return false;
    }
    if (l.cycleOn <= 0) return true;
    final period = l.cycleOn + l.cycleOff;
    return (worldTime % period) < l.cycleOn;
  }

  void _updateLasers() {
    final pRect = Rect.fromLTWH(px + 4, py + 4, pw - 8, ph - 8);
    // Pressure plates
    for (final pl in sector.plates) {
      final plateRect = Rect.fromLTWH(pl.x, pl.y - 6, 60, 18);
      if (pRect.overlaps(plateRect)) {
        if (!activePlates.containsKey(pl.id)) {
          AudioService.instance.playSfx('sfx_ui.wav');
          showBanner('تم تعطيل الليزر مؤقتًا!', 'Laser Barrier Disabled Temporarily!',
              duration: 2.0);
        }
        activePlates[pl.id] = pl.holdDuration;
      }
    }
    // Laser damage
    for (final l in sector.lasers) {
      if (!isLaserActive(l)) continue;
      final lRect = l.vertical
          ? Rect.fromLTWH(l.x - 5, l.y, 10, l.length)
          : Rect.fromLTWH(l.x, l.y - 5, l.length, 10);
      if (pRect.overlaps(lRect)) {
        damagePlayer(18, knockX: -facing * 260);
      }
    }
  }

  void _updateEnemies(double dt) {
    final pCenter = Offset(px + pw / 2, py + ph / 2);
    final pRect = Rect.fromLTWH(px, py, pw, ph);

    for (final e in enemies) {
      if (!e.alive) continue;
      e.animTime += dt;
      if (e.hurtTimer > 0) e.hurtTimer -= dt;
      if (e.attackCooldown > 0) e.attackCooldown -= dt;
      if (e.telegraphTimer > 0) e.telegraphTimer -= dt;

      final eCenter = e.rect.center;
      final dx = pCenter.dx - eCenter.dx;
      final dy = pCenter.dy - eCenter.dy;
      final dist = math.sqrt(dx * dx + dy * dy);

      // Boss activation & cinematic intro
      if (e.isBoss && dist < 560) {
        activeBoss = e;
        if (!e.bossIntroTriggered) {
          e.bossIntroTriggered = true;
          AudioService.instance.playSfx('sfx_boss.wav');
          addShake(0.5, 8);
          final bossNameAr = e.def.kind == EnemyKind.bossWarden
              ? 'الحارس المدرّع MK-IV'
              : e.def.kind == EnemyKind.bossCoreSentinel
                  ? 'حارس النواة الآلي'
                  : 'الكيان OMEGA-0 — نقطة الصفر';
          final bossNameEn = e.def.kind == EnemyKind.bossWarden
              ? 'ARMORED WARDEN MK-IV'
              : e.def.kind == EnemyKind.bossCoreSentinel
                  ? 'DEFENSE CORE SENTINEL'
                  : 'OMEGA-0 — ZERO POINT ENTITY';
          showBanner('مواجهة زعيم: $bossNameAr', 'BOSS ENCOUNTER: $bossNameEn',
              duration: 3.5);
        }
      }

      switch (e.def.kind) {
        case EnemyKind.securityDrone:
          _aiSecurityDrone(e, dt, dx, dy, dist);
          break;
        case EnemyKind.hunterRobot:
          _aiHunterRobot(e, dt, dx, dist);
          break;
        case EnemyKind.heavyGuard:
          _aiHeavyGuard(e, dt, dx, dist);
          break;
        case EnemyKind.bossWarden:
        case EnemyKind.bossCoreSentinel:
        case EnemyKind.bossOmegaZero:
          _aiBoss(e, dt, dx, dy, dist);
          break;
      }

      // Contact damage
      if (pRect.overlaps(e.rect.deflate(6))) {
        damagePlayer(e.isBoss ? 22 : 14, knockX: dx >= 0 ? 280 : -280);
      }
    }
  }

  void _aiSecurityDrone(RuntimeEnemy e, double dt, double dx, double dy, double dist) {
    // Hover sine motion
    e.y = e.def.y + math.sin(e.animTime * 2.8) * 14;
    if (dist < 420) {
      e.facing = dx >= 0 ? 1 : -1;
      if (e.aiState != 'chase') {
        e.aiState = 'chase';
        AudioService.instance.playSfx('sfx_alert.wav', volumeScale: 0.6);
      }
      // Keep mid-range spacing
      if (dist > 260) {
        e.x += e.facing * 105 * dt;
      } else if (dist < 150) {
        e.x -= e.facing * 80 * dt;
      }
      e.x = e.x.clamp(e.def.patrolMinX, e.def.patrolMaxX);
      if (e.attackCooldown <= 0) {
        e.attackCooldown = 1.75;
        final ang = math.atan2(dy, dx);
        projectiles.add(Projectile(
          x: e.rect.center.dx,
          y: e.rect.center.dy,
          vx: math.cos(ang) * 340,
          vy: math.sin(ang) * 340,
          fromPlayer: false,
          damage: 14,
          color: const Color(0xFFFF4D6D),
          radius: 6,
        ));
        AudioService.instance.playSfx('sfx_laser.wav', volumeScale: 0.55);
      }
    } else {
      e.aiState = 'patrol';
      e.x += e.facing * 75 * dt;
      if (e.x <= e.def.patrolMinX) {
        e.x = e.def.patrolMinX;
        e.facing = 1;
      } else if (e.x >= e.def.patrolMaxX) {
        e.x = e.def.patrolMaxX;
        e.facing = -1;
      }
    }
  }

  void _aiHunterRobot(RuntimeEnemy e, double dt, double dx, double dist) {
    if (dist < 430) {
      e.facing = dx >= 0 ? 1 : -1;
      e.stateTimer -= dt;
      if (e.aiState == 'dodge' && e.stateTimer > 0) {
        e.x -= e.facing * 230 * dt;
      } else if (dist > 64) {
        e.aiState = 'chase';
        e.x += e.facing * 175 * dt;
      } else if (e.attackCooldown <= 0) {
        // Lunge attack then tactical dodge back
        e.attackCooldown = 1.3;
        e.aiState = 'dodge';
        e.stateTimer = 0.35;
        AudioService.instance.playSfx('sfx_melee.wav', volumeScale: 0.7);
        if (dist < 76) {
          damagePlayer(18, knockX: e.facing * 260);
        }
      }
      e.x = e.x.clamp(e.def.patrolMinX, e.def.patrolMaxX);
    } else {
      e.aiState = 'patrol';
      e.x += e.facing * 95 * dt;
      if (e.x <= e.def.patrolMinX) {
        e.x = e.def.patrolMinX;
        e.facing = 1;
      } else if (e.x >= e.def.patrolMaxX) {
        e.x = e.def.patrolMaxX;
        e.facing = -1;
      }
    }
  }

  void _aiHeavyGuard(RuntimeEnemy e, double dt, double dx, double dist) {
    if (dist < 380) {
      e.facing = dx >= 0 ? 1 : -1;
      if (dist > 78) {
        e.x += e.facing * 82 * dt;
      } else if (e.attackCooldown <= 0) {
        e.attackCooldown = 2.1;
        addShake(0.2, 5);
        AudioService.instance.playSfx('sfx_hit.wav');
        _spawnBurst(e.rect.center.dx, e.rect.bottom, 12, const Color(0xFFFF9800), speed: 180);
        if (dist < 110) {
          damagePlayer(26, knockX: e.facing * 320);
        }
      }
      e.x = e.x.clamp(e.def.patrolMinX, e.def.patrolMaxX);
    } else {
      e.x += e.facing * 50 * dt;
      if (e.x <= e.def.patrolMinX) {
        e.x = e.def.patrolMinX;
        e.facing = 1;
      } else if (e.x >= e.def.patrolMaxX) {
        e.x = e.def.patrolMaxX;
        e.facing = -1;
      }
    }
  }

  void _aiBoss(RuntimeEnemy e, double dt, double dx, double dy, double dist) {
    if (dist > 720) return;
    final hpRatio = e.hp / e.maxHp;
    final newPhase = hpRatio > 0.65 ? 1 : (hpRatio > 0.30 ? 2 : 3);
    if (newPhase != e.bossPhase) {
      e.bossPhase = newPhase;
      AudioService.instance.playSfx('sfx_boss.wav');
      addShake(0.45, 9);
      _spawnBurst(e.rect.center.dx, e.rect.center.dy, 28, sector.accentColor, speed: 260);
      showBanner('الزعيم دخل المرحلة ${e.bossPhase}!', 'BOSS ENTERED PHASE ${e.bossPhase}!',
          duration: 2.2);
    }

    e.facing = dx >= 0 ? 1 : -1;
    final speedMul = 1.0 + (e.bossPhase - 1) * 0.35;

    // Hovering bosses vs ground boss
    if (e.def.kind != EnemyKind.bossWarden) {
      e.y = e.def.y + math.sin(e.animTime * (1.8 * speedMul)) * 42;
    }

    // Move smoothly toward ideal combat range
    if (dist > 220) {
      e.x += e.facing * 125 * speedMul * dt;
    } else if (dist < 110) {
      e.x -= e.facing * 80 * dt;
    }
    e.x = e.x.clamp(e.def.patrolMinX, e.def.patrolMaxX);

    if (e.attackCooldown <= 0) {
      e.attackCooldown = (2.1 / speedMul).clamp(0.85, 2.2);
      final ang = math.atan2(dy, dx);
      final burstCount = e.bossPhase == 1 ? 1 : (e.bossPhase == 2 ? 3 : 5);
      for (int i = 0; i < burstCount; i++) {
        final spread = (i - (burstCount - 1) / 2) * 0.22;
        projectiles.add(Projectile(
          x: e.rect.center.dx,
          y: e.rect.center.dy,
          vx: math.cos(ang + spread) * (350 * speedMul),
          vy: math.sin(ang + spread) * (350 * speedMul),
          fromPlayer: false,
          damage: 16 + e.bossPhase * 3.0,
          color: e.def.kind == EnemyKind.bossOmegaZero
              ? const Color(0xFFFBBF24)
              : sector.accentColor,
          radius: 8,
        ));
      }
      AudioService.instance.playSfx('sfx_laser.wav', volumeScale: 0.85);
      addShake(0.16, 4);
    }
  }

  void _damageEnemy(RuntimeEnemy e, double rawDamage, {required bool fromEnergy}) {
    double dmg = rawDamage;
    // Heavy Guard armor: front melee attacks deal reduced damage; behind or energy weapon deals full!
    if (e.def.kind == EnemyKind.heavyGuard && !fromEnergy) {
      final playerInFront = (px + pw / 2 - e.rect.center.dx) * e.facing > 0;
      if (playerInFront) {
        dmg = rawDamage * 0.35;
        floatingTexts.add(FloatingText(
            e.rect.center.dx, e.rect.top - 10, tr('درع!', 'ARMOR!'), Colors.amber));
      }
    }

    e.hp -= dmg;
    e.hurtTimer = 0.16;
    hitstopTimer = 0.025;
    addShake(0.12, 3.5);
    AudioService.instance.playSfx('sfx_hit.wav');
    _spawnBurst(e.rect.center.dx, e.rect.center.dy, 10, sector.accentColor, speed: 180);
    floatingTexts.add(FloatingText(
        e.rect.center.dx, e.rect.top - 6, '-${dmg.round()}', Colors.white));

    if (e.hp <= 0) {
      e.alive = false;
      _spawnBurst(e.rect.center.dx, e.rect.center.dy, 24, Colors.orangeAccent, speed: 240);
      addShake(0.3, 7);
      if (e.isBoss) {
        AudioService.instance.playSfx('sfx_boss.wav');
        activeBoss = null;
        final bosses = {...saveData.defeatedBosses, e.def.id}.toList();
        saveData = saveData.copyWith(defeatedBosses: bosses);
        SaveService.instance.saveGame(saveData);
        if (e.def.kind == EnemyKind.bossOmegaZero) {
          // Trigger Grand Ending Cinematic!
          activeCinematic = CinematicSequence(
            titleAr: 'نهاية مشروع نقطة الصفر',
            titleEn: 'END OF PROJECT ZERO POINT',
            linesAr: [
              'انهارت نواة OMEGA-0… وبدأ الشق الكمّي في الانغلاق أخيرًا.',
              'عادت الطاقة الاحتياطية إلى المنشأة، وانفتحت بوابات الصعود إلى السطح.',
              'نجوت من الأعماق، وأنقذت العالم من كارثة لم يكن ليدركها أحد.',
              'شكرًا للعب ZERO POINT.',
            ],
            linesEn: [
              'The OMEGA-0 core collapses… the quantum rift finally seals shut.',
              'Emergency power stabilizes across the facility as surface lifts unlock.',
              'You survived the depths and saved the world from an unseen catastrophe.',
              'Thank you for playing ZERO POINT.',
            ],
            isEnding: true,
          );
        } else {
          showBanner('تم القضاء على الزعيم! بوابة القطاع مفتوحة.',
              'BOSS DEFEATED! Sector Exit Unlocked!');
        }
      }
    }
  }

  void damagePlayer(double amount, {double knockX = 0}) {
    if (invulnTimer > 0 || gameOver) return;
    invulnTimer = 0.95;
    final newHp = (saveData.health - amount).clamp(0.0, saveData.maxHealth);
    saveData = saveData.copyWith(health: newHp);
    vx = knockX;
    vy = -210;
    addShake(0.24, 6);
    AudioService.instance.playSfx('sfx_hurt.wav');
    _spawnBurst(px + pw / 2, py + ph / 2, 12, Colors.redAccent, speed: 170);
    if (newHp <= 0) {
      gameOver = true;
    }
    notifyListeners();
  }

  void _updateProjectiles(double dt) {
    final pRect = Rect.fromLTWH(px, py, pw, ph);
    for (int i = projectiles.length - 1; i >= 0; i--) {
      final pr = projectiles[i];
      pr.x += pr.vx * dt;
      pr.y += pr.vy * dt;
      pr.life -= dt;
      bool remove = pr.life <= 0;

      // Wall hit
      if (!remove) {
        final bRect = Rect.fromCircle(center: Offset(pr.x, pr.y), radius: pr.radius);
        for (final pl in platforms) {
          if (_isPlatformSolid(pl) && bRect.overlaps(pl.rect)) {
            _spawnBurst(pr.x, pr.y, 6, pr.color, speed: 120);
            remove = true;
            break;
          }
        }
      }

      if (!remove) {
        final bRect = Rect.fromCircle(center: Offset(pr.x, pr.y), radius: pr.radius);
        if (pr.fromPlayer) {
          for (final e in enemies) {
            if (e.alive && bRect.overlaps(e.rect)) {
              _damageEnemy(e, pr.damage, fromEnergy: true);
              remove = true;
              break;
            }
          }
        } else {
          if (bRect.overlaps(pRect)) {
            damagePlayer(pr.damage, knockX: pr.vx >= 0 ? 220 : -220);
            remove = true;
          }
        }
      }

      if (remove) projectiles.removeAt(i);
    }
  }

  void _updatePickupsAndInteractables() {
    final pRect = Rect.fromLTWH(px, py, pw, ph);
    interactPromptAr = null;
    interactPromptEn = null;
    _currentInteractAction = null;

    // Pickups
    for (final pk in sector.pickups) {
      if (collectedPickups.contains(pk.id)) continue;
      if (pk.kind == 'log' && pk.logId != null && saveData.collectedLogs.contains(pk.logId)) {
        continue;
      }
      if (pk.kind == 'double_jump' && saveData.hasDoubleJump) continue;
      if (pk.kind == 'energy_weapon' && saveData.hasEnergyWeapon) continue;
      if (pk.kind == 'phase_dash' && saveData.hasPhaseDash) continue;

      final pkRect = Rect.fromCenter(center: Offset(pk.x, pk.y), width: 34, height: 34);
      if (pRect.overlaps(pkRect)) {
        collectedPickups.add(pk.id);
        AudioService.instance.playSfx('sfx_checkpoint.wav');
        _spawnBurst(pk.x, pk.y, 16, sector.accentColor, speed: 160);
        switch (pk.kind) {
          case 'health':
            saveData = saveData.copyWith(
                health: (saveData.health + 45).clamp(0, saveData.maxHealth));
            showBanner('تمت استعادة الصحة +45', 'Health Restored +45', duration: 2.0);
            break;
          case 'energy':
            saveData = saveData.copyWith(
                energy: (saveData.energy + 60).clamp(0, saveData.maxEnergy));
            showBanner('تم شحن الطاقة +60', 'Energy Recharged +60', duration: 2.0);
            break;
          case 'shard':
            saveData = saveData.copyWith(dataShards: saveData.dataShards + 1);
            showBanner('تم جمع شظية بيانات سرية!', 'Secret Data Shard Collected!');
            break;
          case 'log':
            if (pk.logId != null) {
              final logs = {...saveData.collectedLogs, pk.logId!}.toList();
              saveData = saveData.copyWith(collectedLogs: logs);
              final entry = kAudioLogs.firstWhere((l) => l.id == pk.logId,
                  orElse: () => kAudioLogs.first);
              showBanner('تسجيل صوتي جديد: ${entry.titleAr}',
                  'New Audio Log: ${entry.titleEn}',
                  duration: 3.6);
            }
            break;
          case 'double_jump':
            saveData = saveData.copyWith(hasDoubleJump: true);
            showBanner('تم فتح قدرة جديدة: القفز المزدوج!',
                'NEW ABILITY UNLOCKED: DOUBLE JUMP!',
                duration: 4.0);
            break;
          case 'energy_weapon':
            saveData = saveData.copyWith(hasEnergyWeapon: true, equippedWeapon: 1);
            showBanner('تم الحصول على: سلاح الطاقة النبضية!',
                'WEAPON ACQUIRED: EMP PULSE CARBINE!',
                duration: 4.0);
            break;
          case 'phase_dash':
            saveData = saveData.copyWith(hasPhaseDash: true);
            showBanner('تم فتح قدرة جديدة: الاندفاع الطوري!',
                'NEW ABILITY UNLOCKED: PHASE DASH!',
                duration: 4.0);
            break;
        }
        SaveService.instance.saveGame(saveData);
      }
    }

    // Checkpoints
    for (final cp in sector.checkpoints) {
      final cpRect = Rect.fromLTWH(cp.x - 24, cp.y - 20, 48, 84);
      if (pRect.overlaps(cpRect) && saveData.checkpointId != cp.id) {
        saveData = saveData.copyWith(
          checkpointId: cp.id,
          checkpointX: cp.x,
          checkpointY: cp.y,
          health: saveData.maxHealth,
          energy: saveData.maxEnergy,
        );
        SaveService.instance.saveGame(saveData);
        AudioService.instance.playSfx('sfx_checkpoint.wav');
        _spawnBurst(cp.x, cp.y, 18, const Color(0xFF34D399), speed: 150);
        showBanner('تم حفظ نقطة التقدم تلقائيًا', 'Checkpoint Saved', duration: 2.2);
      }
    }

    // Terminals (Interactive Puzzles)
    for (final t in sector.terminals) {
      final tRect = Rect.fromLTWH(t.x - 30, t.y - 24, 80, 90);
      if (pRect.overlaps(tRect)) {
        final solved = saveData.solvedPuzzles.contains(t.id);
        if (!solved) {
          interactPromptAr = 'تفاعل: ${t.labelAr}';
          interactPromptEn = 'Interact: ${t.labelEn}';
          _currentInteractAction = () {
            activePuzzle = t;
            notifyListeners();
          };
        }
      }
    }

    // Sector Exit Portal
    final exitRect = Rect.fromLTWH(sector.exitX - 36, sector.exitY - 10, 88, 130);
    if (pRect.overlaps(exitRect)) {
      final puzzleOk = sector.exitRequiredPuzzleId == null ||
          saveData.solvedPuzzles.contains(sector.exitRequiredPuzzleId);
      final bossOk = sector.exitRequiredBossId == null ||
          saveData.defeatedBosses.contains(sector.exitRequiredBossId);

      if (puzzleOk && bossOk) {
        if (sector.index < 6) {
          interactPromptAr = 'الانتقال إلى القطاع 0${sector.index + 1}';
          interactPromptEn = 'Proceed to Sector 0${sector.index + 1}';
          _currentInteractAction = () {
            final completed = {...saveData.completedSectors, sector.index}.toList();
            saveData = saveData.copyWith(completedSectors: completed);
            AudioService.instance.playSfx('sfx_door.wav');
            loadSector(sector.index + 1, useCheckpoint: false, showIntro: true);
          };
        }
      } else {
        interactPromptAr = 'البوابة مغلقة — أكمل هدف القطاع أولًا';
        interactPromptEn = 'Gate Locked — Complete sector objective first';
      }
    }
  }

  void _spawnBurst(double x, double y, int count, Color color, {double speed = 150}) {
    final n = _particleBudget(count);
    for (int i = 0; i < n; i++) {
      final ang = _rng.nextDouble() * math.pi * 2;
      final spd = speed * (0.3 + _rng.nextDouble() * 0.7);
      particles.add(Particle(
        x: x,
        y: y,
        vx: math.cos(ang) * spd,
        vy: math.sin(ang) * spd - 30,
        life: 0.25 + _rng.nextDouble() * 0.35,
        size: 2.0 + _rng.nextDouble() * 3.0,
        color: color,
        gravity: true,
      ));
    }
  }

  void _updateParticles(double dt) {
    for (int i = particles.length - 1; i >= 0; i--) {
      final p = particles[i];
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      if (p.gravity) p.vy += 420 * dt;
      p.life -= dt;
      if (p.life <= 0) particles.removeAt(i);
    }

    // Keep atmospheric dust alive
    if (particles.length < _particleBudget(24)) {
      particles.add(Particle(
        x: camX + _rng.nextDouble() * 1000,
        y: 60 + _rng.nextDouble() * 540,
        vx: (_rng.nextDouble() - 0.5) * 16,
        vy: -8 - _rng.nextDouble() * 12,
        life: 3.0 + _rng.nextDouble() * 3.0,
        size: 1.4 + _rng.nextDouble() * 2.0,
        color: sector.accentColor.withValues(alpha: 0.4),
        gravity: false,
      ));
    }

    for (int i = floatingTexts.length - 1; i >= 0; i--) {
      final ft = floatingTexts[i];
      ft.y += ft.vy * dt;
      ft.life -= dt;
      if (ft.life <= 0) floatingTexts.removeAt(i);
    }
  }

  void _updateCamera(double dt, Size viewport) {
    if (viewport.width <= 0 || viewport.height <= 0) return;
    final viewW = viewport.width * (sector.worldHeight / viewport.height);
    final targetX = (px + pw / 2 + facing * 85 - viewW * 0.45)
        .clamp(0.0, math.max(0.0, sector.worldWidth - viewW));
    camX += (targetX - camX) * (1 - math.exp(-7.5 * dt));
    camY = 0;
  }
}
