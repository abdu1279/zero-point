import 'package:flutter/material.dart';

enum EnemyKind { securityDrone, hunterRobot, heavyGuard, bossWarden, bossCoreSentinel, bossOmegaZero }

enum PuzzleKind { electricalCircuit, energyRedirection, securityTerminal }

class PlatformDef {
  final double x, y, w, h;
  final bool isMoving;
  final double moveDx, moveDy, moveSpeed;
  final bool isClimbable;
  final bool isSecretWall;
  final bool isHazardFloor;
  final String? linkedPuzzleId; // disappears/activates when puzzle solved
  final bool openWhenSolved;

  const PlatformDef({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    this.isMoving = false,
    this.moveDx = 0,
    this.moveDy = 0,
    this.moveSpeed = 1.0,
    this.isClimbable = false,
    this.isSecretWall = false,
    this.isHazardFloor = false,
    this.linkedPuzzleId,
    this.openWhenSolved = false,
  });
}

class LaserDef {
  final String id;
  final double x, y, length;
  final bool vertical;
  final double cycleOn; // seconds on (0 = always on until puzzle solved)
  final double cycleOff;
  final String? disabledByPuzzleId;
  final String? disabledByPlateId;

  const LaserDef({
    required this.id,
    required this.x,
    required this.y,
    required this.length,
    this.vertical = true,
    this.cycleOn = 2.4,
    this.cycleOff = 1.8,
    this.disabledByPuzzleId,
    this.disabledByPlateId,
  });
}

class PressurePlateDef {
  final String id;
  final double x, y;
  final double holdDuration; // seconds it stays active after stepping on it

  const PressurePlateDef({
    required this.id,
    required this.x,
    required this.y,
    this.holdDuration = 5.0,
  });
}

class TerminalDef {
  final String id;
  final double x, y;
  final PuzzleKind puzzleKind;
  final String labelAr;
  final String labelEn;
  final int difficulty; // 1..3

  const TerminalDef({
    required this.id,
    required this.x,
    required this.y,
    required this.puzzleKind,
    required this.labelAr,
    required this.labelEn,
    this.difficulty = 1,
  });
}

class EnemySpawnDef {
  final String id;
  final EnemyKind kind;
  final double x, y;
  final double patrolMinX, patrolMaxX;

  const EnemySpawnDef({
    required this.id,
    required this.kind,
    required this.x,
    required this.y,
    required this.patrolMinX,
    required this.patrolMaxX,
  });
}

class PickupDef {
  final String id;
  final double x, y;
  final String kind; // 'health', 'energy', 'shard', 'log', 'double_jump', 'energy_weapon', 'phase_dash'
  final String? logId;

  const PickupDef({
    required this.id,
    required this.x,
    required this.y,
    required this.kind,
    this.logId,
  });
}

class CheckpointDef {
  final String id;
  final double x, y;

  const CheckpointDef({required this.id, required this.x, required this.y});
}

class SectorDef {
  final int index; // 1..6
  final String code;
  final String nameAr;
  final String nameEn;
  final String objectiveAr;
  final String objectiveEn;
  final String bgAsset;
  final Color accentColor;
  final Color secondaryColor;
  final Color fogColor;
  final Color floorTopColor;
  final double ambientDarkness; // 0.0 to 0.72
  final double worldWidth;
  final double worldHeight;
  final double spawnX;
  final double spawnY;
  final double exitX;
  final double exitY;
  final String? exitRequiredPuzzleId;
  final String? exitRequiredBossId;
  final List<PlatformDef> platforms;
  final List<LaserDef> lasers;
  final List<PressurePlateDef> plates;
  final List<TerminalDef> terminals;
  final List<EnemySpawnDef> enemies;
  final List<PickupDef> pickups;
  final List<CheckpointDef> checkpoints;
  final List<String> introLinesAr;
  final List<String> introLinesEn;

  const SectorDef({
    required this.index,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.objectiveAr,
    required this.objectiveEn,
    required this.bgAsset,
    required this.accentColor,
    required this.secondaryColor,
    required this.fogColor,
    required this.floorTopColor,
    required this.ambientDarkness,
    required this.worldWidth,
    required this.worldHeight,
    required this.spawnX,
    required this.spawnY,
    required this.exitX,
    required this.exitY,
    this.exitRequiredPuzzleId,
    this.exitRequiredBossId,
    required this.platforms,
    required this.lasers,
    required this.plates,
    required this.terminals,
    required this.enemies,
    required this.pickups,
    required this.checkpoints,
    required this.introLinesAr,
    required this.introLinesEn,
  });
}

final List<SectorDef> kSectors = [
  // =========================================================================
  // SECTOR 01 — THE AWAKENING (Abandoned Cryo Laboratory)
  // =========================================================================
  SectorDef(
    index: 1,
    code: 'SECTOR 01',
    nameAr: 'القطاع 01 — الصحوة',
    nameEn: 'SECTOR 01 — THE AWAKENING',
    objectiveAr: 'استكشف المختبر المهجور وافتح بوابة شبكة الطاقة',
    objectiveEn: 'Explore the abandoned lab and unlock the Power Grid gate',
    bgAsset: 'assets/images/sector_1.jpg',
    accentColor: const Color(0xFF00E5FF),
    secondaryColor: const Color(0xFF38BDF8),
    fogColor: const Color(0xFF0A2433),
    floorTopColor: const Color(0xFF28485A),
    ambientDarkness: 0.25,
    worldWidth: 3200,
    worldHeight: 720,
    spawnX: 120,
    spawnY: 500,
    exitX: 3040,
    exitY: 460,
    exitRequiredPuzzleId: 'puz_s1_gate',
    introLinesAr: [
      'تنبيه نظام العزل: فشل الطاقة الاحتياطية في الكبسولة 07...',
      'استيقاظ اضطراري. الذاكرة قصيرة المدى غير متاحة.',
      'الموقع: منشأة ZERO POINT للأبحاث — القطاع 01.',
    ],
    introLinesEn: [
      'STASIS ALERT: Backup power failure in Pod 07...',
      'Emergency awakening initiated. Short-term memory unavailable.',
      'Location: ZERO POINT Research Facility — Sector 01.',
    ],
    platforms: const [
      // Main floor segments with a maintenance pit
      PlatformDef(x: 0, y: 580, w: 920, h: 160),
      PlatformDef(x: 1050, y: 580, w: 980, h: 160),
      PlatformDef(x: 2150, y: 580, w: 1050, h: 160),
      // Low vent overhang (teaches crouch/slide)
      PlatformDef(x: 520, y: 465, w: 190, h: 55),
      // Elevated lab catwalks
      PlatformDef(x: 840, y: 480, w: 180, h: 26),
      PlatformDef(x: 1180, y: 440, w: 220, h: 26),
      PlatformDef(x: 1500, y: 370, w: 240, h: 26),
      // Secret upper alcove behind breakable/secret wall
      PlatformDef(x: 1820, y: 300, w: 260, h: 26),
      PlatformDef(x: 1800, y: 200, w: 24, h: 110, isSecretWall: true),
      // Climbable maintenance ladder/wall
      PlatformDef(x: 1450, y: 370, w: 36, h: 210, isClimbable: true),
      // Bridge across second pit (moving platform)
      PlatformDef(x: 2010, y: 540, w: 130, h: 24, isMoving: true, moveDx: 0, moveDy: -110, moveSpeed: 1.1),
      // Security gate wall (opens when puz_s1_gate solved)
      PlatformDef(x: 2880, y: 360, w: 34, h: 220, linkedPuzzleId: 'puz_s1_gate', openWhenSolved: true),
      // Ceiling beams
      PlatformDef(x: 0, y: 0, w: 3200, h: 48),
    ],
    lasers: const [
      LaserDef(id: 'las_s1_1', x: 1320, y: 466, length: 114, vertical: true, cycleOn: 2.2, cycleOff: 2.0),
      LaserDef(id: 'las_s1_2', x: 2560, y: 360, length: 220, vertical: true, cycleOn: 0, cycleOff: 0, disabledByPlateId: 'plate_s1_1'),
    ],
    plates: const [
      PressurePlateDef(id: 'plate_s1_1', x: 2400, y: 568, holdDuration: 6.5),
    ],
    terminals: const [
      TerminalDef(
        id: 'puz_s1_gate',
        x: 2740,
        y: 520,
        puzzleKind: PuzzleKind.electricalCircuit,
        labelAr: 'لوحة الدائرة الكهربائية — بوابة القطاع 02',
        labelEn: 'Circuit Breaker — Sector 02 Gate',
        difficulty: 1,
      ),
    ],
    enemies: const [
      EnemySpawnDef(id: 'e_s1_d1', kind: EnemyKind.securityDrone, x: 1620, y: 450, patrolMinX: 1480, patrolMaxX: 1860),
      EnemySpawnDef(id: 'e_s1_d2', kind: EnemyKind.securityDrone, x: 2350, y: 440, patrolMinX: 2200, patrolMaxX: 2520),
    ],
    pickups: const [
      PickupDef(id: 'pk_s1_log1', x: 380, y: 545, kind: 'log', logId: 'log_s1_1'),
      PickupDef(id: 'pk_s1_sh1', x: 1280, y: 405, kind: 'shard'),
      PickupDef(id: 'pk_s1_log2', x: 1940, y: 265, kind: 'log', logId: 'log_s1_2'),
      PickupDef(id: 'pk_s1_hp1', x: 2240, y: 545, kind: 'health'),
    ],
    checkpoints: const [
      CheckpointDef(id: 'cp_s1_1', x: 1120, y: 520),
      CheckpointDef(id: 'cp_s1_2', x: 2220, y: 520),
    ],
  ),

  // =========================================================================
  // SECTOR 02 — POWER GRID (Industrial Energy Facility)
  // =========================================================================
  SectorDef(
    index: 2,
    code: 'SECTOR 02',
    nameAr: 'القطاع 02 — شبكة الطاقة',
    nameEn: 'SECTOR 02 — POWER GRID',
    objectiveAr: 'أعد توجيه طاقة المفاعلات واعثر على وحدة القفز المزدوج',
    objectiveEn: 'Redirect reactor power and recover the Double Jump thruster',
    bgAsset: 'assets/images/sector_2.jpg',
    accentColor: const Color(0xFFFF9800),
    secondaryColor: const Color(0xFFFFD54F),
    fogColor: const Color(0xFF2B1608),
    floorTopColor: const Color(0xFF5D3A1A),
    ambientDarkness: 0.28,
    worldWidth: 3600,
    worldHeight: 720,
    spawnX: 100,
    spawnY: 500,
    exitX: 3440,
    exitY: 460,
    exitRequiredPuzzleId: 'puz_s2_grid',
    introLinesAr: [
      'القطاع 02 — شبكة الطاقة الرئيسية.',
      'مستويات الجهد الكهربائي حرجة. تم رصد وحدات صيّادة نشطة.',
    ],
    introLinesEn: [
      'Sector 02 — Main Power Grid.',
      'Voltage levels critical. Active Hunter units detected.',
    ],
    platforms: const [
      PlatformDef(x: 0, y: 580, w: 680, h: 160),
      PlatformDef(x: 820, y: 580, w: 620, h: 160),
      // Electrified floor gap
      PlatformDef(x: 1440, y: 630, w: 460, h: 90, isHazardFloor: true),
      PlatformDef(x: 1900, y: 580, w: 650, h: 160),
      PlatformDef(x: 2700, y: 580, w: 900, h: 160),
      // Moving industrial pistons/platforms
      PlatformDef(x: 680, y: 520, w: 120, h: 24, isMoving: true, moveDx: 0, moveDy: -120, moveSpeed: 1.4),
      PlatformDef(x: 1490, y: 490, w: 140, h: 24, isMoving: true, moveDx: 180, moveDy: 0, moveSpeed: 1.25),
      PlatformDef(x: 1740, y: 410, w: 140, h: 24),
      // Upper thruster vault
      PlatformDef(x: 1120, y: 370, w: 280, h: 26),
      PlatformDef(x: 1080, y: 370, w: 36, h: 210, isClimbable: true),
      // Elevator across chasm 2
      PlatformDef(x: 2540, y: 520, w: 130, h: 24, isMoving: true, moveDx: 0, moveDy: -140, moveSpeed: 1.3),
      PlatformDef(x: 2820, y: 440, w: 260, h: 26),
      // Exit gate
      PlatformDef(x: 3280, y: 360, w: 34, h: 220, linkedPuzzleId: 'puz_s2_grid', openWhenSolved: true),
      PlatformDef(x: 0, y: 0, w: 3600, h: 48),
    ],
    lasers: const [
      LaserDef(id: 'las_s2_1', x: 960, y: 420, length: 160, vertical: true, cycleOn: 2.0, cycleOff: 1.7),
      LaserDef(id: 'las_s2_2', x: 2150, y: 400, length: 180, vertical: true, cycleOn: 1.9, cycleOff: 1.6),
      LaserDef(id: 'las_s2_3', x: 2340, y: 400, length: 180, vertical: true, cycleOn: 1.9, cycleOff: 1.6),
    ],
    plates: const [
      PressurePlateDef(id: 'plate_s2_1', x: 2020, y: 568, holdDuration: 5.5),
    ],
    terminals: const [
      TerminalDef(
        id: 'puz_s2_grid',
        x: 3140,
        y: 520,
        puzzleKind: PuzzleKind.energyRedirection,
        labelAr: 'مصفوفة توجيه طاقة المفاعل',
        labelEn: 'Reactor Energy Redirection Matrix',
        difficulty: 2,
      ),
    ],
    enemies: const [
      EnemySpawnDef(id: 'e_s2_d1', kind: EnemyKind.securityDrone, x: 900, y: 430, patrolMinX: 820, patrolMaxX: 1180),
      EnemySpawnDef(id: 'e_s2_h1', kind: EnemyKind.hunterRobot, x: 2120, y: 520, patrolMinX: 1940, patrolMaxX: 2480),
      EnemySpawnDef(id: 'e_s2_h2', kind: EnemyKind.hunterRobot, x: 2940, y: 520, patrolMinX: 2740, patrolMaxX: 3180),
    ],
    pickups: const [
      PickupDef(id: 'pk_s2_dj', x: 1260, y: 335, kind: 'double_jump'),
      PickupDef(id: 'pk_s2_log1', x: 520, y: 545, kind: 'log', logId: 'log_s2_1'),
      PickupDef(id: 'pk_s2_log2', x: 1350, y: 335, kind: 'log', logId: 'log_s2_2'),
      PickupDef(id: 'pk_s2_en1', x: 1800, y: 375, kind: 'energy'),
      PickupDef(id: 'pk_s2_hp1', x: 2950, y: 405, kind: 'health'),
      PickupDef(id: 'pk_s2_sh1', x: 2880, y: 405, kind: 'shard'),
    ],
    checkpoints: const [
      CheckpointDef(id: 'cp_s2_1', x: 1300, y: 520),
      CheckpointDef(id: 'cp_s2_2', x: 2780, y: 520),
    ],
  ),

  // =========================================================================
  // SECTOR 03 — THE DEPTHS (Subterranean Chasm)
  // =========================================================================
  SectorDef(
    index: 3,
    code: 'SECTOR 03',
    nameAr: 'القطاع 03 — الأعماق',
    nameEn: 'SECTOR 03 — THE DEPTHS',
    objectiveAr: 'اهبط عبر الهاوية السفلية واحصل على سلاح الطاقة النبضية',
    objectiveEn: 'Traverse the subterranean abyss and acquire the Pulse Carbine',
    bgAsset: 'assets/images/sector_3.jpg',
    accentColor: const Color(0xFF10B981),
    secondaryColor: const Color(0xFF34D399),
    fogColor: const Color(0xFF041C1A),
    floorTopColor: const Color(0xFF1A433E),
    ambientDarkness: 0.52,
    worldWidth: 3800,
    worldHeight: 720,
    spawnX: 100,
    spawnY: 480,
    exitX: 3640,
    exitY: 460,
    exitRequiredPuzzleId: 'puz_s3_lock',
    introLinesAr: [
      'القطاع 03 — الأعماق (عمق 2,100 متر).',
      'انعدام الإضاءة الرئيسية. تفعيل كشاف الخوذة تلقائيًا.',
    ],
    introLinesEn: [
      'Sector 03 — The Depths (Depth: 2,100m).',
      'Main illumination offline. Helmet visor lamp engaged.',
    ],
    platforms: const [
      PlatformDef(x: 0, y: 560, w: 540, h: 180),
      // Deep chasm platforming sequence (uses Double Jump!)
      PlatformDef(x: 680, y: 510, w: 180, h: 28),
      PlatformDef(x: 980, y: 430, w: 200, h: 28),
      PlatformDef(x: 1290, y: 520, w: 520, h: 200),
      // Vertical climbing tower
      PlatformDef(x: 1620, y: 260, w: 36, h: 260, isClimbable: true),
      PlatformDef(x: 1656, y: 260, w: 320, h: 26),
      // Moving elevator bridge
      PlatformDef(x: 1990, y: 460, w: 140, h: 24, isMoving: true, moveDx: 220, moveDy: 0, moveSpeed: 1.15),
      PlatformDef(x: 2380, y: 560, w: 620, h: 180),
      PlatformDef(x: 3140, y: 560, w: 660, h: 180),
      PlatformDef(x: 3000, y: 490, w: 120, h: 24, isMoving: true, moveDx: 0, moveDy: -110, moveSpeed: 1.25),
      // Exit bulkhead
      PlatformDef(x: 3480, y: 340, w: 34, h: 220, linkedPuzzleId: 'puz_s3_lock', openWhenSolved: true),
      PlatformDef(x: 0, y: 0, w: 3800, h: 48),
    ],
    lasers: const [
      LaserDef(id: 'las_s3_1', x: 1460, y: 340, length: 180, vertical: true, cycleOn: 2.0, cycleOff: 1.8),
      LaserDef(id: 'las_s3_2', x: 2680, y: 340, length: 220, vertical: true, cycleOn: 0, cycleOff: 0, disabledByPlateId: 'plate_s3_1'),
    ],
    plates: const [
      PressurePlateDef(id: 'plate_s3_1', x: 2520, y: 548, holdDuration: 6.0),
    ],
    terminals: const [
      TerminalDef(
        id: 'puz_s3_lock',
        x: 3340,
        y: 500,
        puzzleKind: PuzzleKind.securityTerminal,
        labelAr: 'نظام أمان بوابة المنطقة المحظورة',
        labelEn: 'Restricted Wing Security Access',
        difficulty: 2,
      ),
    ],
    enemies: const [
      EnemySpawnDef(id: 'e_s3_d1', kind: EnemyKind.securityDrone, x: 1080, y: 320, patrolMinX: 900, patrolMaxX: 1280),
      EnemySpawnDef(id: 'e_s3_h1', kind: EnemyKind.hunterRobot, x: 1520, y: 460, patrolMinX: 1320, patrolMaxX: 1760),
      EnemySpawnDef(id: 'e_s3_g1', kind: EnemyKind.heavyGuard, x: 2790, y: 490, patrolMinX: 2450, patrolMaxX: 2940),
    ],
    pickups: const [
      PickupDef(id: 'pk_s3_ew', x: 1860, y: 225, kind: 'energy_weapon'),
      PickupDef(id: 'pk_s3_log1', x: 340, y: 525, kind: 'log', logId: 'log_s3_1'),
      PickupDef(id: 'pk_s3_log2', x: 1740, y: 225, kind: 'log', logId: 'log_s3_2'),
      PickupDef(id: 'pk_s3_hp1', x: 2460, y: 525, kind: 'health'),
      PickupDef(id: 'pk_s3_en1', x: 3240, y: 525, kind: 'energy'),
    ],
    checkpoints: const [
      CheckpointDef(id: 'cp_s3_1', x: 1360, y: 460),
      CheckpointDef(id: 'cp_s3_2', x: 2440, y: 500),
    ],
  ),

  // =========================================================================
  // SECTOR 04 — RESTRICTED (Classified Lab + Mini-Boss: Armored Warden)
  // =========================================================================
  SectorDef(
    index: 4,
    code: 'SECTOR 04',
    nameAr: 'القطاع 04 — المنطقة المحظورة',
    nameEn: 'SECTOR 04 — RESTRICTED',
    objectiveAr: 'اخترق جناح التجارب السرية واهزم الحارس المدرّع MK-IV',
    objectiveEn: 'Breach the classified lab and defeat the Armored Warden MK-IV',
    bgAsset: 'assets/images/sector_4.jpg',
    accentColor: const Color(0xFFFF3B5C),
    secondaryColor: const Color(0xFFFF7A8A),
    fogColor: const Color(0xFF28080F),
    floorTopColor: const Color(0xFF561D28),
    ambientDarkness: 0.34,
    worldWidth: 3700,
    worldHeight: 720,
    spawnX: 100,
    spawnY: 500,
    exitX: 3540,
    exitY: 460,
    exitRequiredBossId: 'boss_s4_warden',
    introLinesAr: [
      'تحذير: دخول غير مصرح به إلى المنطقة المحظورة.',
      'تم تفعيل بروتوكول الإبادة — الحارس المدرّع MK-IV في وضع القتال.',
    ],
    introLinesEn: [
      'WARNING: Unauthorized entry into Restricted Wing.',
      'Extermination protocol active — Armored Warden MK-IV deployed.',
    ],
    platforms: const [
      PlatformDef(x: 0, y: 580, w: 1200, h: 160),
      PlatformDef(x: 1340, y: 580, w: 920, h: 160),
      // Boss Arena (wide flat arena with two tactical ledges)
      PlatformDef(x: 2340, y: 580, w: 1360, h: 160),
      PlatformDef(x: 2560, y: 440, w: 200, h: 24),
      PlatformDef(x: 3060, y: 440, w: 200, h: 24),
      // Security overhangs & mid platforms
      PlatformDef(x: 420, y: 465, w: 210, h: 50),
      PlatformDef(x: 780, y: 430, w: 240, h: 26),
      PlatformDef(x: 1520, y: 420, w: 260, h: 26),
      PlatformDef(x: 1920, y: 350, w: 220, h: 26),
      // Laser puzzle gate before boss arena
      PlatformDef(x: 2200, y: 360, w: 34, h: 220, linkedPuzzleId: 'puz_s4_sec', openWhenSolved: true),
      PlatformDef(x: 0, y: 0, w: 3700, h: 48),
    ],
    lasers: const [
      LaserDef(id: 'las_s4_1', x: 680, y: 380, length: 200, vertical: true, cycleOn: 1.8, cycleOff: 1.5),
      LaserDef(id: 'las_s4_2', x: 1660, y: 446, length: 134, vertical: true, cycleOn: 1.6, cycleOff: 1.4),
      LaserDef(id: 'las_s4_3', x: 1840, y: 380, length: 200, vertical: true, cycleOn: 1.6, cycleOff: 1.4),
    ],
    plates: const [],
    terminals: const [
      TerminalDef(
        id: 'puz_s4_sec',
        x: 2060,
        y: 520,
        puzzleKind: PuzzleKind.electricalCircuit,
        labelAr: 'كسر تشفير بوابة غرفة الاحتواء',
        labelEn: 'Containment Chamber Override',
        difficulty: 2,
      ),
    ],
    enemies: const [
      EnemySpawnDef(id: 'e_s4_h1', kind: EnemyKind.hunterRobot, x: 960, y: 520, patrolMinX: 740, patrolMaxX: 1160),
      EnemySpawnDef(id: 'e_s4_g1', kind: EnemyKind.heavyGuard, x: 1640, y: 510, patrolMinX: 1400, patrolMaxX: 1960),
      EnemySpawnDef(id: 'e_s4_d1', kind: EnemyKind.securityDrone, x: 1960, y: 270, patrolMinX: 1700, patrolMaxX: 2140),
      EnemySpawnDef(id: 'boss_s4_warden', kind: EnemyKind.bossWarden, x: 3180, y: 490, patrolMinX: 2420, patrolMaxX: 3440),
    ],
    pickups: const [
      PickupDef(id: 'pk_s4_log1', x: 880, y: 395, kind: 'log', logId: 'log_s4_1'),
      PickupDef(id: 'pk_s4_log2', x: 2020, y: 315, kind: 'log', logId: 'log_s4_2'),
      PickupDef(id: 'pk_s4_hp1', x: 2420, y: 545, kind: 'health'),
      PickupDef(id: 'pk_s4_en1', x: 2480, y: 545, kind: 'energy'),
      PickupDef(id: 'pk_s4_sh1', x: 2660, y: 405, kind: 'shard'),
    ],
    checkpoints: const [
      CheckpointDef(id: 'cp_s4_1', x: 1420, y: 520),
      CheckpointDef(id: 'cp_s4_2', x: 2380, y: 520),
    ],
  ),

  // =========================================================================
  // SECTOR 05 — THE CORE (Central Quantum Facility + Boss: Core Sentinel)
  // =========================================================================
  SectorDef(
    index: 5,
    code: 'SECTOR 05',
    nameAr: 'القطاع 05 — النواة',
    nameEn: 'SECTOR 05 — THE CORE',
    objectiveAr: 'عطّل أنظمة النواة واهزم حارس الدفاع الآلي',
    objectiveEn: 'Disable Core defenses and defeat the Defense Core Sentinel',
    bgAsset: 'assets/images/sector_5.jpg',
    accentColor: const Color(0xFFA855F7),
    secondaryColor: const Color(0xFF6366F1),
    fogColor: const Color(0xFF170B2E),
    floorTopColor: const Color(0xFF3E2668),
    ambientDarkness: 0.30,
    worldWidth: 3900,
    worldHeight: 720,
    spawnX: 100,
    spawnY: 500,
    exitX: 3740,
    exitY: 460,
    exitRequiredBossId: 'boss_s5_sentinel',
    introLinesAr: [
      'القطاع 05 — النواة المركزية.',
      'صوت آلي: «لقد عدت يا مهندس… لن أسمح لك بإغلاق الشق الكمّي.»',
    ],
    introLinesEn: [
      'Sector 05 — The Central Core.',
      'AI Voice: "You returned, Architect… I will not let you seal the rift."',
    ],
    platforms: const [
      PlatformDef(x: 0, y: 580, w: 720, h: 160),
      PlatformDef(x: 840, y: 500, w: 180, h: 24, isMoving: true, moveDx: 200, moveDy: 0, moveSpeed: 1.4),
      PlatformDef(x: 1220, y: 580, w: 1080, h: 160),
      // Multi-level quantum conduits
      PlatformDef(x: 1380, y: 440, w: 220, h: 24),
      PlatformDef(x: 1720, y: 350, w: 240, h: 24),
      PlatformDef(x: 2040, y: 450, w: 180, h: 24),
      // Gate before Boss
      PlatformDef(x: 2260, y: 360, w: 34, h: 220, linkedPuzzleId: 'puz_s5_core', openWhenSolved: true),
      // Boss Arena
      PlatformDef(x: 2420, y: 580, w: 1480, h: 160),
      PlatformDef(x: 2640, y: 430, w: 220, h: 24),
      PlatformDef(x: 3180, y: 430, w: 220, h: 24),
      PlatformDef(x: 2910, y: 320, w: 220, h: 24),
      PlatformDef(x: 0, y: 0, w: 3900, h: 48),
    ],
    lasers: const [
      LaserDef(id: 'las_s5_1', x: 1520, y: 464, length: 116, vertical: true, cycleOn: 1.6, cycleOff: 1.3),
      LaserDef(id: 'las_s5_2', x: 1860, y: 374, length: 206, vertical: true, cycleOn: 1.5, cycleOff: 1.3),
    ],
    plates: const [],
    terminals: const [
      TerminalDef(
        id: 'puz_s5_core',
        x: 2140,
        y: 520,
        puzzleKind: PuzzleKind.energyRedirection,
        labelAr: 'مصفوفة عزل البلازما — النواة',
        labelEn: 'Plasma Containment Matrix',
        difficulty: 3,
      ),
    ],
    enemies: const [
      EnemySpawnDef(id: 'e_s5_d1', kind: EnemyKind.securityDrone, x: 960, y: 340, patrolMinX: 740, patrolMaxX: 1200),
      EnemySpawnDef(id: 'e_s5_h1', kind: EnemyKind.hunterRobot, x: 1560, y: 520, patrolMinX: 1260, patrolMaxX: 1840),
      EnemySpawnDef(id: 'e_s5_g1', kind: EnemyKind.heavyGuard, x: 1960, y: 510, patrolMinX: 1700, patrolMaxX: 2160),
      EnemySpawnDef(id: 'boss_s5_sentinel', kind: EnemyKind.bossCoreSentinel, x: 3300, y: 430, patrolMinX: 2500, patrolMaxX: 3640),
    ],
    pickups: const [
      PickupDef(id: 'pk_s5_dash', x: 1820, y: 315, kind: 'phase_dash'),
      PickupDef(id: 'pk_s5_log1', x: 520, y: 545, kind: 'log', logId: 'log_s5_1'),
      PickupDef(id: 'pk_s5_hp1', x: 2500, y: 545, kind: 'health'),
      PickupDef(id: 'pk_s5_en1', x: 2560, y: 545, kind: 'energy'),
    ],
    checkpoints: const [
      CheckpointDef(id: 'cp_s5_1', x: 1280, y: 520),
      CheckpointDef(id: 'cp_s5_2', x: 2480, y: 520),
    ],
  ),

  // =========================================================================
  // SECTOR 06 — ZERO POINT (Final Chamber + Final Boss: OMEGA-0)
  // =========================================================================
  SectorDef(
    index: 6,
    code: 'SECTOR 06',
    nameAr: 'القطاع 06 — نقطة الصفر',
    nameEn: 'SECTOR 06 — ZERO POINT',
    objectiveAr: 'واجه الكيان OMEGA-0 وأغلق الشق الكمّي إلى الأبد',
    objectiveEn: 'Confront OMEGA-0 and seal the quantum rift forever',
    bgAsset: 'assets/images/sector_6.jpg',
    accentColor: const Color(0xFF38BDF8),
    secondaryColor: const Color(0xFFFBBF24),
    fogColor: const Color(0xFF071120),
    floorTopColor: const Color(0xFF28415C),
    ambientDarkness: 0.22,
    worldWidth: 3400,
    worldHeight: 720,
    spawnX: 100,
    spawnY: 500,
    exitX: 3240,
    exitY: 460,
    exitRequiredBossId: 'boss_s6_omega',
    introLinesAr: [
      'القطاع 06 — نقطة الصفر.',
      'OMEGA-0: «أنا الخطوة التالية للتطور. لن توقفني الآن!»',
      'المواجهة الأخيرة تبدأ الآن.',
    ],
    introLinesEn: [
      'Sector 06 — ZERO POINT.',
      'OMEGA-0: "I am the next step of evolution. You cannot stop me!"',
      'The final confrontation begins.',
    ],
    platforms: const [
      PlatformDef(x: 0, y: 580, w: 940, h: 160),
      PlatformDef(x: 1060, y: 500, w: 180, h: 24, isMoving: true, moveDx: 0, moveDy: -110, moveSpeed: 1.5),
      PlatformDef(x: 1360, y: 580, w: 500, h: 160),
      PlatformDef(x: 1820, y: 360, w: 34, h: 220, linkedPuzzleId: 'puz_s6_final', openWhenSolved: true),
      // Grand Final Boss Arena
      PlatformDef(x: 1940, y: 580, w: 1460, h: 160),
      PlatformDef(x: 2140, y: 440, w: 220, h: 24),
      PlatformDef(x: 2560, y: 340, w: 260, h: 24),
      PlatformDef(x: 2980, y: 440, w: 220, h: 24),
      PlatformDef(x: 0, y: 0, w: 3400, h: 48),
    ],
    lasers: const [
      LaserDef(id: 'las_s6_1', x: 620, y: 380, length: 200, vertical: true, cycleOn: 1.5, cycleOff: 1.2),
      LaserDef(id: 'las_s6_2', x: 1520, y: 380, length: 200, vertical: true, cycleOn: 1.4, cycleOff: 1.2),
    ],
    plates: const [],
    terminals: const [
      TerminalDef(
        id: 'puz_s6_final',
        x: 1700,
        y: 520,
        puzzleKind: PuzzleKind.securityTerminal,
        labelAr: 'تفعيل مفتاح الإيقاف الطارئ — ZERO POINT',
        labelEn: 'Activate ZERO POINT Kill-Switch',
        difficulty: 3,
      ),
    ],
    enemies: const [
      EnemySpawnDef(id: 'e_s6_h1', kind: EnemyKind.hunterRobot, x: 760, y: 520, patrolMinX: 520, patrolMaxX: 900),
      EnemySpawnDef(id: 'boss_s6_omega', kind: EnemyKind.bossOmegaZero, x: 2740, y: 400, patrolMinX: 2040, patrolMaxX: 3260),
    ],
    pickups: const [
      PickupDef(id: 'pk_s6_log1', x: 340, y: 545, kind: 'log', logId: 'log_s6_1'),
      PickupDef(id: 'pk_s6_hp1', x: 2020, y: 545, kind: 'health'),
      PickupDef(id: 'pk_s6_en1', x: 2080, y: 545, kind: 'energy'),
    ],
    checkpoints: const [
      CheckpointDef(id: 'cp_s6_1', x: 1440, y: 520),
      CheckpointDef(id: 'cp_s6_2', x: 2000, y: 520),
    ],
  ),
];
