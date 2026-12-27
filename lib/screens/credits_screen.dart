import 'package:flutter/material.dart';
import '../models/game_state.dart';
import '../services/save_service.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isAr = SaveService.instance.settings.language == AppLanguage.ar;
    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF060B16),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0C1524),
          foregroundColor: Colors.white,
          title: Text(isAr ? 'الحقوق' : 'Credits'),
        ),
        body: Center(
          child: Container(
            width: 520,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF0F192B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: const Color(0xFF00E5FF).withValues(alpha: 0.4)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'ZERO POINT',
                  style: TextStyle(
                    color: Color(0xFF00E5FF),
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isAr
                      ? 'مغامرة خيال علمي ثنائية الأبعاد ونصف (2.5D)'
                      : '2.5D Sci-Fi Side-Scrolling Action Adventure',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const Divider(height: 28, color: Colors.white12),
                Text(
                  isAr
                      ? 'تصميم وبرمجة المحرك والمراحل الست والذكاء الاصطناعي\n'
                        'نظام الألغاز البيئية والزعماء متعددي المراحل\n'
                        'الصوتيات والموسيقى التصويرية تعمل بالكامل دون إنترنت'
                      : '2.5D Engine, 6-Sector World Design & Enemy AI\n'
                        'Environmental Puzzles & Multi-Phase Boss Encounters\n'
                        '100% Offline Audio & Persistent Save Architecture',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white70, height: 1.7, fontSize: 13.5),
                ),
                const SizedBox(height: 16),
                const Text(
                  'v1.0.0 — Android Edition',
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
