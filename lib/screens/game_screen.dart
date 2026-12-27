import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import '../engine/game_engine.dart';
import '../engine/game_renderer.dart';
import '../models/game_state.dart';
import '../services/audio_service.dart';
import '../services/save_service.dart';
import '../widgets/cinematic_overlay.dart';
import '../widgets/codex_modal.dart';
import '../widgets/hud_overlay.dart';
import '../widgets/mobile_controls.dart';
import '../widgets/puzzle_modal.dart';
import 'settings_screen.dart';

class GameScreen extends StatefulWidget {
  final SaveData initialSave;

  const GameScreen({super.key, required this.initialSave});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late GameEngine _engine;
  late Ticker _ticker;
  Duration _lastElapsed = Duration.zero;
  ui.Image? _bgImage;
  final Map<String, ui.Image> _heroSprites = {};
  int _loadedBgSector = -1;
  bool _showCodex = false;
  Size _viewportSize = const Size(1280, 720);
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _engine = GameEngine(widget.initialSave);
    _engine.addListener(_onEngineUpdate);
    _loadSectorBackground(_engine.sector.index);
    _loadHeroSprites();
    _ticker = createTicker(_onTick)..start();
  }

  Future<void> _loadHeroSprites() async {
    const keys = ['idle', 'run', 'jump', 'attack', 'crouch'];
    for (final k in keys) {
      try {
        final data = await rootBundle.load('assets/images/hero_$k.png');
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        final frame = await codec.getNextFrame();
        if (mounted) {
          _heroSprites[k] = frame.image;
        }
      } catch (_) {}
    }
    if (mounted) setState(() {});
  }

  void _onEngineUpdate() {
    if (_loadedBgSector != _engine.sector.index) {
      _loadSectorBackground(_engine.sector.index);
    }
    if (mounted) setState(() {});
  }

  Future<void> _loadSectorBackground(int sectorIndex) async {
    _loadedBgSector = sectorIndex;
    try {
      final data = await rootBundle.load('assets/images/sector_$sectorIndex.jpg');
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      if (mounted && _loadedBgSector == sectorIndex) {
        setState(() => _bgImage = frame.image);
      }
    } catch (_) {}
  }

  void _onTick(Duration elapsed) {
    final dt = _lastElapsed == Duration.zero
        ? 0.016
        : (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    _engine.update(dt, _viewportSize);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _engine.removeListener(_onEngineUpdate);
    _engine.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleKey(KeyEvent event) {
    final down = event is KeyDownEvent || event is KeyRepeatEvent;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      _engine.inputMoveX = down ? -1 : (_engine.inputMoveX < 0 ? 0 : _engine.inputMoveX);
    } else if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.keyD) {
      _engine.inputMoveX = down ? 1 : (_engine.inputMoveX > 0 ? 0 : _engine.inputMoveX);
    } else if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.keyW) {
      _engine.inputMoveY = down ? -1 : 0;
    } else if (key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.keyS) {
      _engine.inputMoveY = down ? 1 : 0;
      _engine.inputCrouch = down;
    } else if (event is KeyDownEvent) {
      if (key == LogicalKeyboardKey.space) _engine.triggerJump();
      if (key == LogicalKeyboardKey.keyJ) _engine.triggerMelee();
      if (key == LogicalKeyboardKey.keyK) _engine.triggerSpecial();
      if (key == LogicalKeyboardKey.keyE) _engine.triggerInteract();
      if (key == LogicalKeyboardKey.escape) {
        setState(() => _engine.paused = !_engine.paused);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAr = _engine.isArabic;
    final brightness = SaveService.instance.settings.brightness;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          setState(() => _engine.paused = !_engine.paused);
        }
      },
      child: KeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _handleKey,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: LayoutBuilder(
            builder: (context, constraints) {
              _viewportSize = Size(constraints.maxWidth, constraints.maxHeight);
              return Stack(
                fit: StackFit.expand,
                children: [
                  // 2.5D Game World Canvas
                  RepaintBoundary(
                    child: CustomPaint(
                      painter: GameRenderer(
                        engine: _engine,
                        bgImage: _bgImage,
                        heroSprites: _heroSprites,
                      ),
                      size: _viewportSize,
                    ),
                  ),

                  // HUD Overlay
                  HudOverlay(
                    engine: _engine,
                    onPause: () {
                      AudioService.instance.playSfx('sfx_ui.wav');
                      setState(() => _engine.paused = true);
                    },
                    onOpenCodex: () {
                      AudioService.instance.playSfx('sfx_ui.wav');
                      setState(() {
                        _engine.paused = true;
                        _showCodex = true;
                      });
                    },
                  ),

                  // Mobile Multi-Touch Controls
                  Positioned.fill(
                    child: MobileControls(engine: _engine),
                  ),

                  // Interactive Puzzle Overlay
                  if (_engine.activePuzzle != null)
                    PuzzleModal(
                      terminal: _engine.activePuzzle!,
                      isArabic: isAr,
                      onSolved: () =>
                          _engine.onPuzzleSolved(_engine.activePuzzle!.id),
                      onClose: _engine.closePuzzle,
                    ),

                  // Codex Modal
                  if (_showCodex)
                    CodexModal(
                      collectedIds: _engine.saveData.collectedLogs,
                      isArabic: isAr,
                      onClose: () {
                        setState(() {
                          _showCodex = false;
                          _engine.paused = false;
                        });
                      },
                    ),

                  // Cinematic Sequence Overlay
                  if (_engine.activeCinematic != null)
                    CinematicOverlay(
                      sequence: _engine.activeCinematic!,
                      isArabic: isAr,
                      onNext: _engine.advanceCinematic,
                      onSkip: _engine.skipCinematic,
                    ),

                  // Pause Menu
                  if (_engine.paused && !_showCodex)
                    _buildPauseMenu(isAr),

                  // Game Over Overlay
                  if (_engine.gameOver)
                    _buildEndOverlay(
                      isAr: isAr,
                      title: isAr ? 'انقطع الاتصال الحيوي' : 'SIGNAL LOST',
                      subtitle: isAr
                          ? 'فشل درع البذلة. العودة إلى آخر نقطة حفظ؟'
                          : 'Exo-suit integrity failed. Return to last checkpoint?',
                      primaryLabel:
                          isAr ? 'إعادة من نقطة الحفظ' : 'Restart Checkpoint',
                      onPrimary: _engine.restartCheckpoint,
                      accent: const Color(0xFFFF3B5C),
                    ),

                  // Victory Overlay
                  if (_engine.victory)
                    _buildEndOverlay(
                      isAr: isAr,
                      title: isAr ? 'اكتملت المهمة — ZERO POINT' : 'MISSION COMPLETE',
                      subtitle: isAr
                          ? 'أغلقت الشق الكمّي ودمّرت نواة OMEGA-0 بنجاح!'
                          : 'You sealed the quantum rift and destroyed OMEGA-0!',
                      primaryLabel: isAr ? 'القائمة الرئيسية' : 'Main Menu',
                      onPrimary: () {
                        AudioService.instance.playBgm('bgm_menu.wav');
                        Navigator.of(context).pop();
                      },
                      accent: const Color(0xFF00E5FF),
                    ),

                  // Screen Brightness Adjustment Layer
                  if (brightness < 0.99)
                    IgnorePointer(
                      child: Container(
                        color: Colors.black.withValues(alpha: (1.0 - brightness) * 0.75),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPauseMenu(bool isAr) {
    return Container(
      color: Colors.black.withValues(alpha: 0.78),
      alignment: Alignment.center,
      child: Directionality(
        textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
        child: Container(
          width: 340,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFF0C1524),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF00E5FF), width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isAr ? 'إيقاف مؤقت' : 'PAUSED',
                style: const TextStyle(
                  color: Color(0xFF00E5FF),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              _menuBtn(
                isAr ? 'استئناف' : 'Resume',
                Icons.play_arrow_rounded,
                () => setState(() => _engine.paused = false),
                primary: true,
              ),
              const SizedBox(height: 10),
              _menuBtn(
                isAr ? 'إعادة نقطة الحفظ' : 'Restart Checkpoint',
                Icons.restart_alt_rounded,
                _engine.restartCheckpoint,
              ),
              const SizedBox(height: 10),
              _menuBtn(
                isAr ? 'الإعدادات' : 'Settings',
                Icons.settings_rounded,
                () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SettingsScreen(
                        onSettingsChanged: () => setState(() {}),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              _menuBtn(
                isAr ? 'القائمة الرئيسية' : 'Main Menu',
                Icons.home_rounded,
                () {
                  SaveService.instance.saveGame(_engine.saveData);
                  AudioService.instance.playBgm('bgm_menu.wav');
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEndOverlay({
    required bool isAr,
    required String title,
    required String subtitle,
    required String primaryLabel,
    required VoidCallback onPrimary,
    required Color accent,
  }) {
    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      alignment: Alignment.center,
      child: Directionality(
        textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF0C1524),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accent, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  style: TextStyle(
                      color: accent,
                      fontSize: 22,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 20),
              _menuBtn(primaryLabel, Icons.refresh, onPrimary, primary: true),
              const SizedBox(height: 10),
              _menuBtn(
                isAr ? 'القائمة الرئيسية' : 'Main Menu',
                Icons.home_rounded,
                () {
                  AudioService.instance.playBgm('bgm_menu.wav');
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuBtn(String label, IconData icon, VoidCallback onTap,
      {bool primary = false}) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor:
              primary ? const Color(0xFF00E5FF) : const Color(0xFF17253B),
          foregroundColor: primary ? Colors.black : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: () {
          AudioService.instance.playSfx('sfx_ui.wav');
          onTap();
        },
        icon: Icon(icon, size: 20),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
