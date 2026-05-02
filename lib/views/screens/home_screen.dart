import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../viewmodels/home_viewmodel.dart';
import 'tabs/url_stream_tab.dart';
import 'tabs/audio_tab.dart';
import 'tabs/more_tab.dart';
import 'tabs/folders_tab.dart';
import '../../viewmodels/playback_viewmodel.dart';
import '../widgets/mini_player.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Widget> _tabs = [
    const FoldersTab(),
    const URLStreamTab(),
    const AudioTab(),
    const MoreTab(),
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<HomeViewModel>().refreshMedia();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<HomeViewModel, PlaybackViewModel>(
      builder: (context, homeModel, playbackModel, child) {
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(gradient: AppTheme.mainGradient),
            child: Stack(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _tabs[homeModel.currentIndex],
                ),
                
                // Global Mini Player
                if (playbackModel.hasActiveAudio)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: ChangeNotifierProvider.value(
                      value: playbackModel.audioPlayer!,
                      child: const MiniPlayer(),
                    ),
                  ),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: homeModel.currentIndex,
              onTap: (index) => homeModel.setTabIndex(index),
              type: BottomNavigationBarType.fixed,
              backgroundColor: Theme.of(context).colorScheme.surface,
              selectedItemColor: Theme.of(context).colorScheme.primary,
              unselectedItemColor: Colors.grey,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 12),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.folder_outlined),
                  activeIcon: Icon(Icons.folder_rounded),
                  label: 'Folders',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.cloud_download_outlined),
                  activeIcon: Icon(Icons.cloud_download_rounded),
                  label: 'Stream',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.audiotrack_outlined),
                  activeIcon: Icon(Icons.audiotrack),
                  label: 'Audio',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.more_horiz),
                  activeIcon: Icon(Icons.more_horiz),
                  label: 'More',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
