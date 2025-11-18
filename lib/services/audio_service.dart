import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  late AudioPlayer _audioPlayer;
  String assetPath = 'assets/music/';

  AudioService._internal() {
    _audioPlayer = AudioPlayer();
  }

  factory AudioService() {
    return _instance;
  }

  Future<void> playMusic(String assetPath) async {
    try {
      debugPrint('🎵 Attempting to play: $assetPath');
      // Ensure the path doesn't have double slashes or incorrect format
      final cleanPath = assetPath.replaceAll('\\', '/');
      debugPrint('🎵 Clean path: $cleanPath');
      await _audioPlayer.play(AssetSource(cleanPath));
      debugPrint('✅ Playing: $cleanPath');
    } catch (e) {
      debugPrint('❌ Error playing music: $e');
      debugPrint('Stack trace: $e');
    }
  }

  Future<void> pauseMusic() async {
    try {
      await _audioPlayer.pause();
    } catch (e) {
      debugPrint('Error pausing music: $e');
    }
  }

  Future<void> resumeMusic() async {
    try {
      await _audioPlayer.resume();
    } catch (e) {
      debugPrint('Error resuming music: $e');
    }
  }

  Future<void> stopMusic() async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.release();
      debugPrint('✅ Music stopped and released');
    } catch (e) {
      debugPrint('❌ Error stopping music: $e');
    }
  }

  Future<void> seekMusic(Duration duration) async {
    try {
      await _audioPlayer.seek(duration);
    } catch (e) {
      debugPrint('Error seeking music: $e');
    }
  }

  Stream<Duration> getDurationStream() {
    return _audioPlayer.onDurationChanged;
  }

  Stream<Duration> getPositionStream() {
    return _audioPlayer.onPositionChanged;
  }

  Stream<PlayerState> getPlayerStateStream() {
    return _audioPlayer.onPlayerStateChanged;
  }

  Future<Duration?> getDuration() async {
    return await _audioPlayer.getDuration();
  }

  Future<Duration?> getPosition() async {
    return await _audioPlayer.getCurrentPosition();
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}
