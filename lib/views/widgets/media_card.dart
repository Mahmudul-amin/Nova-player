import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/media_file.dart';
import '../../viewmodels/playback_viewmodel.dart';
import '../screens/video_player_screen.dart';
import '../screens/audio_player_screen.dart';

class MediaCard extends StatelessWidget {
  final MediaFile file;
  final List<MediaFile> playlist;
  final int index;

  const MediaCard({
    super.key,
    required this.file,
    this.playlist = const [],
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(12),
          ),
          child: file.type == MediaType.video
              ? const Icon(Icons.play_circle_outline, color: Colors.white70)
              : const Icon(Icons.music_note, color: Colors.white70),
        ),
        title: Text(
          file.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${(file.size / (1024 * 1024)).toStringAsFixed(1)} MB',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () {},
        ),
        onTap: () {
          if (file.type == MediaType.video) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => VideoPlayerScreen(
                  playlist: playlist.isNotEmpty ? playlist : [file],
                  initialIndex: index,
                ),
              ),
            );
          } else {
            final playback = context.read<PlaybackViewModel>();
            playback.startAudio(playlist.isNotEmpty ? playlist : [file], index);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ChangeNotifierProvider.value(
                  value: playback.audioPlayer!,
                  child: const AudioPlayerScreen(),
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
