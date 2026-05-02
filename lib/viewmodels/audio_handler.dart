import 'package:audio_service/audio_service.dart';
import 'package:media_kit/media_kit.dart';
import '../models/media_file.dart';

class NovaAudioHandler extends BaseAudioHandler with SeekHandler {
  final Player player = Player();

  NovaAudioHandler() {
    _init();
  }

  void _init() {
    // Listen to player state and update audio service state
    player.stream.playing.listen((playing) {
      playbackState.add(playbackState.value.copyWith(
        playing: playing,
        controls: [
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.stop,
          MediaControl.skipToNext,
        ],
      ));
    });

    player.stream.position.listen((position) {
      playbackState.add(playbackState.value.copyWith(
        updatePosition: position,
      ));
    });

    player.stream.duration.listen((duration) {
      if (mediaItem.value != null) {
        mediaItem.add(mediaItem.value!.copyWith(duration: duration));
      }
    });

    playbackState.add(PlaybackState(
      controls: [MediaControl.skipToPrevious, MediaControl.play, MediaControl.stop, MediaControl.skipToNext],
      systemActions: {MediaAction.seek},
      androidCompactActionIndices: [0, 1, 3],
      processingState: AudioProcessingState.ready,
      playing: false,
    ));
  }

  Future<void> playMedia(MediaFile file) async {
    mediaItem.add(MediaItem(
      id: file.id,
      album: file.artist ?? 'Unknown Album',
      title: file.name,
      artist: file.artist ?? 'Unknown Artist',
      duration: file.duration,
      // For local files, we can't easily show artwork in notification without more work
      // But we set the basic info
    ));

    await player.open(Media(file.path));
    await player.play();
  }

  @override
  Future<void> play() => player.play();

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> stop() async {
    await player.stop();
    await super.stop();
  }

  @override
  Future<void> skipToNext() async {
    // This will be handled by the ViewModel but we can add hooks here
  }

  @override
  Future<void> skipToPrevious() async {
    // This will be handled by the ViewModel
  }
}
