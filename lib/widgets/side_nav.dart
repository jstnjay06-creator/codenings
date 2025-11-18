import 'package:flutter/material.dart';

class SideNav extends StatelessWidget {
  const SideNav({super.key});
  @override
  Widget build(BuildContext context) {
    final spotifyGreen = const Color(0xFF1DB954);
    return Drawer(
      child: Container(
        color: const Color(0xFF121212),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF121212)),
              child: Text(
                'Spotiffy',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            _buildItem(Icons.home, 'Home'),
            _buildItem(Icons.search, 'Search'),
            _buildItem(Icons.library_music, 'Your Library'),
            const Divider(color: Colors.white24),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text('Playlists', style: TextStyle(color: Colors.white70)),
            ),
            ListTile(
              leading: Icon(Icons.favorite, color: spotifyGreen),
              title: const Text(
                'Liked Songs',
                style: TextStyle(color: Colors.white),
              ),
              enableFeedback: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(IconData icon, String title) => ListTile(
    leading: Icon(icon, color: Colors.white),
    title: Text(title, style: const TextStyle(color: Colors.white)),
    enableFeedback: false,
  );
}
