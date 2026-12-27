import 'package:flutter/material.dart';
import '../models/audio_log.dart';

class CodexModal extends StatelessWidget {
  final List<String> collectedIds;
  final bool isArabic;
  final VoidCallback onClose;

  const CodexModal({
    super.key,
    required this.collectedIds,
    required this.isArabic,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final logs =
        kAudioLogs.where((l) => collectedIds.contains(l.id)).toList();

    return Container(
      color: Colors.black.withValues(alpha: 0.8),
      alignment: Alignment.center,
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Container(
          width: 560,
          height: 340,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF0C1524),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFBBF24), width: 1.5),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.folder_special, color: Color(0xFFFBBF24)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isArabic
                          ? 'الأرشيف السري والتسجيلات الصوتية (${logs.length}/${kAudioLogs.length})'
                          : 'Classified Logs & Recordings (${logs.length}/${kAudioLogs.length})',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: onClose,
                  ),
                ],
              ),
              const Divider(color: Colors.white12),
              Expanded(
                child: logs.isEmpty
                    ? Center(
                        child: Text(
                          isArabic
                              ? 'لم تعثر على أي تسجيلات بعد. استكشف المنشأة لاكتشاف حقيقة ZERO POINT.'
                              : 'No logs recovered yet. Explore the facility to uncover the truth.',
                          style: const TextStyle(color: Colors.white60),
                        ),
                      )
                    : ListView.separated(
                        itemCount: logs.length,
                        separatorBuilder: (_, __) =>
                            const Divider(color: Colors.white12),
                        itemBuilder: (_, i) {
                          final l = logs[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFBBF24)
                                            .withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        l.code,
                                        style: const TextStyle(
                                          color: Color(0xFFFBBF24),
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        isArabic ? l.titleAr : l.titleEn,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  isArabic ? l.authorAr : l.authorEn,
                                  style: const TextStyle(
                                      color: Color(0xFF38BDF8), fontSize: 11.5),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isArabic ? l.bodyAr : l.bodyEn,
                                  style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      height: 1.4),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
