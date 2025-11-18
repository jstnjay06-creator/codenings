import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class MusicPlayerService {
  static final MusicPlayerService _instance = MusicPlayerService._internal();
  late AudioPlayer _audioPlayer;

  MusicPlayerService._internal() {
    _audioPlayer = AudioPlayer();
    _setupListeners();
  }

  factory MusicPlayerService() {
    return _instance;
  }

  void _setupListeners() {
    _audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
      debugPrint('🎵 Player state: $state');
    });

    _audioPlayer.onDurationChanged.listen((Duration duration) {
      debugPrint('⏱️ Duration: ${duration.inSeconds}s');
    });

    _audioPlayer.onPositionChanged.listen((Duration position) {
      debugPrint('📍 Position: ${position.inSeconds}s');
    });
  }

  /// Play music from assets folder
  /// Example: playAssetMusic('assets/music/Aikee.mp3')
  Future<void> playAssetMusic(String assetPath) async {
    try {
      // Stop and release previous audio
      await _audioPlayer.stop();

      debugPrint('🎵 Attempting to play asset: $assetPath');

      // Normalize path (remove backslashes)
      final normalizedPath = assetPath.replaceAll('\\', '/');
      debugPrint('🎵 Normalized path: $normalizedPath');

      // Try to play from asset using the provided path first
      try {
        await _audioPlayer.play(AssetSource(normalizedPath));
        debugPrint('✅ Now playing: $normalizedPath');
        return;
      } catch (e) {
        debugPrint('⚠️ Failed to play with path "$normalizedPath": $e');
      }

      // Fallback: try without a leading `assets/` prefix (some setups expect that)
      final withoutAssetsPrefix = normalizedPath.replaceFirst(RegExp(r'^assets/'), '');
      try {
        debugPrint('🎵 Trying fallback asset path: $withoutAssetsPrefix');
        await _audioPlayer.play(AssetSource(withoutAssetsPrefix));
        debugPrint('✅ Now playing (fallback): $withoutAssetsPrefix');
        return;
      } catch (e) {
        debugPrint('❌ Fallback also failed: $e');
      }
    } catch (e) {
      debugPrint('❌ Error playing music: $e');
      debugPrint('Stack trace: $e');
    }
  }

  /// Pause the current music
  Future<void> pauseMusic() async {
    try {
      await _audioPlayer.pause();
      debugPrint('⏸️ Music paused');
    } catch (e) {
      debugPrint('❌ Error pausing music: $e');
    }
  }

  /// Resume the paused music
  Future<void> resumeMusic() async {
    try {
      await _audioPlayer.resume();
      debugPrint('▶️ Music resumed');
    } catch (e) {
      debugPrint('❌ Error resuming music: $e');
    }
  }

  /// Stop the music and release resources
  Future<void> stopMusic() async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.release();
      debugPrint('⏹️ Music stopped and released');
    } catch (e) {
      debugPrint('❌ Error stopping music: $e');
    }
  }

  /// Seek to a specific position in the music
  Future<void> seekToPosition(Duration position) async {
    try {
      await _audioPlayer.seek(position);
      debugPrint('⏩ Seeked to: ${position.inSeconds}s');
    } catch (e) {
      debugPrint('❌ Error seeking music: $e');
    }
  }

  /// Get duration stream
  Stream<Duration> getDurationStream() => _audioPlayer.onDurationChanged;

  /// Get position stream
  Stream<Duration> getPositionStream() => _audioPlayer.onPositionChanged;

  /// Get player state stream
  Stream<PlayerState> getPlayerStateStream() =>
      _audioPlayer.onPlayerStateChanged;

  /// Get current duration
  Future<Duration?> getCurrentDuration() async {
    return await _audioPlayer.getDuration();
  }

  /// Get current position
  Future<Duration?> getCurrentPosition() async {
    return await _audioPlayer.getCurrentPosition();
  }

  /// Dispose the audio player (cleanup)
  void dispose() {
    _audioPlayer.dispose();
  }
}
