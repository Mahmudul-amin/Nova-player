import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart' as p;
import '../models/media_file.dart';

class ScannerService {
  static const List<String> videoExtensions = [
    '.mp4', '.mkv', '.avi', '.mov', '.flv', '.wmv', '.webm', '.3gp', '.mpg', '.mpeg', '.vob'
  ];
  static const List<String> audioExtensions = ['.mp3', '.flac', '.wav', '.m4a', '.ogg'];

  Future<bool> requestPermissions() async {
    if (Platform.isAndroid) {
      final Map<Permission, PermissionStatus> statuses = await [
        Permission.storage,
        Permission.manageExternalStorage,
        Permission.videos,
        Permission.audio,
      ].request();

      return statuses[Permission.storage]!.isGranted ||
             statuses[Permission.manageExternalStorage]!.isGranted ||
             (statuses[Permission.videos]!.isGranted && statuses[Permission.audio]!.isGranted);
    }
    return true;
  }

  Future<List<MediaFile>> scanMedia() async {
    List<MediaFile> mediaFiles = [];
    
    try {
      if (Platform.isAndroid) {
        final root = Directory('/storage/emulated/0');
        if (await root.exists()) {
          // List top-level entities and scan them individually to avoid massive recursive blocks
          final List<FileSystemEntity> topLevel = await root.list().toList();
          
          for (var entity in topLevel) {
            if (entity is Directory) {
              // Skip Android system folder and hidden/trash folders
              final folderName = p.basename(entity.path);
              if (entity.path.endsWith('/Android') || 
                  folderName.startsWith('.') || 
                  folderName.toLowerCase().contains('trash')) {
                continue;
              }
              
              await _scanDirectory(entity, mediaFiles);
            } else if (entity is File) {
              _processFile(entity, mediaFiles);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('General scanning error: $e');
    }

    // Fallback Mock Data for UI demonstration only if absolutely nothing is found
    if (mediaFiles.isEmpty && kDebugMode) {
      mediaFiles.addAll(_getMockData());
    }
    
    return mediaFiles;
  }

  Future<void> _scanDirectory(Directory dir, List<MediaFile> mediaFiles) async {
    try {
      final entities = await dir.list().toList();
      for (var entity in entities) {
        if (entity is File) {
          _processFile(entity, mediaFiles);
        } else if (entity is Directory) {
          final folderName = p.basename(entity.path);
          // Skip hidden folders and trash
          if (!folderName.startsWith('.') && !folderName.toLowerCase().contains('trash')) {
            await _scanDirectory(entity, mediaFiles);
          }
        }
      }
    } catch (e) {
      debugPrint('Error scanning ${dir.path}: $e');
    }
  }

  void _processFile(File file, List<MediaFile> mediaFiles) {
    try {
      final ext = p.extension(file.path).toLowerCase();
      if (videoExtensions.contains(ext)) {
        mediaFiles.add(_createMediaFile(file, MediaType.video));
      } else if (audioExtensions.contains(ext)) {
        mediaFiles.add(_createMediaFile(file, MediaType.audio));
      }
    } catch (_) {}
  }

  List<MediaFile> _getMockData() {
    return [
      MediaFile(
        id: 'mock1',
        name: 'Introduction to NovaPlayer.mp4',
        path: '/storage/emulated/0/Download/Introduction to NovaPlayer.mp4',
        type: MediaType.video,
        duration: const Duration(minutes: 5),
        dateAdded: DateTime.now(),
        size: 1024 * 1024 * 15,
      ),
      MediaFile(
        id: 'mock2',
        name: 'Nature Cinematic 4K.mkv',
        path: '/storage/emulated/0/Movies/Nature Cinematic 4K.mkv',
        type: MediaType.video,
        duration: const Duration(minutes: 12),
        dateAdded: DateTime.now(),
        size: 1024 * 1024 * 250,
      ),
    ];
  }

  MediaFile _createMediaFile(File file, MediaType type) {
    final name = p.basename(file.path);
    return MediaFile(
      id: file.path,
      name: name,
      path: file.path,
      type: type,
      duration: Duration.zero,
      dateAdded: DateTime.now(),
      size: file.lengthSync(),
    );
  }
}
