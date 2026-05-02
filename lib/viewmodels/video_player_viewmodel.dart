import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import '../../models/media_file.dart';

class VideoPlayerViewModel extends ChangeNotifier {
  late final Player player;
  late final VideoController controller;
  
  final List<MediaFile> playlist;
  int currentIndex;

  bool _showControls = true;
  bool _isDragging = false;
  Duration _dragPosition = Duration.zero;
  double _playbackSpeed = 1.0;
  double _volume = 100.0;
  double _brightness = 0.5;
  BoxFit _videoFit = BoxFit.contain;
  double _scale = 1.0;
  
  bool get showControls => _showControls;
  bool get isDragging => _isDragging;
  Duration get dragPosition => _dragPosition;
  double get playbackSpeed => _playbackSpeed;
  double get volume => _volume;
  double get brightness => _brightness;
  BoxFit get videoFit => _videoFit;
  double get scale => _scale;
  MediaFile get currentFile => playlist[currentIndex];

  VideoPlayerViewModel(this.playlist, this.currentIndex) {
    player = Player(
      configuration: const PlayerConfiguration(
        title: 'Nova Player',
      ),
    );
    controller = VideoController(player);
    _playCurrent();
  }

  void _playCurrent() {
    try {
      player.open(Media(currentFile.path));
      notifyListeners();
    } catch (e) {
      debugPrint('Error opening media: $e');
    }
  }

  void playNext() {
    if (currentIndex < playlist.length - 1) {
      currentIndex++;
      _playCurrent();
    }
  }

  void playPrevious() {
    if (currentIndex > 0) {
      currentIndex--;
      _playCurrent();
    }
  }

  void setScale(double value) {
    _scale = value.clamp(1.0, 5.0);
    notifyListeners();
  }

  void toggleFit() {
    if (_videoFit == BoxFit.contain) {
      _videoFit = BoxFit.cover;
    } else if (_videoFit == BoxFit.cover) {
      _videoFit = BoxFit.fill;
    } else {
      _videoFit = BoxFit.contain;
    }
    notifyListeners();
  }

  void startDragging() {
    _isDragging = true;
    _dragPosition = player.state.position;
    notifyListeners();
  }

  void updateDrag(double msDelta) {
    final duration = player.state.duration.inMilliseconds;
    if (duration <= 0) return;

    final newMs = _dragPosition.inMilliseconds + msDelta.toInt();
    _dragPosition = Duration(milliseconds: newMs.clamp(0, duration));
    notifyListeners();
  }

  void endDragging() {
    player.seek(_dragPosition);
    _isDragging = false;
    notifyListeners();
  }

  void toggleControls() {
    _showControls = !_showControls;
    notifyListeners();
  }

  void setPlaybackSpeed(double speed) {
    _playbackSpeed = speed;
    player.setRate(speed);
    notifyListeners();
  }

  void setVolume(double value) {
    _volume = value.clamp(0, 100);
    player.setVolume(_volume);
    notifyListeners();
  }

  void setBrightness(double value) {
    _brightness = value.clamp(0, 1);
    notifyListeners();
  }

  void seekRelative(Duration duration) {
    final newPosition = player.state.position + duration;
    player.seek(newPosition);
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }
}
