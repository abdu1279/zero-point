import 'package:flutter/material.dart';
import '../engine/game_engine.dart';

class CinematicOverlay extends StatelessWidget {
  final CinematicSequence sequence;
  final bool isArabic;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const CinematicOverlay({
    super.key,
    required this.sequence,
    required this.isArabic,
    required this.onNext,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final lines = isArabic ? sequence.linesAr : sequence.linesEn;
    final text = lines[sequence.currentIndex.clamp(0, lines.length - 1)];
    final title = isArabic ? sequence.titleAr : sequence.titleEn;

    return GestureDetector(
      onTap: onNext,
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Container(
          color: Colors.black.withValues(alpha: 0.45),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top letterbox bar
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                color: Colors.black.withValues(alpha: 0.92),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF00E5FF),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          title,
                          style: const TextStyle(
                            color: Color(0xFF00E5FF),
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: onSkip,
                      child: Text(
                        isArabic ? 'تخطي' : 'SKIP',
                        style: const TextStyle(color: Colors.white60),
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom letterbox subtitle bar
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                color: Colors.black.withValues(alpha: 0.92),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        text,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          height: 1.45,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00E5FF),
                        foregroundColor: Colors.black,
                      ),
                      onPressed: onNext,
                      child: Text(
                        sequence.currentIndex == lines.length - 1
                            ? (isArabic ? 'متابعة' : 'CONTINUE')
                            : (isArabic ? 'التالي' : 'NEXT'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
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
