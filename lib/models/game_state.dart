import 'dart:convert';

enum GraphicsQuality { low, medium, high }

enum AppLanguage { ar, en }

class GameSettings {
  final GraphicsQuality graphicsQuality;
  final double sfxVolume;
  final double musicVolume;
  final double controlSize; // 0.75 to 1.35
  final double controlOpacity; // 0.35 to 1.0
  final bool useVirtualJoystick;
  final double brightness; // 0.5 to 1.0
  final AppLanguage language;

  const GameSettings({
    this.graphicsQuality = GraphicsQuality.high,
    this.sfxVolume = 0.85,
    this.musicVolume = 0.65,
    this.controlSize = 1.0,
    this.controlOpacity = 0.78,
    this.useVirtualJoystick = false,
    this.brightness = 1.0,
    this.language = AppLanguage.ar,
  });

  GameSettings copyWith({
    GraphicsQuality? graphicsQuality,
    double? sfxVolume,
    double? musicVolume,
    double? controlSize,
    double? controlOpacity,
    bool? useVirtualJoystick,
    double? brightness,
    AppLanguage? language,
  }) {
    return GameSettings(
      graphicsQuality: graphicsQuality ?? this.graphicsQuality,
      sfxVolume: sfxVolume ?? this.sfxVolume,
      musicVolume: musicVolume ?? this.musicVolume,
      controlSize: controlSize ?? this.controlSize,
      controlOpacity: controlOpacity ?? this.controlOpacity,
      useVirtualJoystick: useVirtualJoystick ?? this.useVirtualJoystick,
      brightness: brightness ?? this.brightness,
      language: language ?? this.language,
    );
  }

  Map<String, dynamic> toJson() => {
        'graphicsQuality': graphicsQuality.index,
        'sfxVolume': sfxVolume,
        'musicVolume': musicVolume,
        'controlSize': controlSize,
        'controlOpacity': controlOpacity,
        'useVirtualJoystick': useVirtualJoystick,
        'brightness': brightness,
        'language': language.index,
      };

  factory GameSettings.fromJson(Map<String, dynamic> json) {
    return GameSettings(
      graphicsQuality: GraphicsQuality.values[
          (json['graphicsQuality'] as int? ?? 2).clamp(0, 2)],
      sfxVolume: (json['sfxVolume'] as num? ?? 0.85).toDouble().clamp(0.0, 1.0),
      musicVolume:
          (json['musicVolume'] as num? ?? 0.65).toDouble().clamp(0.0, 1.0),
      controlSize:
          (json['controlSize'] as num? ?? 1.0).toDouble().clamp(0.75, 1.35),
      controlOpacity:
          (json['controlOpacity'] as num? ?? 0.78).toDouble().clamp(0.35, 1.0),
      useVirtualJoystick: json['useVirtualJoystick'] as bool? ?? false,
      brightness:
          (json['brightness'] as num? ?? 1.0).toDouble().clamp(0.5, 1.0),
      language: AppLanguage.values[(json['language'] as int? ?? 0).clamp(0, 1)],
    );
  }
}

class SaveData {
  final int currentSector; // 1..6
  final double checkpointX;
  final double checkpointY;
  final String checkpointId;
  final double health;
  final double maxHealth;
  final double energy;
  final double maxEnergy;
  final bool hasDoubleJump;
  final bool hasEnergyWeapon;
  final bool hasPhaseDash;
  final int equippedWeapon; // 0 = Melee Plasma Blade, 1 = Pulse Carbine
  final List<String> collectedLogs;
  final List<String> solvedPuzzles;
  final List<String> defeatedBosses;
  final List<int> completedSectors;
  final int dataShards;
  final bool seenIntroCinematic;
  final int playTimeSeconds;

  const SaveData({
    this.currentSector = 1,
    this.checkpointX = 120,
    this.checkpointY = 420,
    this.checkpointId = 's1_start',
    this.health = 100,
    this.maxHealth = 100,
    this.energy = 100,
    this.maxEnergy = 100,
    this.hasDoubleJump = false,
    this.hasEnergyWeapon = false,
    this.hasPhaseDash = false,
    this.equippedWeapon = 0,
    this.collectedLogs = const [],
    this.solvedPuzzles = const [],
    this.defeatedBosses = const [],
    this.completedSectors = const [],
    this.dataShards = 0,
    this.seenIntroCinematic = false,
    this.playTimeSeconds = 0,
  });

  SaveData copyWith({
    int? currentSector,
    double? checkpointX,
    double? checkpointY,
    String? checkpointId,
    double? health,
    double? maxHealth,
    double? energy,
    double? maxEnergy,
    bool? hasDoubleJump,
    bool? hasEnergyWeapon,
    bool? hasPhaseDash,
    int? equippedWeapon,
    List<String>? collectedLogs,
    List<String>? solvedPuzzles,
    List<String>? defeatedBosses,
    List<int>? completedSectors,
    int? dataShards,
    bool? seenIntroCinematic,
    int? playTimeSeconds,
  }) {
    return SaveData(
      currentSector: currentSector ?? this.currentSector,
      checkpointX: checkpointX ?? this.checkpointX,
      checkpointY: checkpointY ?? this.checkpointY,
      checkpointId: checkpointId ?? this.checkpointId,
      health: health ?? this.health,
      maxHealth: maxHealth ?? this.maxHealth,
      energy: energy ?? this.energy,
      maxEnergy: maxEnergy ?? this.maxEnergy,
      hasDoubleJump: hasDoubleJump ?? this.hasDoubleJump,
      hasEnergyWeapon: hasEnergyWeapon ?? this.hasEnergyWeapon,
      hasPhaseDash: hasPhaseDash ?? this.hasPhaseDash,
      equippedWeapon: equippedWeapon ?? this.equippedWeapon,
      collectedLogs: collectedLogs ?? this.collectedLogs,
      solvedPuzzles: solvedPuzzles ?? this.solvedPuzzles,
      defeatedBosses: defeatedBosses ?? this.defeatedBosses,
      completedSectors: completedSectors ?? this.completedSectors,
      dataShards: dataShards ?? this.dataShards,
      seenIntroCinematic: seenIntroCinematic ?? this.seenIntroCinematic,
      playTimeSeconds: playTimeSeconds ?? this.playTimeSeconds,
    );
  }

  Map<String, dynamic> toJson() => {
        'currentSector': currentSector,
        'checkpointX': checkpointX,
        'checkpointY': checkpointY,
        'checkpointId': checkpointId,
        'health': health,
        'maxHealth': maxHealth,
        'energy': energy,
        'maxEnergy': maxEnergy,
        'hasDoubleJump': hasDoubleJump,
        'hasEnergyWeapon': hasEnergyWeapon,
        'hasPhaseDash': hasPhaseDash,
        'equippedWeapon': equippedWeapon,
        'collectedLogs': collectedLogs,
        'solvedPuzzles': solvedPuzzles,
        'defeatedBosses': defeatedBosses,
        'completedSectors': completedSectors,
        'dataShards': dataShards,
        'seenIntroCinematic': seenIntroCinematic,
        'playTimeSeconds': playTimeSeconds,
      };

  factory SaveData.fromJson(Map<String, dynamic> json) {
    return SaveData(
      currentSector: (json['currentSector'] as int? ?? 1).clamp(1, 6),
      checkpointX: (json['checkpointX'] as num? ?? 120).toDouble(),
      checkpointY: (json['checkpointY'] as num? ?? 420).toDouble(),
      checkpointId: json['checkpointId'] as String? ?? 's1_start',
      health: (json['health'] as num? ?? 100).toDouble(),
      maxHealth: (json['maxHealth'] as num? ?? 100).toDouble(),
      energy: (json['energy'] as num? ?? 100).toDouble(),
      maxEnergy: (json['maxEnergy'] as num? ?? 100).toDouble(),
      hasDoubleJump: json['hasDoubleJump'] as bool? ?? false,
      hasEnergyWeapon: json['hasEnergyWeapon'] as bool? ?? false,
      hasPhaseDash: json['hasPhaseDash'] as bool? ?? false,
      equippedWeapon: json['equippedWeapon'] as int? ?? 0,
      collectedLogs: List<String>.from(json['collectedLogs'] as List? ?? []),
      solvedPuzzles: List<String>.from(json['solvedPuzzles'] as List? ?? []),
      defeatedBosses: List<String>.from(json['defeatedBosses'] as List? ?? []),
      completedSectors:
          List<int>.from(json['completedSectors'] as List? ?? []),
      dataShards: json['dataShards'] as int? ?? 0,
      seenIntroCinematic: json['seenIntroCinematic'] as bool? ?? false,
      playTimeSeconds: json['playTimeSeconds'] as int? ?? 0,
    );
  }

  String encode() => jsonEncode(toJson());
  static SaveData decode(String raw) =>
      SaveData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}
