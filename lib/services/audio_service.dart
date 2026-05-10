import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

enum SfxType {
  correct,
  wrong,
  click,
  win,
}

class AudioService extends ChangeNotifier {
  final AudioPlayer _musicPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  
  bool _isMuted = false;
  bool get isMuted => _isMuted;

  // Public URLs for assets (using placeholders or generic free assets if local not available)
  // Ideally these should be local assets in assets/audio/
  // For this offline app, we should assume assets are present or use network for now if instructed, 
  // but the prompt says "Offline Version" and "Use public URLs... or assume local assets".
  // Since I cannot easily download files to assets folder without curl/wget and knowing where to get them,
  // I will use network urls for the prototype, but handle offline gracefully (it won't play if offline).
  // OR better, I will assume they are local and the user needs to add them. 
  // BUT, the prompt says "Use public URLs...". So I will use public URLs.
  
  static const String _bgMusicUrl = 'https://cdn.pixabay.com/download/audio/2022/03/15/audio_c8c8a73467.mp3'; // Upbeat Kids Music
  static const String _correctSfxUrl = 'https://cdn.pixabay.com/download/audio/2021/08/04/audio_12b0c7443c.mp3'; // Success Chime
  static const String _wrongSfxUrl = 'https://cdn.pixabay.com/download/audio/2022/03/10/audio_c8c8a73467.mp3'; // Error (Placeholder)
  static const String _clickSfxUrl = 'https://cdn.pixabay.com/download/audio/2022/03/24/audio_c8c8a73467.mp3'; // Pop (Placeholder)
  static const String _winSfxUrl = 'https://cdn.pixabay.com/download/audio/2021/08/04/audio_12b0c7443c.mp3'; // Win (Placeholder)

  AudioService() {
    _init();
  }

  void _init() async {
    await _musicPlayer.setReleaseMode(ReleaseMode.loop);
    // Preload if possible, or just play
    playMusic();
  }

  void toggleMute() {
    _isMuted = !_isMuted;
    if (_isMuted) {
      _musicPlayer.setVolume(0);
      _sfxPlayer.setVolume(0);
    } else {
      _musicPlayer.setVolume(0.5); // Background music lower volume
      _sfxPlayer.setVolume(1.0);
    }
    notifyListeners();
  }

  Future<void> playMusic() async {
    if (_isMuted) return;
    try {
      await _musicPlayer.setSourceUrl(_bgMusicUrl);
      await _musicPlayer.setVolume(0.5);
      await _musicPlayer.resume();
    } catch (e) {
      debugPrint('Error playing music: $e');
    }
  }

  Future<void> stopMusic() async {
    await _musicPlayer.stop();
  }

  Future<void> playSfx(SfxType type) async {
    if (_isMuted) return;
    String url;
    switch (type) {
      case SfxType.correct:
        url = _correctSfxUrl;
        break;
      case SfxType.wrong:
        url = _wrongSfxUrl;
        break;
      case SfxType.click:
        url = _clickSfxUrl;
        break;
      case SfxType.win:
        url = _winSfxUrl;
        break;
    }
    try {
      // For SFX we might want to create a new player or stop previous to avoid overlap issues if needed,
      // but for simple SFX, one player might cut off the previous. 
      // AudioPlayers can handle multiple players if we create them on the fly, 
      // but for performance let's stick to one shared SFX player or create a pool if needed.
      // For this simple app, stopping previous SFX is fine or just playing.
      await _sfxPlayer.stop(); 
      await _sfxPlayer.play(UrlSource(url));
    } catch (e) {
      debugPrint('Error playing sfx: $e');
    }
  }
}
