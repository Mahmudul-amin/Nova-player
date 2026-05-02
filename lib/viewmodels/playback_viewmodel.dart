import 'package:flutter/material.dart';
import '../models/media_file.dart';
import 'audio_player_viewmodel.dart';

class PlaybackViewModel extends ChangeNotifier {
  AudioPlayerViewModel? _audioPlayer;
  
  AudioPlayerViewModel? get audioPlayer => _audioPlayer;
  bool get hasActiveAudio => _audioPlayer != null;

  void startAudio(List<MediaFile> playlist, int index) {
    _audioPlayer?.dispose();
    _audioPlayer = AudioPlayerViewModel(playlist, index);
    notifyListeners();
  }

  @override
  void dispose() {
    _audioPlayer?.dispose();
    super.dispose();
  }
}
