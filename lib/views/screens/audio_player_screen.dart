import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import 'package:on_audio_query/on_audio_query.dart';
import '../../viewmodels/audio_player_viewmodel.dart';
import 'equalizer_screen.dart';

class AudioPlayerScreen extends StatefulWidget {
  const AudioPlayerScreen({super.key});

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _visualizerController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    _visualizerController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _visualizerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioPlayerViewModel>(
      builder: (context, model, child) {
        if (model.isPlaying) {
          if (!_rotationController.isAnimating) {
            _rotationController.repeat();
          }
          if (!_visualizerController.isAnimating) {
            _visualizerController.repeat();
          }
        } else {
          _rotationController.stop();
          _visualizerController.stop();
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0B0F1A), Color(0xFF0E1330), Color(0xFF1A1040)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                ...List.generate(5, (index) => _buildBackgroundParticle(index)),
                
                // Buffering Indicator
                StreamBuilder(
                  stream: model.player.stream.buffering,
                  builder: (context, snapshot) {
                    final isBuffering = snapshot.data ?? false;
                    if (isBuffering) {
                      return const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7B61FF)),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                SafeArea(
                  child: Column(
                    children: [
                      _buildHeader(context, model),
                      const Spacer(),
                      _buildAlbumArt(model),
                      const SizedBox(height: 30),
                      _buildSongInfo(model),
                      const SizedBox(height: 20),
                      _buildMixerVisualizer(model),
                      const Spacer(),
                      _buildPlayerCard(model, context),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBackgroundParticle(int index) {
    final random = math.Random(index);
    return Positioned(
      top: random.nextDouble() * 800,
      left: random.nextDouble() * 400,
      child: Container(
        width: 100 + random.nextDouble() * 100,
        height: 100 + random.nextDouble() * 100,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              (index % 2 == 0 ? const Color(0xFF7B61FF) : const Color(0xFF00D1FF)).withValues(alpha: 0.1),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AudioPlayerViewModel model) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 32, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Column(
            children: [
              const Text(
                'NOW PLAYING',
                style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Container(width: 40, height: 2, color: const Color(0xFF7B61FF)),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildAlbumArt(AudioPlayerViewModel model) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Animated Aura Glow
          AnimatedBuilder(
            animation: _visualizerController,
            builder: (context, child) {
              return Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7B61FF).withValues(alpha: 0.2 + (model.isPlaying ? 0.1 * math.sin(_visualizerController.value * math.pi) : 0)),
                      blurRadius: 100,
                      spreadRadius: 20,
                    ),
                  ],
                ),
              );
            },
          ),
          
          // Rotating Disk
          RotationTransition(
            turns: _rotationController,
            child: Hero(
              tag: 'album_art_${model.currentFile.id}',
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 40,
                      offset: const Offset(0, 20),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: QueryArtworkWidget(
                    id: int.tryParse(model.currentFile.id) ?? 0,
                    type: ArtworkType.AUDIO,
                    artworkFit: BoxFit.cover,
                    nullArtworkWidget: Container(
                      color: const Color(0xFF161B2A),
                      child: const Icon(Icons.music_note_rounded, color: Colors.white10, size: 100),
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          // Disk Center
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF0B0F1A),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24, width: 2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSongInfo(AudioPlayerViewModel model) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: Column(
        children: [
          Text(
            model.currentFile.name,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: -0.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            model.currentFile.artist ?? 'Unknown Artist',
            style: const TextStyle(color: Color(0xFF00D1FF), fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildMixerVisualizer(AudioPlayerViewModel model) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(32, (index) {
          return AnimatedBuilder(
            animation: _visualizerController,
            builder: (context, child) {
              final random = math.Random(index);
              double baseHeight = model.isPlaying ? random.nextDouble() * 50 : 2;
              double pulse = model.isPlaying ? math.sin(_visualizerController.value * math.pi + (index * 0.2)).abs() : 1;
              double height = 4 + (baseHeight * pulse);
              
              Color color;
              if (index < 10) {
                color = const Color(0xFF00D1FF); // Bass (Cyan)
              } else if (index < 22) {
                color = const Color(0xFF7B61FF); // Mid (Purple)
              } else {
                color = const Color(0xFFFF4D9D); // High (Pink)
              }

              return Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Peak indicator
                  if (model.isPlaying && height > 40)
                    Container(
                      width: 4,
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 2),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(1)),
                    ),
                  Container(
                    width: 4,
                    height: height,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color, color.withValues(alpha: 0.3)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                      boxShadow: [
                        if (model.isPlaying && height > 30)
                          BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8, spreadRadius: 1),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        }),
      ),
    );
  }

  Widget _buildPlayerCard(AudioPlayerViewModel model, BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          _buildProgressSection(model),
          const SizedBox(height: 20),
          _buildControls(model),
          const SizedBox(height: 20),
          _buildAdvancedControls(context, model),
        ],
      ),
    );
  }

  Widget _buildProgressSection(AudioPlayerViewModel model) {
    final position = model.position;
    final duration = model.duration;
    final progress = duration.inMilliseconds > 0 ? position.inMilliseconds / duration.inMilliseconds : 0.0;

    return Column(
      children: [
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            activeTrackColor: const Color(0xFF7B61FF),
            inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
            thumbColor: Colors.white,
          ),
          child: Slider(
            value: progress.clamp(0.0, 1.0),
            onChanged: (val) => model.seek(Duration(milliseconds: (val * duration.inMilliseconds).toInt())),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_formatDuration(position), style: const TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.bold)),
              Text(_formatDuration(duration), style: const TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControls(AudioPlayerViewModel model) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(Icons.shuffle_rounded, color: model.isShuffle ? const Color(0xFF00D1FF) : Colors.white60),
          onPressed: model.toggleShuffle,
        ),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.skip_previous_rounded, color: Colors.white, size: 44),
          onPressed: model.previous,
        ),
        const SizedBox(width: 20),
        GestureDetector(
          onTap: model.playPause,
          child: Container(
            width: 70,
            height: 70,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFF7B61FF), Color(0xFFFF4D9D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(color: Color(0xFF7B61FF), blurRadius: 20, spreadRadius: 2),
              ],
            ),
            child: Icon(
              model.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
        const SizedBox(width: 20),
        IconButton(
          icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 44),
          onPressed: model.next,
        ),
        const Spacer(),
        IconButton(
          icon: Icon(Icons.repeat_rounded, color: model.isRepeat ? const Color(0xFFFF4D9D) : Colors.white60),
          onPressed: model.toggleRepeat,
        ),
      ],
    );
  }

  Widget _buildAdvancedControls(BuildContext context, AudioPlayerViewModel model) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildActionButton(
          icon: Icons.equalizer_rounded, 
          label: 'EQ',
          onTap: () => Navigator.push(
            context, 
            MaterialPageRoute(
              builder: (context) => ChangeNotifierProvider.value(value: model, child: const EqualizerScreen()),
            ),
          ),
        ),
        _buildActionButton(
          icon: Icons.lyrics_rounded, 
          label: 'Lyrics', 
          active: model.isLyricsVisible,
          onTap: model.toggleLyrics,
        ),
        _buildActionButton(
          icon: Icons.speed_rounded, 
          label: '${model.playbackSpeed}x',
          onTap: () => _showSpeedSelector(context, model),
        ),
      ],
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, bool active = false, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF7B61FF).withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: active ? const Color(0xFF7B61FF) : Colors.white60, size: 24),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: active ? Colors.white : Colors.white60, fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  void _showSpeedSelector(BuildContext context, AudioPlayerViewModel model) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161B2A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (context) {
        final speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
        return Container(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Playback Speed', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: speeds.map((s) => GestureDetector(
                  onTap: () {
                    model.setPlaybackSpeed(s);
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: 80,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: model.playbackSpeed == s ? const Color(0xFF7B61FF) : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Center(child: Text('${s}x', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                  ),
                )).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }
}
