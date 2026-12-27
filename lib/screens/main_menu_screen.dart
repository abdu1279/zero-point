import 'package:flutter/material.dart';
import '../models/game_state.dart';
import '../models/sector_data.dart';
import '../services/audio_service.dart';
import '../services/save_service.dart';
import 'credits_screen.dart';
import 'game_screen.dart';
import 'settings_screen.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    AudioService.instance.playBgm('bgm_menu.wav');
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _startNewGame() async {
    AudioService.instance.playSfx('sfx_ui.wav');
    const fresh = SaveData();
    await SaveService.instance.saveGame(fresh);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const GameScreen(initialSave: fresh)),
    );
    if (mounted) setState(() {});
  }

  Future<void> _continueGame() async {
    AudioService.instance.playSfx('sfx_ui.wav');
    final save = await SaveService.instance.loadGame() ?? const SaveData();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => GameScreen(initialSave: save)),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final settings = SaveService.instance.settings;
    final isAr = settings.language == AppLanguage.ar;
    final hasSave = SaveService.instance.hasSave;
    final savedSectorIdx = SaveService.instance.cachedSave?.currentSector ?? 1;
    final savedSector = kSectors[(savedSectorIdx - 1).clamp(0, 5)];

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF040812),
        body: Stack(
          fit: StackFit.expand,
          children: [
            // High-res 2.5D Key Art Background
            Image.asset(
              'assets/images/title_bg.jpg',
              fit: BoxFit.cover,
            ),
            // Cinematic dark gradient overlay for crisp text hierarchy
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: isAr ? Alignment.centerRight : Alignment.centerLeft,
                  end: isAr ? Alignment.centerLeft : Alignment.centerRight,
                  colors: [
                    const Color(0xFF040812).withValues(alpha: 0.90),
                    const Color(0xFF040812).withValues(alpha: 0.55),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            // Main Content
            SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
                child: Row(
                  children: [
                    SizedBox(
                      width: 310,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _pulseCtrl,
                            builder: (_, __) => Text(
                              'ZERO POINT',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 38,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 4,
                                shadows: [
                                  Shadow(
                                    color: const Color(0xFF00E5FF).withValues(
                                        alpha: 0.5 + _pulseCtrl.value * 0.4),
                                    blurRadius: 18,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isAr
                                ? 'نقطة الصفر — أسرار المنشأة المفقودة'
                                : 'SECRETS OF THE ABANDONED FACILITY',
                            style: const TextStyle(
                              color: Color(0xFF38BDF8),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 26),
                          if (hasSave) ...[
                            _MenuActionButton(
                              label: isAr ? 'متابعة' : 'CONTINUE',
                              subtitle: isAr
                                  ? savedSector.nameAr
                                  : savedSector.nameEn,
                              icon: Icons.play_arrow_rounded,
                              primary: true,
                              onTap: _continueGame,
                            ),
                            const SizedBox(height: 10),
                          ],
                          _MenuActionButton(
                            label: isAr ? 'لعبة جديدة' : 'NEW GAME',
                            icon: Icons.add_circle_outline_rounded,
                            primary: !hasSave,
                            onTap: _startNewGame,
                          ),
                          const SizedBox(height: 10),
                          _MenuActionButton(
                            label: isAr ? 'الإعدادات' : 'SETTINGS',
                            icon: Icons.tune_rounded,
                            onTap: () async {
                              AudioService.instance.playSfx('sfx_ui.wav');
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => SettingsScreen(
                                    onSettingsChanged: () => setState(() {}),
                                  ),
                                ),
                              );
                              if (mounted) setState(() {});
                            },
                          ),
                          const SizedBox(height: 10),
                          _MenuActionButton(
                            label: isAr ? 'الحقوق' : 'CREDITS',
                            icon: Icons.info_outline_rounded,
                            onTap: () {
                              AudioService.instance.playSfx('sfx_ui.wav');
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) => const CreditsScreen()),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    // Offline Badge & Version
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Text(
                          isAr
                              ? 'تعمل بدون إنترنت • 6 قطاعات • v1.0'
                              : 'OFFLINE • 6 SECTORS • v1.0',
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 11.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuActionButton extends StatelessWidget {
  final String label;
  final String? subtitle;
  final IconData icon;
  final bool primary;
  final VoidCallback onTap;

  const _MenuActionButton({
    required this.label,
    this.subtitle,
    required this.icon,
    this.primary = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            gradient: primary
                ? const LinearGradient(
                    colors: [Color(0xFF00E5FF), Color(0xFF0284C7)],
                  )
                : null,
            color: primary
                ? null
                : const Color(0xFF0F192B).withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: primary
                  ? const Color(0xFF7DD3FC)
                  : const Color(0xFF00E5FF).withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: primary ? Colors.black : const Color(0xFF00E5FF)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: primary ? Colors.black : Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: TextStyle(
                          color: primary ? Colors.black87 : Colors.white60,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
