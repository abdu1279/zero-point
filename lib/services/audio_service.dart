import 'package:audioplayers/audioplayers.dart';
import 'save_service.dart';

class AudioService {
  static final AudioService instance = AudioService._();
  AudioService._();

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final List<AudioPlayer> _sfxPool = List.generate(6, (_) => AudioPlayer());
  int _poolIdx = 0;
  String? _currentBgm;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      for (final p in _sfxPool) {
        await p.setReleaseMode(ReleaseMode.stop);
      }
    } catch (_) {}
  }

  Future<void> updateVolumes() async {
    final s = SaveService.instance.settings;
    try {
      await _bgmPlayer.setVolume(s.musicVolume.clamp(0.0, 1.0));
    } catch (_) {}
  }

  Future<void> playBgm(String assetFile) async {
    if (_currentBgm == assetFile) return;
    _currentBgm = assetFile;
    final vol = SaveService.instance.settings.musicVolume;
    try {
      await _bgmPlayer.stop();
      await _bgmPlayer.setVolume(vol.clamp(0.0, 1.0));
      await _bgmPlayer.play(AssetSource('audio/$assetFile'));
    } catch (_) {}
  }

  Future<void> stopBgm() async {
    _currentBgm = null;
    try {
      await _bgmPlayer.stop();
    } catch (_) {}
  }

  void playSfx(String assetFile, {double volumeScale = 1.0}) {
    final vol =
        (SaveService.instance.settings.sfxVolume * volumeScale).clamp(0.0, 1.0);
    if (vol <= 0.01) return;
    final player = _sfxPool[_poolIdx];
    _poolIdx = (_poolIdx + 1) % _sfxPool.length;
    try {
      player.stop().then((_) {
        player.setVolume(vol);
        player.play(AssetSource('audio/$assetFile'));
      });
    } catch (_) {}
  }
}
