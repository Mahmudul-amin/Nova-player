import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:provider/provider.dart';
import '../../models/media_file.dart';
import '../../viewmodels/video_player_viewmodel.dart';
import '../../core/app_theme.dart';

class VideoPlayerScreen extends StatefulWidget {
  final List<MediaFile> playlist;
  final int initialIndex;

  const VideoPlayerScreen({
    super.key,
    required this.playlist,
    required this.initialIndex,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerViewModel _viewModel;
  double _baseScale = 1.0;

  @override
  void initState() {
    super.initState();
    _viewModel = VideoPlayerViewModel(widget.playlist, widget.initialIndex);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Consumer<VideoPlayerViewModel>(
          builder: (context, model, child) {
            final screenWidth = MediaQuery.of(context).size.width;
            
            return Stack(
              children: [
                // 1. Video Player
                Center(
                  child: ClipRect(
                    child: Transform.scale(
                      scale: model.scale,
                      child: Video(
                        controller: model.controller,
                        controls: NoVideoControls,
                        fit: model.videoFit,
                      ),
                    ),
                  ),
                ),

                // 2. Buffering Indicator
                StreamBuilder(
                  stream: model.player.stream.buffering,
                  builder: (context, snapshot) {
                    final isBuffering = snapshot.data ?? false;
                    if (isBuffering) {
                      return const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                // 3. Gesture Layer
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: model.toggleControls,
                  onDoubleTap: () => model.setScale(1.0),
                  onScaleStart: (details) {
                    _baseScale = model.scale;
                    if (details.pointerCount == 1) {
                      model.startDragging();
                    }
                  },
                  onScaleUpdate: (details) {
                    if (details.pointerCount == 2) {
                      model.setScale(_baseScale * details.scale);
                    } else if (details.pointerCount == 1) {
                      if (details.focalPointDelta.dx.abs() > details.focalPointDelta.dy.abs()) {
                        const sensitivity = 200.0;
                        model.updateDrag(details.focalPointDelta.dx * sensitivity);
                      } else {
                        if (details.localFocalPoint.dx < screenWidth / 2) {
                          model.setBrightness(model.brightness - (details.focalPointDelta.dy / 200));
                        } else {
                          model.setVolume(model.volume - (details.focalPointDelta.dy / 2));
                        }
                      }
                    }
                  },
                  onScaleEnd: (details) {
                    if (model.isDragging) {
                      model.endDragging();
                    }
                  },
                ),

                // 3. Fast Seek Overlay
                if (model.isDragging)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(color: AppTheme.primaryColor, width: 2),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            model.dragPosition > model.player.state.position ? Icons.fast_forward_rounded : Icons.fast_rewind_rounded,
                            color: AppTheme.primaryColor,
                            size: 48,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _formatDuration(model.dragPosition),
                            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${(model.dragPosition.inSeconds - model.player.state.position.inSeconds).isNegative ? "" : "+"}${model.dragPosition.inSeconds - model.player.state.position.inSeconds}s',
                            style: TextStyle(color: AppTheme.primaryColor.withValues(alpha: 0.8), fontSize: 18),
                          ),
                        ],
                      ),
                    ),
                  ),

                // 4. UI Controls Layer
                if (model.showControls && !model.isDragging)
                  _buildControls(context, model),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildControls(BuildContext context, VideoPlayerViewModel model) {
    return Stack(
      children: [
        // Top Bar
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black87, Colors.transparent],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        model.currentFile.name,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        model.videoFit == BoxFit.contain ? Icons.fullscreen_rounded :
                        model.videoFit == BoxFit.cover ? Icons.fullscreen_exit_rounded :
                        Icons.aspect_ratio_rounded,
                        color: Colors.white,
                      ),
                      onPressed: model.toggleFit,
                      tooltip: 'Video Fit',
                    ),
                    IconButton(
                      icon: const Icon(Icons.subtitles_rounded, color: Colors.white),
                      onPressed: () => _showSubtitleMenu(context, model),
                    ),
                    IconButton(
                      icon: const Icon(Icons.speed_rounded, color: Colors.white),
                      onPressed: () => _showSpeedMenu(context, model),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Bottom Bar
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.transparent, Colors.black87],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildSeekBar(model),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.skip_previous_rounded, color: Colors.white, size: 48),
                          onPressed: model.currentIndex > 0 ? model.playPrevious : null,
                        ),
                        const SizedBox(width: 48),
                        StreamBuilder(
                          stream: model.player.stream.playing,
                          builder: (context, snapshot) {
                            final playing = snapshot.data ?? false;
                            return IconButton(
                              icon: Icon(
                                playing ? Icons.pause_circle_filled_rounded : Icons.play_circle_filled_rounded,
                                color: AppTheme.primaryColor,
                                size: 80,
                              ),
                              onPressed: () => model.player.playOrPause(),
                            );
                          },
                        ),
                        const SizedBox(width: 48),
                        IconButton(
                          icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 48),
                          onPressed: model.currentIndex < model.playlist.length - 1 ? model.playNext : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSeekBar(VideoPlayerViewModel model) {
    return StreamBuilder(
      stream: model.player.stream.position,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final duration = model.player.state.duration;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              Text(
                _formatDuration(position),
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                    activeTrackColor: AppTheme.primaryColor,
                    inactiveTrackColor: Colors.white24,
                    thumbColor: Colors.white,
                    overlayColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                    trackShape: const RectangularSliderTrackShape(),
                  ),
                  child: Slider(
                    value: position.inMilliseconds.toDouble(),
                    max: duration.inMilliseconds.toDouble().clamp(1.0, double.infinity),
                    onChanged: (value) {
                      model.player.seek(Duration(milliseconds: value.toInt()));
                    },
                  ),
                ),
              ),
              Text(
                _formatDuration(duration),
                style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSpeedMenu(BuildContext context, VideoPlayerViewModel model) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161B2A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        final speeds = [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Playback Speed', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 16),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: speeds.map((speed) => ListTile(
                    title: Text('${speed}x', textAlign: TextAlign.center, style: TextStyle(
                      color: model.playbackSpeed == speed ? AppTheme.primaryColor : Colors.white,
                      fontWeight: model.playbackSpeed == speed ? FontWeight.bold : FontWeight.normal,
                    )),
                    onTap: () {
                      model.setPlaybackSpeed(speed);
                      Navigator.pop(context);
                    },
                  )).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSubtitleMenu(BuildContext context, VideoPlayerViewModel model) {
    // Subtitle logic
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    if (duration.inHours > 0) {
      return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
    }
    return "$twoDigitMinutes:$twoDigitSeconds";
  }
}
