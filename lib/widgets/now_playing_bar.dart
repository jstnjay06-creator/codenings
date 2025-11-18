import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../services/music_player_service.dart';

class NowPlayingBar extends StatefulWidget {
  final String title;
  final String artist;
  final String imageUrl;
  final VoidCallback onStop;

  const NowPlayingBar({
    super.key,
    required this.title,
    required this.artist,
    required this.imageUrl,
    required this.onStop,
  });

  @override
  State<NowPlayingBar> createState() => _NowPlayingBarState();
}

class _NowPlayingBarState extends State<NowPlayingBar> {
  late MusicPlayerService _musicService;
  bool _isPlaying = true;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _musicService = MusicPlayerService();
    _setupStreams();
  }

  void _setupStreams() {
    _musicService.getDurationStream().listen((duration) {
      setState(() {
        _duration = duration;
      });
    });

    _musicService.getPositionStream().listen((position) {
      setState(() {
        _position = position;
      });
    });

    _musicService.getPlayerStateStream().listen((state) {
      setState(() {
        _isPlaying = state == PlayerState.playing;
      });
    });
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> _togglePlayPause() async {
    if (_isPlaying) {
      await _musicService.pauseMusic();
    } else {
      // Try to play the asset that matches the current title.
      // If the title already contains the extension, use it as-is.
      final name = widget.title.trim();
      final assetPath = name.toLowerCase().endsWith('.mp3')
          ? 'assets/music/$name'
          : 'assets/music/$name.mp3';
      await _musicService.playAssetMusic(assetPath);
    }
  }

  Future<void> _onSliderChanged(double value) async {
    final newPosition = Duration(seconds: value.toInt());
    await _musicService.seekToPosition(newPosition);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF181818),
      child: Column(
        children: [
          // Progress bar
          Slider(
            value: _position.inSeconds.toDouble(),
            max: _duration.inSeconds > 0 ? _duration.inSeconds.toDouble() : 1.0,
            activeColor: const Color(0xFF1DB954),
            inactiveColor: Colors.white24,
            onChanged: _onSliderChanged,
          ),
          // Now playing bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: widget.imageUrl.startsWith('assets/')
                      ? Image.asset(
                          widget.imageUrl,
                          width: 54,
                          height: 54,
                          fit: BoxFit.cover,
                        )
                      : Image.network(
                          widget.imageUrl,
                          width: 54,
                          height: 54,
                          fit: BoxFit.cover,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            _formatDuration(_position),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            '/',
                            style: TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDuration(_duration),
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              widget.artist,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _togglePlayPause,
                  icon: Icon(
                    _isPlaying ? Icons.pause : Icons.play_arrow,
                    size: 24,
                  ),
                  color: const Color(0xFF1DB954),
                  enableFeedback: false,
                ),
                IconButton(
                  onPressed: widget.onStop,
                  icon: const Icon(Icons.close, size: 24),
                  color: Colors.white,
                  enableFeedback: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
