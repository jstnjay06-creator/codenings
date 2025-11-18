import 'package:flutter/material.dart';
// Add missing import for CreateTab if needed
import '../widgets/side_nav.dart';
import '../widgets/now_playing_bar.dart';
import '../services/music_player_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // All songs available across all playlists
  final List<Map<String, String>> allSongs = [
    {
      'title': 'Aikee',
      'artist': 'Artist 1',
      'image': 'assets/images/Aikee.jpeg',
      'music': 'assets/music/Aikee.mp3',
    },
    {
      'title': 'Alaala',
      'artist': 'Artist 2',
      'image': 'assets/images/Alaala.jpeg',
      'music': 'assets/music/Alaala.mp3',
    },
    {
      'title': 'DIWATA',
      'artist': 'Artist 3',
      'image': 'assets/images/DIWATA.jpeg',
      'music': 'assets/music/DIWATA.mp3',
    },
    {
      'title': 'First',
      'artist': 'Artist 4',
      'image': 'assets/images/First.jpeg',
      'music': 'assets/music/First.mp3',
    },
    {
      'title': 'Gloc-9',
      'artist': 'Artist 5',
      'image': 'assets/images/Gloc-9.jpeg',
      'music': 'assets/music/Gloc-9.mp3',
    },
    {
      'title': 'Gwiyomi',
      'artist': 'Artist 6',
      'image': 'assets/images/Gwiyomi.jpeg',
      'music': 'assets/music/Gwiyomi.mp3',
    },
    {
      'title': 'in',
      'artist': 'Artist 7',
      'image': 'assets/images/in.png',
      'music': 'assets/music/in.mp3',
    },
    {
      'title': 'Kahit',
      'artist': 'Artist 8',
      'image': 'assets/images/Kahit.jpeg',
      'music': 'assets/music/Kahit.mp3',
    },
    {
      'title': 'Luha',
      'artist': 'Artist 9',
      'image': 'assets/images/Luha.jpg',
      'music': 'assets/music/Luha.mp3',
    },
    {
      'title': 'Repablikan',
      'artist': 'Artist 10',
      'image': 'assets/images/Repablikan.jpg',
      'music': 'assets/music/Repablikan.mp3',
    },
    {
      'title': 'Sam',
      'artist': 'Artist 11',
      'image': 'assets/images/Sam.jpeg',
      'music': 'assets/music/Sam.mp3',
    },
  ];

  // Display only 6 playlists
  late List<Map<String, String>> cards;

  @override
  void initState() {
    super.initState();
    cards = [
      {
        'title': 'Album 1',
        'subtitle': 'Marky Louise',
        'image': 'assets/images/gg1.jpg',
      },
      {
        'title': 'Album 2',
        'subtitle': 'Marky Louise',
        'image': 'assets/images/gg2.jpg',
      },
      {
        'title': 'Album 3',
        'subtitle': 'Marky Louise',
        'image': 'assets/images/gg3.jpg',
      },
      {
        'title': 'Album 4',
        'subtitle': 'Marky Louise',
        'image': 'assets/images/gg4.jpg',
      },
      {
        'title': 'Album 5',
        'subtitle': 'Marky Louise',
        'image': 'assets/images/gg5.jpg',
      },
      {
        'title': 'Album 6',
        'subtitle': 'Marky Louise',
        'image': 'assets/images/gg6.jpg',
      },
    ];
    // Remove all synced albums from the library
    _library.clear();
  }

  void saveAlbumToLibrary(Map<String, String> album) {
    setState(() {
      final title = album['title'] ?? '';
      final alreadySaved = _library.any((pl) => pl['title'] == title);
      if (alreadySaved) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Album already saved')),
        );
        return;
      }
      final newAlbum = {
        'title': album['title'],
        'subtitle': album['subtitle'],
        'image': album['image'],
        'songs': allSongs.map((song) => Map<String, String>.from(song)).toList(),
      };
      _library.insert(0, newAlbum);
      _selectedIndex = 2;
    });
  }

  // Library holds playlists; each playlist may include a 'songs' list as Map<String,String>
  final List<Map<String, dynamic>> _library = [];
  final List<Map<String, String>> _likedSongs = [];
  final List<Map<String, String>> _queue = [];

  int _selectedIndex = 0;
  bool _isPlaying = false;
  String? _currentTitle;
  String? _currentArtist;
  String? _currentImage;

  void _deletePlaylist(int index) {
    setState(() {
      if (index >= 0 && index < _library.length) _library.removeAt(index);
    });
  }

  void _addToLiked(Map<String, String> song) {
    setState(() {
      final exists = _likedSongs.any((s) => s['title'] == song['title']);
      if (exists) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Already in Liked Songs')));
        return;
      }
      _likedSongs.insert(0, song);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Added to Liked Songs')));
    });
  }

  void _addToQueue(Map<String, String> song) {
    setState(() {
      _queue.add(song);
    });
  }

  void _addSongToPlaylist(int playlistIndex, Map<String, String> song) {
    setState(() {
      if (playlistIndex >= 0 && playlistIndex < _library.length) {
        final pl = _library[playlistIndex];
        final existing = pl['songs'] as List<dynamic>?;
        final List<Map<String, String>> songs = existing != null
            ? List<Map<String, String>>.from(existing)
            : <Map<String, String>>[];
        final already = songs.any((s) => s['title'] == song['title']);
        if (already) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Song already in playlist')),
          );
          return;
        }
        songs.insert(0, song);
        pl['songs'] = songs;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added to ${pl['title'] ?? 'playlist'}')),
        );
      }
    });
  }

  void _playSong(Map<String, String> song) {
    final musicService = MusicPlayerService();
    final musicPath = song['music'] ?? 'assets/music/default.mp3';
    musicService.playAssetMusic(musicPath);

    setState(() {
      _isPlaying = true;
      _currentTitle = song['title'];
      _currentArtist = song['artist'] ?? song['subtitle'];
      _currentImage = song['image'];
    });
  }

  void _stopPlaying() {
    final musicService = MusicPlayerService();
    musicService.stopMusic();

    setState(() {
      _isPlaying = false;
      _currentTitle = null;
      _currentArtist = null;
      _currentImage = null;
    });
  }

  // Move TextEditingController instances to persist across rebuilds
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _subtitleCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subtitleCtrl.dispose();
    super.dispose();
  }

  void _showCreateModal(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.5,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFF1E1E1E),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 12,
                bottom: MediaQuery.of(context).viewInsets.bottom + 12,
              ),
              child: StatefulBuilder(
                builder: (context, setModalState) {
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const Text(
                          'Create playlist',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _titleCtrl,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Playlist title',
                            filled: true,
                            fillColor: const Color(0xFF2A2A2A),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _subtitleCtrl,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Artist or description',
                            filled: true,
                            fillColor: const Color(0xFF2A2A2A),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  final s = _subtitleCtrl.text.isEmpty
                                      ? 'Unknown'
                                      : _subtitleCtrl.text;
                                  setState(() {
                                    final playlistNumber = _library.length + 1;
                                    _library.insert(0, {
                                      'title': _titleCtrl.text.isEmpty ? 'My Playlist $playlistNumber' : _titleCtrl.text,
                                      'subtitle': s,
                                      'image':
                                          'https://picsum.photos/200?random=${DateTime.now().millisecondsSinceEpoch % 1000}',
                                      'songs': <Map<String, String>>[],
                                    });
                                    _selectedIndex = 2; // go to library
                                  });
                                  Navigator.of(context).pop();
                                },
                                child: const Text('Create'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final spotifyGreen = const Color(0xFF1DB954);
    final sw = MediaQuery.of(context).size.width;


    final pages = <Widget>[
      HomeTab(
        cards: cards,
        allSongs: allSongs,
        onPlay: _playSong,
        onSave: (item) {
          if (item is Map<String, String>) {
            saveAlbumToLibrary(item);
          }
        },
        library: _library,
        likedSongs: _likedSongs,
        onAddToLiked: _addToLiked,
        onAddToQueue: _addToQueue,
        onAddToPlaylist: _addSongToPlaylist,
      ),
      SearchTab(cards: cards, allSongs: allSongs, onPlay: _playSong),
      LibraryTab(
        cards: cards,
        library: _library, // Include all playlists, even empty ones
        likedSongs: _likedSongs,
        allSongs: allSongs,
        onPlay: _playSong,
        onSave: (item) {},
        onAddToLiked: _addToLiked,
        onAddToQueue: _addToQueue,
        onAddToPlaylist: _addSongToPlaylist,
        onDelete: _deletePlaylist,
      ),
    ];

    return Scaffold(
      drawer: const SideNav(),
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (i) {
            if (i == 3) {
              // Open create modal instead of switching to a full tab
              _showCreateModal(context);
            } else {
              setState(() => _selectedIndex = i);
            }
          },
          enableFeedback: false,
          backgroundColor: const Color(0xFF121212),
          selectedItemColor: spotifyGreen,
          unselectedItemColor: Colors.white70,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
            BottomNavigationBarItem(
              icon: Icon(Icons.library_music),
              label: 'Your Library',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.add), label: 'Create'),
          ],
        ),
      ),
      bottomSheet: _isPlaying
          ? SizedBox(
              height: sw < 360 ? 100 : 130,
              child: NowPlayingBar(
                title: _currentTitle ?? 'Unknown',
                artist: _currentArtist ?? '',
                imageUrl: _currentImage ?? 'https://picsum.photos/60',
                onStop: _stopPlaying,
              ),
            )
          : null,
    );
  }
}

// Home tab widget
class HomeTab extends StatelessWidget {
  final List<Map<String, String>> cards;
  final List<Map<String, String>> allSongs;
  final void Function(Map<String, String>) onPlay;
  final void Function(dynamic) onSave;
  final List<Map<String, dynamic>> library;
  final List<Map<String, String>> likedSongs;
  final void Function(Map<String, String>) onAddToLiked;
  final void Function(Map<String, String>) onAddToQueue;
  final void Function(int, Map<String, String>) onAddToPlaylist;
  const HomeTab({
    super.key,
    required this.cards,
    required this.allSongs,
    required this.onPlay,
    required this.onSave,
    required this.library,
    required this.likedSongs,
    required this.onAddToLiked,
    required this.onAddToQueue,
    required this.onAddToPlaylist,
  });

  @override
  Widget build(BuildContext context) {
    final spotifyGreen = const Color(0xFF1DB954);
    final screenWidth = MediaQuery.of(context).size.width;
    final avatarSize = screenWidth < 360 ? 36.0 : 42.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 200),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: avatarSize,
                  height: avatarSize,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: CircleAvatar(
                    radius: (avatarSize / 2) - 2,
                    backgroundImage: const AssetImage(
                      'assets/icons/Kyutify.png',
                    ),
                    backgroundColor: Colors.grey,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Marky Louise',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.notifications_none, size: 26),
                  onPressed: () {},
                  enableFeedback: false,
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Kyutify',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
                 Builder(builder: (ctx) {
                   final sw = MediaQuery.of(ctx).size.width;
                   final cols = sw < 420 ? 2 : (sw < 800 ? 3 : 4);
                   return GridView.builder(
                     shrinkWrap: true,
                     physics: const NeverScrollableScrollPhysics(),
                     itemCount: cards.length,
                     gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                       crossAxisCount: cols,
                       crossAxisSpacing: 12,
                       mainAxisSpacing: 14,
                       childAspectRatio: 1, // square tiles
                     ),
                     itemBuilder: (context, index) {
                       final c = cards[index];
                       return _buildCard(context, c, spotifyGreen);
                     },
                   );
                 }),
            const SizedBox(height: 24),
            const Text(
              'Recently played',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Builder(
              builder: (context) {
                final width = MediaQuery.of(context).size.width;
                // total horizontal padding in HomeTab: left 16 + right 16
                const horizontalPadding = 32.0;
                const spacing = 12.0;
                // subtract spacing for 3 gaps between 4 items
                final itemWidth =
                    (width - horizontalPadding - (spacing * 3)) / 4;
                final imageSize = itemWidth;

                // Show recently played songs (use first 4 songs from allSongs)
                final recentSongs = allSongs.take(4).toList();

                return SizedBox(
                  height: imageSize + 52, // image + title/artist (bumped to avoid 2px overflow)
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: recentSongs.length,
                    padding: const EdgeInsets.only(right: 8),
                    itemBuilder: (context, index) {
                      final s = recentSongs[index];
                      return GestureDetector(
                        onTap: () => onPlay(s),
                        child: Container(
                          width: itemWidth,
                          margin: EdgeInsets.only(
                            right: index == recentSongs.length - 1
                                ? 0
                                : spacing,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: s['image']!.startsWith('assets/')
                                        ? Image.asset(
                                            s['image']!,
                                            width: imageSize,
                                            height: imageSize,
                                            fit: BoxFit.cover,
                                          )
                                        : Image.network(
                                            s['image']!,
                                            width: imageSize,
                                            height: imageSize,
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                  Positioned(
                                    right: 6,
                                    bottom: 6,
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: Colors.black45,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Icon(
                                        Icons.play_arrow,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                s['title']!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                s['artist'] ?? '',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 11,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  );
                },
              ),
            ],
          ),
        ),
      );
  }

  Widget _buildCard(
    BuildContext context,
    Map<String, String> c,
    Color spotifyGreen,
  ) {
    // return a square tile that will be sized by its parent (Grid)
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PlaylistDetailPage(
            playlist: Map<String, dynamic>.from(c),
            songs: allSongs,
            allSongs: allSongs,
            onPlay: onPlay,
            onSave: onSave,
            library: library,
            onAddToLiked: onAddToLiked,
            onAddToQueue: onAddToQueue,
            onAddToPlaylist: onAddToPlaylist,
          ),
        ),
      ),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF212121),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: c['image']!.startsWith('assets/')
                      ? Image.asset(
                          c['image']!,
                          fit: BoxFit.cover,
                        )
                      : Image.network(
                          c['image']!,
                          fit: BoxFit.cover,
                        ),
                ),
              ),
              Positioned(
                left: 8,
                right: 8,
                bottom: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      c['title']!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      c['subtitle']!,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      )
      );
    }
}

// Playlist detail page: shows playlist cover, title and list of songs.
class PlaylistDetailPage extends StatelessWidget {
  final Map<String, dynamic> playlist;
  final List<Map<String, String>> songs;
  final List<Map<String, String>> allSongs;
  final void Function(Map<String, String>) onPlay;
  final void Function(dynamic) onSave;
  final List<Map<String, dynamic>> library;
  final void Function(Map<String, String>) onAddToLiked;
  final void Function(Map<String, String>) onAddToQueue;
  final void Function(int, Map<String, String>) onAddToPlaylist;
  final void Function(Map<String, String>)? onAddSong;
  const PlaylistDetailPage({
    super.key,
    required this.playlist,
    required this.songs,
    required this.allSongs,
    required this.onPlay,
    required this.onSave,
    required this.library,
    required this.onAddToLiked,
    required this.onAddToQueue,
    required this.onAddToPlaylist,
    this.onAddSong,
  });

  @override
  Widget build(BuildContext context) {
    final spotifyGreen = const Color(0xFF1DB954);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Builder(builder: (ctx) {
                    final sw = MediaQuery.of(ctx).size.width;
                    final coverSize = sw > 320 ? 260.0 : (sw - 40);
                    final img = playlist['image'] ?? '';
                    return img.toString().startsWith('assets/')
                        ? Image.asset(
                            img,
                            width: coverSize,
                            height: coverSize,
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            img,
                            width: coverSize,
                            height: coverSize,
                            fit: BoxFit.cover,
                          );
                  }),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                playlist['title'] ?? '',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                playlist['subtitle'] ?? '',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundImage: (playlist['image'] != null && playlist['image'].toString().startsWith('assets/'))
                        ? AssetImage(playlist['image']!)
                        : NetworkImage(playlist['image'] ?? ''),
                  ),
                  const SizedBox(width: 8),
                  const Text('You', style: TextStyle(color: Colors.white70)),
                  const SizedBox(width: 12),
                  Text(
                    '• 88 saves • 1h 12m',
                    style: const TextStyle(color: Colors.white54),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  IconButton(
                    onPressed: () async {
                      final shouldSave = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: const Color(0xFF1E1E1E),
                          title: const Text('Save to library?'),
                          content: const Text(
                            'Do you want to save this playlist to your library?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(true),
                              child: const Text('Save'),
                            ),
                          ],
                        ),
                      );
                      if (!context.mounted) return;
                      if (shouldSave == true) {
                        onSave(playlist);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Saved to library')),
                        );
                        Navigator.of(context).pop();
                      }
                    },
                    icon: const Icon(Icons.more_horiz, color: Colors.white70),
                  ),
                  const Spacer(),
                  Container(
                    width: (MediaQuery.of(context).size.width < 420 ? 48.0 : 56.0),
                    height: (MediaQuery.of(context).size.width < 420 ? 48.0 : 56.0),
                    decoration: BoxDecoration(
                      color: spotifyGreen,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.play_arrow, color: Colors.white),
                      onPressed: () {
                        if (songs.isNotEmpty) onPlay(songs.first);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: songs.length,
                separatorBuilder: (context, index) => const SizedBox.shrink(),
                itemBuilder: (context, index) {
                  final s = songs[index];
                  return ListTile(
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: (s['image'] ?? '').toString().startsWith('assets/')
                          ? Image.asset(
                              s['image']!,
                              width: (MediaQuery.of(context).size.width < 420 ? 32.0 : 36.0),
                              height: (MediaQuery.of(context).size.width < 420 ? 32.0 : 36.0),
                              fit: BoxFit.cover,
                            )
                          : Image.network(
                              s['image'] ?? '',
                              width: (MediaQuery.of(context).size.width < 420 ? 32.0 : 36.0),
                              height: (MediaQuery.of(context).size.width < 420 ? 32.0 : 36.0),
                              fit: BoxFit.cover,
                            ),
                    ),
                    title: Text(
                      s['title'] ?? '',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                    subtitle: Text(
                      s['artist'] ?? '',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.more_horiz, color: Colors.white70),
                      onPressed: () {
                        showModalBottomSheet<void>(
                          context: context,
                          backgroundColor: const Color(0xFF1E1E1E),
                          builder: (ctx) {
                            return SafeArea(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ListTile(
                                    leading: const Icon(
                                      Icons.favorite,
                                      color: Colors.white70,
                                    ),
                                    title: const Text(
                                      'Add to Liked Songs',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    onTap: () {
                                      onAddToLiked(s);
                                      Navigator.of(ctx).pop();
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Added to Liked Songs'),
                                        ),
                                      );
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.queue_music,
                                      color: Colors.white70,
                                    ),
                                    title: const Text(
                                      'Add to Queue',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    onTap: () {
                                      onAddToQueue(s);
                                      Navigator.of(ctx).pop();
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Added to Queue'),
                                        ),
                                      );
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.playlist_add,
                                      color: Colors.white70,
                                    ),
                                    title: const Text(
                                      'Add to Playlist',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    onTap: () {
                                      Navigator.of(ctx).pop();
                                      showModalBottomSheet<void>(
                                        context: context,
                                        backgroundColor: const Color(
                                          0xFF1E1E1E,
                                        ),
                                        builder: (ctx2) {
                                          if (library.isEmpty) {
                                            return SafeArea(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: const [
                                                  ListTile(
                                                    title: Text(
                                                      'No playlists',
                                                      style: TextStyle(
                                                        color: Colors.white70,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }

                                          final items = library
                                              .asMap()
                                              .entries
                                              .map((entry) {
                                                final idx = entry.key;
                                                final pl = entry.value;
                                                return ListTile(
                                                    leading: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                      child: (pl['image'] ?? '').toString().startsWith('assets/')
                                                          ? Image.asset(
                                                              pl['image'] ?? '',
                                                              width: 40,
                                                              height: 40,
                                                              fit: BoxFit.cover,
                                                            )
                                                          : Image.network(
                                                              pl['image'] ?? '',
                                                              width: 40,
                                                              height: 40,
                                                              fit: BoxFit.cover,
                                                            ),
                                                    ),
                                                  title: Text(
                                                    pl['title'] ?? '',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  onTap: () {
                                                    onAddToPlaylist(idx, s);
                                                    Navigator.of(ctx2).pop();
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          'Added to ${pl['title']}',
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                );
                                              })
                                              .toList();

                                          return SafeArea(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: items,
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.share,
                                      color: Colors.white70,
                                    ),
                                    title: const Text(
                                      'Share',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    onTap: () {
                                      Navigator.of(ctx).pop();
                                      showDialog<void>(
                                        context: context,
                                        builder: (dctx) => AlertDialog(
                                          backgroundColor: const Color(
                                            0xFF1E1E1E,
                                          ),
                                          title: const Text('Share'),
                                          content: Text(
                                            'Share "${s['title']}" by ${s['artist'] ?? ''}',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.of(dctx).pop(),
                                              child: const Text('Close'),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                    onTap: () => onPlay(s),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: onAddSong != null
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF1DB954),
              child: const Icon(Icons.add),
              onPressed: () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (ctx) {
                    return DraggableScrollableSheet(
                      expand: false,
                      initialChildSize: 0.6,
                      minChildSize: 0.3,
                      maxChildSize: 0.95,
                      builder: (context, scrollController) {
                        String query = '';
                        final results = List<Map<String, String>>.from(
                          allSongs,
                        );
                        return StatefulBuilder(
                          builder: (context, setModalState) {
                            final filtered = query.isEmpty
                                ? results
                                : results
                                      .where(
                                        (s) =>
                                            s['title']!.toLowerCase().contains(
                                              query.toLowerCase(),
                                            ) ||
                                            (s['artist'] ?? '')
                                                .toLowerCase()
                                                .contains(query.toLowerCase()),
                                      )
                                      .toList();
                            return Container(
                              decoration: const BoxDecoration(
                                color: Color(0xFF1E1E1E),
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(24),
                                ),
                              ),
                              padding: EdgeInsets.only(
                                left: 12,
                                right: 12,
                                top: 12,
                                bottom:
                                    MediaQuery.of(context).viewInsets.bottom +
                                    12,
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 4,
                                    margin: const EdgeInsets.only(bottom: 12),
                                    decoration: BoxDecoration(
                                      color: Colors.white24,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  TextField(
                                    decoration: InputDecoration(
                                      hintText: 'Search songs',
                                      filled: true,
                                      fillColor: const Color(0xFF2A2A2A),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: BorderSide.none,
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                    ),
                                    onChanged: (v) =>
                                        setModalState(() => query = v),
                                  ),
                                  const SizedBox(height: 8),
                                  Expanded(
                                    child: ListView.builder(
                                      controller: scrollController,
                                      itemCount: filtered.length,
                                      itemBuilder: (context, i) {
                                        final s = filtered[i];
                                        return ListTile(
                                          leading: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            child: (s['image'] ?? '').toString().startsWith('assets/')
                                                ? Image.asset(
                                                    s['image'] ?? '',
                                                    width: 44,
                                                    height: 44,
                                                    fit: BoxFit.cover,
                                                  )
                                                : Image.network(
                                                    s['image'] ?? '',
                                                    width: 44,
                                                    height: 44,
                                                    fit: BoxFit.cover,
                                                  ),
                                          ),
                                          title: Text(
                                            s['title'] ?? '',
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                          subtitle: Text(
                                            s['artist'] ?? '',
                                            style: const TextStyle(
                                              color: Colors.white70,
                                            ),
                                          ),
                                          onTap: () {
                                            if (onAddSong != null) {
                                              onAddSong!(s);
                                            }
                                            Navigator.of(ctx).pop();
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            )
          : null,
    );
  }
}

// Liked songs page
class LikedSongsPage extends StatelessWidget {
  final List<Map<String, String>> likedSongs;
  final void Function(Map<String, String>) onPlay;

  const LikedSongsPage({
    super.key,
    required this.likedSongs,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Liked Songs'),
      ),
      body: likedSongs.isEmpty
          ? const Center(
              child: Text(
                'No liked songs',
                style: TextStyle(color: Colors.white70),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: likedSongs.length,
              itemBuilder: (context, index) {
                final s = likedSongs[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: (s['image'] ?? '').toString().startsWith('assets/')
                        ? Image.asset(
                            s['image'] ?? '',
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            s['image'] ?? '',
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                  ),
                  title: Text(
                    s['title'] ?? '',
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    s['artist'] ?? '',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  onTap: () => onPlay(s),
                );
              },
            ),
    );
  }
}

// Search tab (stateful)
class SearchTab extends StatefulWidget {
  final List<Map<String, String>> cards;
  final List<Map<String, String>> allSongs;
  final void Function(Map<String, String>) onPlay;

  const SearchTab({super.key, required this.cards, required this.allSongs, required this.onPlay});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final List<String> _recent = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _addRecent(String value) {
    final v = value.trim();
    if (v.isEmpty) return;
    setState(() {
      _recent.removeWhere((e) => e.toLowerCase() == v.toLowerCase());
      _recent.insert(0, v);
      if (_recent.length > 10) _recent.removeLast();
    });
  }

  List<Map<String, String>> get _filteredResults {
    if (_searchQuery.isEmpty) {
      // Show playlists and songs
      return [...widget.cards, ...widget.allSongs];
    }
    final query = _searchQuery.toLowerCase();
    final playlistResults = widget.cards.where((c) {
      final title = c['title']?.toLowerCase() ?? '';
      final subtitle = c['subtitle']?.toLowerCase() ?? '';
      return title.contains(query) || subtitle.contains(query);
    });
    final songResults = widget.allSongs.where((s) {
      final title = s['title']?.toLowerCase() ?? '';
      final artist = s['artist']?.toLowerCase() ?? '';
      return title.contains(query) || artist.contains(query);
    });
    return [...playlistResults, ...songResults];
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    final avatarSize = sw < 360 ? 36.0 : 42.0;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: avatarSize,
                height: avatarSize,
                decoration: const BoxDecoration(shape: BoxShape.circle),
                child: CircleAvatar(
                  radius: (avatarSize / 2) - 2,
                  backgroundImage: const AssetImage('assets/icons/Kyutify.png'),
                  backgroundColor: Colors.grey,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Search',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () {
              _focusNode.requestFocus();
            },
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 28, color: Colors.black54),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      style: const TextStyle(color: Colors.black87),
                      decoration: const InputDecoration(
                        hintText: 'What do you want to listen to?',
                        hintStyle: TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                      textInputAction: TextInputAction.search,
                      onChanged: (v) {
                        setState(() {
                          _searchQuery = v;
                        });
                      },
                      onSubmitted: (v) {
                        if (v.trim().isEmpty) return;
                        _addRecent(v);
                        _controller.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                        _focusNode.unfocus();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _focusNode.hasFocus && _searchQuery.isEmpty
                ? (_recent.isEmpty
                      ? Center(
                          child: Text(
                            'No recent searches',
                            style: TextStyle(color: Colors.white70),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _recent.length,
                          separatorBuilder: (context, index) =>
                              const Divider(color: Colors.white12, height: 1),
                          itemBuilder: (context, index) {
                            final item = _recent[index];
                            return ListTile(
                              leading: const Icon(
                                Icons.history,
                                color: Colors.white70,
                              ),
                              title: Text(
                                item,
                                style: const TextStyle(color: Colors.white),
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white54,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _recent.removeAt(index);
                                  });
                                },
                              ),
                              onTap: () {
                                // Only play songs, not playlists
                                Map<String, String>? songMatch;
                                try {
                                  songMatch = widget.allSongs.firstWhere(
                                    (s) => s['title']!.toLowerCase().contains(item.toLowerCase()),
                                  );
                                } catch (_) {
                                  songMatch = null;
                                }
                                if (songMatch != null) {
                                  widget.onPlay(songMatch);
                                }
                                // Do nothing if not a song
                                _focusNode.unfocus();
                              },
                            );
                          },
                        ))
                : ListView.builder(
                    itemCount: _filteredResults.length,
                    itemBuilder: (context, index) {
                      final c = _filteredResults[index];
                      final isSong = c.containsKey('artist') && c.containsKey('music');
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: (c['image'] ?? '').toString().startsWith('assets/')
                              ? Image.asset(
                                  c['image']!,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                )
                              : Image.network(
                                  c['image']!,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        title: Text(c['title']!),
                        subtitle: Text(isSong ? (c['artist'] ?? '') : (c['subtitle'] ?? '')),
                        enableFeedback: false,
                        onTap: isSong ? () => widget.onPlay(c) : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// Library tab
class LibraryTab extends StatelessWidget {
  final List<Map<String, String>> cards;
  final List<Map<String, dynamic>> library;
  final List<Map<String, String>> likedSongs;
  final List<Map<String, String>> allSongs;
  final void Function(dynamic) onSave;
  final void Function(Map<String, String>) onAddToLiked;
  final void Function(Map<String, String>) onAddToQueue;
  final void Function(int, Map<String, String>) onAddToPlaylist;
  final void Function(Map<String, String>) onPlay;
  final void Function(int) onDelete;

  const LibraryTab({
    Key? key,
    required this.cards,
    required this.library,
    required this.likedSongs,
    required this.allSongs,
    required this.onSave,
    required this.onAddToLiked,
    required this.onAddToQueue,
    required this.onAddToPlaylist,
    required this.onPlay,
    required this.onDelete,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    // Only show user-saved albums in the library
    final playlistWidgets = library.asMap().entries.map<Widget>((entry) {
      final index = entry.key;
      final p = entry.value;
      List<Map<String, String>> playlistSongs = <Map<String, String>>[];
      if (p['songs'] is List) {
        playlistSongs = List<Map<String, String>>.from(p['songs']);
      }
      Widget tile = Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF232323),
          borderRadius: BorderRadius.circular(10),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: (p['image'] ?? '').toString().startsWith('assets/')
                ? Image.asset(
                    p['image'] ?? '',
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  )
                : Image.network(
                    p['image'] ?? '',
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  ),
          ),
          title: Text(
            p['title'] ?? '',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            p['subtitle'] ?? '',
            style: const TextStyle(color: Colors.white70),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          enableFeedback: false,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PlaylistDetailPage(
                  playlist: p,
                  songs: playlistSongs,
                  allSongs: allSongs,
                  onPlay: onPlay,
                  onSave: onSave,
                  library: library,
                  onAddToLiked: onAddToLiked,
                  onAddToQueue: onAddToQueue,
                  onAddToPlaylist: onAddToPlaylist,
                  onAddSong: (s) => onAddToPlaylist(index, s),
                ),
              ),
            );
          },
          trailing: IconButton(
            icon: const Icon(Icons.more_horiz),
            color: Colors.white70,
            enableFeedback: false,
            onPressed: () {},
          ),
        ),
      );
      return Dismissible(
        key: ValueKey((p['title'] ?? '') + index.toString()),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          color: Colors.red,
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        onDismissed: (_) => onDelete(index),
        child: tile,
      );
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          // Liked Songs always visible
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1DB954),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListTile(
              leading: const Icon(Icons.favorite, color: Colors.white),
              title: const Text('Liked Songs', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: Text('${likedSongs.length} songs', style: const TextStyle(color: Colors.white70)),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LikedSongsPage(likedSongs: likedSongs, onPlay: onPlay),
                ),
              ),
            ),
          ),
          // Only user-saved albums
          ...playlistWidgets,
        ],
      ),
    );
  }
}

