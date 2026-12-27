import 'package:flutter/material.dart';
import '../models/game_state.dart';
import '../services/audio_service.dart';
import '../services/save_service.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback? onSettingsChanged;
  const SettingsScreen({super.key, this.onSettingsChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late GameSettings _s;

  @override
  void initState() {
    super.initState();
    _s = SaveService.instance.settings;
  }

  Future<void> _update(GameSettings next) async {
    setState(() => _s = next);
    await SaveService.instance.saveSettings(next);
    await AudioService.instance.updateVolumes();
    widget.onSettingsChanged?.call();
  }

  bool get isAr => _s.language == AppLanguage.ar;
  String tr(String ar, String en) => isAr ? ar : en;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF070D19),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0C1524),
          foregroundColor: Colors.white,
          title: Text(tr('الإعدادات', 'Settings'),
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          children: [
            _sectionTitle(tr('الرسوميات والعرض', 'Graphics & Display')),
            _card(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tr('جودة الرسوميات', 'Graphics Quality'),
                          style: const TextStyle(color: Colors.white)),
                      SegmentedButton<GraphicsQuality>(
                        segments: [
                          ButtonSegment(
                              value: GraphicsQuality.low,
                              label: Text(tr('منخفض', 'Low'))),
                          ButtonSegment(
                              value: GraphicsQuality.medium,
                              label: Text(tr('متوسط', 'Medium'))),
                          ButtonSegment(
                              value: GraphicsQuality.high,
                              label: Text(tr('عالي', 'High'))),
                        ],
                        selected: {_s.graphicsQuality},
                        onSelectionChanged: (v) =>
                            _update(_s.copyWith(graphicsQuality: v.first)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _sliderRow(
                    label: tr('سطوع الشاشة', 'Screen Brightness'),
                    value: _s.brightness,
                    min: 0.5,
                    max: 1.0,
                    onChanged: (v) => _update(_s.copyWith(brightness: v)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionTitle(tr('الصوت', 'Audio')),
            _card(
              child: Column(
                children: [
                  _sliderRow(
                    label: tr('صوت المؤثرات', 'SFX Volume'),
                    value: _s.sfxVolume,
                    min: 0.0,
                    max: 1.0,
                    onChanged: (v) => _update(_s.copyWith(sfxVolume: v)),
                  ),
                  _sliderRow(
                    label: tr('صوت الموسيقى', 'Music Volume'),
                    value: _s.musicVolume,
                    min: 0.0,
                    max: 1.0,
                    onChanged: (v) => _update(_s.copyWith(musicVolume: v)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionTitle(tr('تخصيص أزرار التحكم', 'Touch Controls')),
            _card(
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(tr('استخدام عصا التحكم الافتراضية', 'Virtual Joystick'),
                        style: const TextStyle(color: Colors.white)),
                    value: _s.useVirtualJoystick,
                    activeThumbColor: const Color(0xFF00E5FF),
                    onChanged: (v) =>
                        _update(_s.copyWith(useVirtualJoystick: v)),
                  ),
                  _sliderRow(
                    label: tr('حجم الأزرار', 'Button Size'),
                    value: _s.controlSize,
                    min: 0.75,
                    max: 1.35,
                    onChanged: (v) => _update(_s.copyWith(controlSize: v)),
                  ),
                  _sliderRow(
                    label: tr('شفافية الأزرار', 'Button Opacity'),
                    value: _s.controlOpacity,
                    min: 0.35,
                    max: 1.0,
                    onChanged: (v) => _update(_s.copyWith(controlOpacity: v)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionTitle(tr('اللغة', 'Language')),
            _card(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(tr('لغة الواجهة والقصة', 'Game Language'),
                      style: const TextStyle(color: Colors.white)),
                  SegmentedButton<AppLanguage>(
                    segments: const [
                      ButtonSegment(value: AppLanguage.ar, label: Text('العربية')),
                      ButtonSegment(value: AppLanguage.en, label: Text('English')),
                    ],
                    selected: {_s.language},
                    onSelectionChanged: (v) =>
                        _update(_s.copyWith(language: v.first)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            color: Color(0xFF00E5FF),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      );

  Widget _card({required Widget child}) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF0F192B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12),
        ),
        child: child,
      );

  Widget _sliderRow({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 150,
          child: Text(label, style: const TextStyle(color: Colors.white70)),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            activeColor: const Color(0xFF00E5FF),
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 44,
          child: Text(
            '${(value * 100).round()}%',
            textAlign: TextAlign.end,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }
}
