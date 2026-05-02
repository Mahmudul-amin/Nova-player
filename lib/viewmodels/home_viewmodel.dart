import 'package:flutter/material.dart';
import '../models/media_file.dart';
import '../services/scanner_service.dart';
import 'package:path/path.dart' as p;

class HomeViewModel extends ChangeNotifier {
  final ScannerService _scannerService = ScannerService();
  
  int _currentIndex = 0;
  List<MediaFile> _videos = [];
  List<MediaFile> _audioFiles = [];
  List<MediaFile> _recentlyPlayed = [];
  bool _isScanning = false;

  int get currentIndex => _currentIndex;
  List<MediaFile> get videos => _videos;
  List<MediaFile> get audioFiles => _audioFiles;
  List<MediaFile> get recentlyPlayed => _recentlyPlayed;
  bool get isScanning => _isScanning;

  Map<String, List<MediaFile>> get videoFolders => _groupIntoFolders(_videos);
  Map<String, List<MediaFile>> get audioFolders => _groupIntoFolders(_audioFiles);

  Map<String, List<MediaFile>> _groupIntoFolders(List<MediaFile> files) {
    final Map<String, List<MediaFile>> folders = {};
    for (var file in files) {
      final folderPath = p.dirname(file.path);
      if (!folders.containsKey(folderPath)) {
        folders[folderPath] = [];
      }
      folders[folderPath]!.add(file);
    }
    return folders;
  }

  void setTabIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  Future<void> refreshMedia() async {
    if (_isScanning) return;
    
    _isScanning = true;
    notifyListeners();

    final hasPermission = await _scannerService.requestPermissions();
    if (hasPermission) {
      final allMedia = await _scannerService.scanMedia();
      _videos = allMedia.where((m) => m.type == MediaType.video).toList();
      _audioFiles = allMedia.where((m) => m.type == MediaType.audio).toList();
      
      // Mock recently played for UI demonstration
      if (_videos.isNotEmpty) {
        _recentlyPlayed = _videos.take(3).toList();
      }
    }

    _isScanning = false;
    notifyListeners();
  }
}
