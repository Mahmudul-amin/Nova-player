enum MediaType { video, audio }

class MediaFile {
  final String id;
  final String name;
  final String path;
  final MediaType type;
  final Duration duration;
  final DateTime dateAdded;
  final int size;
  final String? albumArt;
  final String? artist;

  MediaFile({
    required this.id,
    required this.name,
    required this.path,
    required this.type,
    required this.duration,
    required this.dateAdded,
    required this.size,
    this.albumArt,
    this.artist,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'type': type.index,
      'duration': duration.inMilliseconds,
      'dateAdded': dateAdded.millisecondsSinceEpoch,
      'size': size,
      'albumArt': albumArt,
      'artist': artist,
    };
  }
}
