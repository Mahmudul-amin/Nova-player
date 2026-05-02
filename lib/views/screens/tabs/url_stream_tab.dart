import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import '../../../core/app_theme.dart';
import '../../../models/media_file.dart';
import '../video_player_screen.dart';
import '../../screens/audio_player_screen.dart';
import '../../../viewmodels/playback_viewmodel.dart';

class URLStreamTab extends StatefulWidget {
  const URLStreamTab({super.key});

  @override
  State<URLStreamTab> createState() => _URLStreamTabState();
}

class _URLStreamTabState extends State<URLStreamTab> {
  final TextEditingController _urlController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  List<String> _recentUrls = [];
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadRecentUrls();
  }

  Future<void> _loadRecentUrls() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _recentUrls = prefs.getStringList('recent_streams') ?? [];
    });
  }

  Future<void> _saveUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    if (!_recentUrls.contains(url)) {
      _recentUrls.insert(0, url);
      if (_recentUrls.length > 5) _recentUrls.removeLast();
      await prefs.setStringList('recent_streams', _recentUrls);
      setState(() {});
    }
  }

  Future<void> _handleStream(bool isVideo) async {
    if (!_formKey.currentState!.validate()) return;

    final inputUrl = _urlController.text.trim();
    setState(() => _isProcessing = true);

    try {
      String streamUrl = inputUrl;
      String title = 'Network Stream';

      // YouTube Logic
      if (inputUrl.contains('youtube.com') || inputUrl.contains('youtu.be')) {
        final yt = YoutubeExplode();
        final video = await yt.videos.get(inputUrl);
        title = video.title;
        
        final manifest = await yt.videos.streamsClient.getManifest(video.id);
        if (isVideo) {
          // Get best muxed stream for video
          streamUrl = manifest.muxed.withHighestBitrate().url.toString();
        } else {
          // Get best audio-only stream
          streamUrl = manifest.audioOnly.withHighestBitrate().url.toString();
        }
        yt.close();
      } else {
        title = inputUrl.split('/').last.split('?').first;
        if (title.isEmpty) title = 'Stream';
      }

      await _saveUrl(inputUrl);

      if (!mounted) return;

      final mediaFile = MediaFile(
        id: 'stream_${DateTime.now().millisecondsSinceEpoch}',
        name: title,
        path: streamUrl,
        type: isVideo ? MediaType.video : MediaType.audio,
        duration: Duration.zero,
        dateAdded: DateTime.now(),
        size: 0,
      );

      if (isVideo) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VideoPlayerScreen(
              playlist: [mediaFile],
              initialIndex: 0,
            ),
          ),
        );
      } else {
        final playbackModel = context.read<PlaybackViewModel>();
        playbackModel.startAudio([mediaFile], 0);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChangeNotifierProvider.value(
              value: playbackModel.audioPlayer!,
              child: const AudioPlayerScreen(),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: Could not fetch stream. Check URL or connection.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              const SliverAppBar(
                title: Text('URL Stream', style: TextStyle(fontWeight: FontWeight.bold)),
                backgroundColor: Colors.transparent,
                floating: true,
                elevation: 0,
              ),
              SliverPadding(
                padding: const EdgeInsets.all(24.0),
                sliver: SliverToBoxAdapter(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Direct & YouTube',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Enter a direct media URL or a YouTube link to stream.',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 14),
                        ),
                        const SizedBox(height: 32),
                        
                        // URL Input
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                          ),
                          child: TextFormField(
                            controller: _urlController,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'https://...',
                              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                              prefixIcon: const Icon(Icons.link_rounded, color: AppTheme.primaryColor),
                              suffixIcon: _urlController.text.isNotEmpty 
                                ? IconButton(icon: const Icon(Icons.clear, size: 20), onPressed: () => _urlController.clear())
                                : null,
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                            ),
                            onChanged: (v) => setState(() {}),
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Please enter a URL';
                              if (!value.startsWith('http')) return 'URL must start with http/https';
                              return null;
                            },
                          ),
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: _StreamButton(
                                label: 'VIDEO',
                                icon: Icons.movie_filter_rounded,
                                color: AppTheme.primaryColor,
                                onPressed: () => _handleStream(true),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _StreamButton(
                                label: 'AUDIO',
                                icon: Icons.audiotrack_rounded,
                                color: const Color(0xFF00D1FF),
                                onPressed: () => _handleStream(false),
                              ),
                            ),
                          ],
                        ),

                        if (_recentUrls.isNotEmpty) ...[
                          const SizedBox(height: 48),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Recent Streams',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white70),
                              ),
                              TextButton(
                                onPressed: () async {
                                  final prefs = await SharedPreferences.getInstance();
                                  await prefs.remove('recent_streams');
                                  setState(() => _recentUrls = []);
                                },
                                child: const Text('Clear', style: TextStyle(color: Colors.white30)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ..._recentUrls.map((url) => _RecentItem(
                            url: url,
                            onVideo: () {
                              _urlController.text = url;
                              _handleStream(true);
                            },
                            onAudio: () {
                              _urlController.text = url;
                              _handleStream(false);
                            },
                          )),
                        ],
                        
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          if (_isProcessing)
            Container(
              color: Colors.black.withValues(alpha: 0.7),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: AppTheme.primaryColor),
                    const SizedBox(height: 20),
                    const Text('Extracting Stream...', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Fetching direct links from the URL', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RecentItem extends StatelessWidget {
  final String url;
  final VoidCallback onVideo;
  final VoidCallback onAudio;

  const _RecentItem({required this.url, required this.onVideo, required this.onAudio});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Colors.white10,
            radius: 20,
            child: Icon(Icons.history_rounded, color: Colors.white54, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              url,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.movie_creation_outlined, color: AppTheme.primaryColor, size: 20),
            onPressed: onVideo,
          ),
          IconButton(
            icon: const Icon(Icons.audiotrack_outlined, color: Color(0xFF00D1FF), size: 20),
            onPressed: onAudio,
          ),
        ],
      ),
    );
  }
}

class _StreamButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _StreamButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1),
            ),
          ],
        ),
      ),
    );
  }
}
