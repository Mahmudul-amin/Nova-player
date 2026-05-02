import 'package:flutter/material.dart';

class MoreTab extends StatelessWidget {
  const MoreTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Settings & More', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildMoreItem(Icons.folder, 'Folders', 'Manage your media folders'),
          _buildMoreItem(Icons.playlist_play, 'Playlists', 'Your custom collections'),
          _buildMoreItem(Icons.cloud_download, 'Downloads', 'Offline videos and music'),
          const Divider(height: 32),
          _buildMoreItem(Icons.settings, 'Preferences', 'Theme, player controls, etc.'),
          _buildMoreItem(Icons.info_outline, 'About', 'NovaPlayer v1.0.0'),
          _buildMoreItem(Icons.help_outline, 'Help & Feedback', 'Need assistance?'),
        ],
      ),
    );
  }

  Widget _buildMoreItem(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: Colors.blueAccent),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: () {},
    );
  }
}
