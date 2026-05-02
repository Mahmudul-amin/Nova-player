import 'dart:async';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

class PlayerControls extends StatefulWidget {
  final Player player;
  final String title;
  final VoidCallback onBack;

  const PlayerControls({
    super.key,
    required this.player,
    required this.title,
    required this.onBack,
  });

  @override
  State<PlayerControls> createState() => _PlayerControlsState();
}

class _PlayerControlsState extends State<PlayerControls> {
  bool _showControls = true;
  Timer? _hideTimer;
  
  double _volume = 100;
  double _brightness = 0.5;
  bool _isDragging = false;
  String _dragLabel = "";

  @override
  void initState() {
    super.initState();
    _startHideTimer();
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && !_isDragging) {
        setState(() => _showControls = false);
      }
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _startHideTimer();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleControls,
      onVerticalDragUpdate: (details) {
        setState(() {
          _isDragging = true;
          _showControls = true;
          if (details.globalPosition.dx < MediaQuery.of(context).size.width / 2) {
            // Brightness control (Left side)
            _brightness = (_brightness - details.delta.dy / 200).clamp(0.0, 1.0);
            _dragLabel = "Brightness: ${(_brightness * 100).toInt()}%";
          } else {
            // Volume control (Right side)
            _volume = (_volume - details.delta.dy / 2).clamp(0.0, 100.0);
            widget.player.setVolume(_volume);
            _dragLabel = "Volume: ${_volume.toInt()}%";
          }
        });
      },
      onVerticalDragEnd: (_) {
        setState(() {
          _isDragging = false;
          _dragLabel = "";
        });
        _startHideTimer();
      },
      onHorizontalDragUpdate: (details) {
        // Seek control
        setState(() {
          _isDragging = true;
          _showControls = true;
          final currentPos = widget.player.state.position;
          final duration = widget.player.state.duration;
          final newPos = currentPos + Duration(seconds: (details.delta.dx / 10).toInt());
          if (newPos >= Duration.zero && newPos <= duration) {
            widget.player.seek(newPos);
            _dragLabel = "Seek: ${newPos.toString().split('.').first}";
          }
        });
      },
      onHorizontalDragEnd: (_) {
        setState(() {
          _isDragging = false;
          _dragLabel = "";
        });
        _startHideTimer();
      },
      child: AnimatedOpacity(
        opacity: _showControls ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          color: Colors.black38,
          child: Stack(
            children: [
              if (_isDragging && _dragLabel.isNotEmpty)
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      _dragLabel,
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              // Top Bar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.black87, Colors.transparent],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: widget.onBack,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.title,
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.subtitles, color: Colors.white),
                        onPressed: () {},
                      ),
                      IconButton(
                        icon: const Icon(Icons.settings, color: Colors.white),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),
              // Bottom Bar
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.transparent, Colors.black87],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildProgressBar(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            iconSize: 32,
                            icon: const Icon(Icons.replay_10, color: Colors.white),
                            onPressed: () => widget.player.seek(widget.player.state.position - const Duration(seconds: 10)),
                          ),
                          const SizedBox(width: 24),
                          StreamBuilder<bool>(
                            stream: widget.player.stream.playing,
                            builder: (context, snapshot) {
                              final playing = snapshot.data ?? false;
                              return IconButton(
                                iconSize: 64,
                                icon: Icon(
                                  playing ? Icons.pause_circle_filled : Icons.play_circle_filled,
                                  color: Colors.white,
                                ),
                                onPressed: () => widget.player.playOrPause(),
                              );
                            },
                          ),
                          const SizedBox(width: 24),
                          IconButton(
                            iconSize: 32,
                            icon: const Icon(Icons.forward_10, color: Colors.white),
                            onPressed: () => widget.player.seek(widget.player.state.position + const Duration(seconds: 10)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return StreamBuilder<Duration>(
      stream: widget.player.stream.position,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final duration = widget.player.state.duration;

        return Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                activeTrackColor: Theme.of(context).colorScheme.primary,
                inactiveTrackColor: Colors.white24,
                thumbColor: Theme.of(context).colorScheme.primary,
              ),
              child: Slider(
                value: position.inMilliseconds.toDouble(),
                max: duration.inMilliseconds.toDouble().clamp(1.0, double.infinity),
                onChanged: (value) {
                  widget.player.seek(Duration(milliseconds: value.toInt()));
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_formatDuration(position), style: const TextStyle(color: Colors.white70)),
                  Text(_formatDuration(duration), style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ],
        );
      },
    );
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
