import 'package:flutter/material.dart';
import '../engine/game_engine.dart';
import '../models/sector_data.dart';

class HudOverlay extends StatelessWidget {
  final GameEngine engine;
  final VoidCallback onPause;
  final VoidCallback onOpenCodex;

  const HudOverlay({
    super.key,
    required this.engine,
    required this.onPause,
    required this.onOpenCodex,
  });

  @override
  Widget build(BuildContext context) {
    final isAr = engine.isArabic;
    final save = engine.saveData;
    final sector = engine.sector;
    final boss = engine.activeBoss;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Stack(
        children: [
          // Top bar: Health/Energy/Weapon + Objective + Pause/Codex
          Positioned(
            top: 10,
            left: 16,
            right: 16,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Health & Energy Bars
                Container(
                  width: 220,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A1220).withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: sector.accentColor.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _statBar(
                        label: isAr ? 'الصحة' : 'HP',
                        value: save.health,
                        max: save.maxHealth,
                        color: const Color(0xFF22C55E),
                      ),
                      const SizedBox(height: 6),
                      _statBar(
                        label: isAr ? 'الطاقة' : 'EN',
                        value: save.energy,
                        max: save.maxEnergy,
                        color: const Color(0xFF00E5FF),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            save.hasEnergyWeapon ? Icons.bolt : Icons.flash_on,
                            size: 14,
                            color: sector.accentColor,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              save.hasEnergyWeapon
                                  ? (isAr ? 'نصل البلازما + بندقية النبض' : 'Plasma Blade + Pulse')
                                  : (isAr ? 'نصل البلازما' : 'Plasma Blade'),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // Sector & Objective Indicator
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A1220).withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              isAr ? sector.nameAr : sector.nameEn,
                              style: TextStyle(
                                color: sector.accentColor,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              isAr ? sector.objectiveAr : sector.objectiveEn,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                      // Boss HP Bar
                      if (boss != null && boss.alive) ...[
                        const SizedBox(height: 8),
                        _buildBossBar(boss, isAr),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // Codex & Pause Buttons
                Row(
                  children: [
                    _HudIconBtn(
                      icon: Icons.menu_book_rounded,
                      badge: '${save.collectedLogs.length}',
                      onTap: onOpenCodex,
                    ),
                    const SizedBox(width: 8),
                    _HudIconBtn(
                      icon: Icons.pause_rounded,
                      onTap: onPause,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Dynamic Notification Banner
          if (engine.bannerTimer > 0 && engine.bannerMessageAr != null)
            Positioned(
              top: boss != null && boss.alive ? 116 : 76,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B1424).withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: sector.accentColor),
                  ),
                  child: Text(
                    isAr ? engine.bannerMessageAr! : engine.bannerMessageEn!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

          // Interaction Prompt
          if (engine.interactPromptAr != null)
            Positioned(
              bottom: 92,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF064E3B).withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF34D399)),
                  ),
                  child: Text(
                    isAr ? engine.interactPromptAr! : engine.interactPromptEn!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _statBar({
    required String label,
    required double value,
    required double max,
    required Color color,
  }) {
    final pct = (value / max).clamp(0.0, 1.0);
    return Row(
      children: [
        SizedBox(
          width: 34,
          child: Text(
            label,
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 10.5,
                fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 8,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 28,
          child: Text(
            '${value.round()}',
            textAlign: TextAlign.end,
            style: const TextStyle(
                color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildBossBar(RuntimeEnemy boss, bool isAr) {
    final name = boss.def.kind == EnemyKind.bossWarden
        ? (isAr ? 'الحارس المدرّع MK-IV' : 'ARMORED WARDEN MK-IV')
        : boss.def.kind == EnemyKind.bossCoreSentinel
            ? (isAr ? 'حارس النواة الآلي' : 'DEFENSE CORE SENTINEL')
            : (isAr ? 'OMEGA-0 — نواة نقطة الصفر' : 'OMEGA-0 — ZERO POINT CORE');

    return Container(
      width: 320,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1F0A14).withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFF3B5C)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name,
                  style: const TextStyle(
                      color: Color(0xFFFF7A8A),
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold)),
              Text(
                isAr ? 'المرحلة ${boss.bossPhase}/3' : 'PHASE ${boss.bossPhase}/3',
                style: const TextStyle(color: Colors.amberAccent, fontSize: 10.5),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (boss.hp / boss.maxHp).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation(Color(0xFFFF3B5C)),
            ),
          ),
        ],
      ),
    );
  }
}

class _HudIconBtn extends StatelessWidget {
  final IconData icon;
  final String? badge;
  final VoidCallback onTap;

  const _HudIconBtn({required this.icon, this.badge, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF0A1220).withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white24),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          if (badge != null)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(badge!,
                    style: const TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
    );
  }
}
