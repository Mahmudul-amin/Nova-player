import 'package:flutter/material.dart';
import '../../models/media_file.dart';
import '../widgets/media_card.dart';

class FolderDetailScreen extends StatelessWidget {
  final String folderName;
  final List<MediaFile> files;

  const FolderDetailScreen({
    super.key,
    required this.folderName,
    required this.files,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0B0F1A), Color(0xFF1A1040)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(folderName, style: const TextStyle(fontWeight: FontWeight.bold)),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: files.length,
          itemBuilder: (context, index) {
            return MediaCard(
              file: files[index],
              playlist: files,
              index: index,
            );
          },
        ),
      ),
    );
  }
}
