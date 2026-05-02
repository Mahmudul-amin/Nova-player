import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:audio_service/audio_service.dart';
import '../../models/media_file.dart';
import '../main.dart';
import 'dart:math';

class AudioPlayerViewModel extends ChangeNotifier {
  Player get player => audioHandler.player;
  
  final List<MediaFile> playlist;
  int currentIndex;

  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  
  bool _isShuffle = false;
  bool _isRepeat = false;
  double _bassBoost = 0.0;
  bool _isLyricsVisible = false;
  double _playbackSpeed = 1.0;

  final List<double> _equalizerGains = List.generate(10, (index) => 0.0);
  final List<int> _frequencies = [60, 150, 400, 1000, 2400, 4000, 6000, 8000, 12000, 16000];
  String _selectedPreset = 'Custom';
  
  final Map<String, List<double>> _presets = {
    'Custom': List.generate(10, (index) => 0.0),
    'Rock': [4.0, 3.0, 2.0, -1.0, -2.0, -1.0, 1.0, 2.0, 3.0, 4.0],
    'Pop': [-1.0, 1.0, 2.0, 3.0, 4.0, 3.0, 1.0, -1.0, -2.0, -2.0],
    'Jazz': [3.0, 2.0, 1.0, 2.0, -1.0, -1.0, 0.0, 1.0, 2.0, 3.0],
    'Classical': [4.0, 3.0, 2.0, 1.0, -1.0, -1.0, 0.0, 2.0, 3.0, 4.0],
    'Dance': [5.0, 4.0, 1.0, 0.0, 0.0, -2.0, -3.0, -4.0, 0.0, 0.0],
  };

  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;
  bool get isShuffle => _isShuffle;
  bool get isRepeat => _isRepeat;
  double get bassBoost => _bassBoost;
  bool get isLyricsVisible => _isLyricsVisible;
  double get playbackSpeed => _playbackSpeed;
  MediaFile get currentFile => playlist[currentIndex];
  List<double> get equalizerGains => _equalizerGains;
  String get selectedPreset => _selectedPreset;
  List<String> get presetNames => _presets.keys.toList();

  AudioPlayerViewModel(this.playlist, this.currentIndex) {
    _init();
  }

  void _init() {
    player.stream.playing.listen((playing) {
      _isPlaying = playing;
      notifyListeners();
    });
    player.stream.position.listen((pos) {
      _position = pos;
      notifyListeners();
    });
    player.stream.duration.listen((dur) {
      _duration = dur;
      notifyListeners();
    });
    
    player.stream.completed.listen((completed) {
      if (completed) {
        if (_isRepeat) {
          _playCurrent();
        } else {
          next();
        }
      }
    });
    
    _playCurrent();
  }

  Future<void> _playCurrent() async {
    try {
      final file = currentFile;
      // Update Audio Service notification
      audioHandler.mediaItem.add(MediaItem(
        id: file.id,
        album: file.artist ?? 'Unknown Album',
        title: file.name,
        artist: file.artist ?? 'Unknown Artist',
        duration: file.duration,
      ));

      await player.open(Media(file.path));
      Future.delayed(const Duration(milliseconds: 300), () {
        _applyAudioFilters();
      });
    } catch (e) {
      debugPrint('Playback Error: $e');
    }
  }

  void playPause() => player.playOrPause();
  
  void next() {
    if (_isShuffle && playlist.length > 1) {
      int nextIndex;
      do {
        nextIndex = Random().nextInt(playlist.length);
      } while (nextIndex == currentIndex);
      currentIndex = nextIndex;
    } else if (currentIndex < playlist.length - 1) {
      currentIndex++;
    } else if (_isRepeat) {
      currentIndex = 0; 
    } else {
      return;
    }
    _playCurrent();
  }

  void previous() {
    if (currentIndex > 0) {
      currentIndex--;
    } else if (_isRepeat) {
      currentIndex = playlist.length - 1; 
    } else {
      return;
    }
    _playCurrent();
  }

  void seek(Duration pos) => player.seek(pos);

  void toggleShuffle() {
    _isShuffle = !_isShuffle;
    notifyListeners();
  }

  void toggleRepeat() {
    _isRepeat = !_isRepeat;
    notifyListeners();
  }

  void setBassBoost(double value) {
    _bassBoost = value;
    _applyAudioFilters();
    notifyListeners();
  }

  void setEqualizerGain(int bandIndex, double gain) {
    _equalizerGains[bandIndex] = gain;
    _selectedPreset = 'Custom';
    _applyAudioFilters();
    notifyListeners();
  }

  void setPreset(String presetName) {
    if (_presets.containsKey(presetName)) {
      _selectedPreset = presetName;
      final gains = _presets[presetName]!;
      for (int i = 0; i < _equalizerGains.length; i++) {
        _equalizerGains[i] = gains[i];
      }
      _applyAudioFilters();
      notifyListeners();
    }
  }

  void resetEqualizer() {
    _selectedPreset = 'Custom';
    for (int i = 0; i < _equalizerGains.length; i++) {
      _equalizerGains[i] = 0.0;
    }
    _applyAudioFilters();
    notifyListeners();
  }

  void _applyAudioFilters() {
    List<String> filters = [];
    if (_bassBoost > 0) {
      double gain = _bassBoost * 12;
      filters.add('equalizer=f=60:width_type=h:width=100:g=$gain');
    }
    for (int i = 0; i < _frequencies.length; i++) {
      if (_equalizerGains[i] != 0.0) {
        filters.add('equalizer=f=${_frequencies[i]}:width_type=o:width=1.0:g=${_equalizerGains[i]}');
      }
    }

    try {
      final filterString = filters.join(',');
      (player.platform as dynamic).setProperty('af', filterString);
    } catch (e) {
      debugPrint('Native Filter Error: $e');
    }
  }

  void toggleLyrics() {
    _isLyricsVisible = !_isLyricsVisible;
    notifyListeners();
  }

  void setPlaybackSpeed(double speed) {
    _playbackSpeed = speed;
    player.setRate(speed);
    notifyListeners();
  }

  @override
  void dispose() {
    // Note: We don't dispose the player here because it belongs to the global audioHandler
    super.dispose();
  }
}
