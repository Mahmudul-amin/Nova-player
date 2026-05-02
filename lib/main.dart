import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/playback_viewmodel.dart';
import 'views/screens/splash_screen.dart';

import 'package:audio_service/audio_service.dart';
import 'viewmodels/audio_handler.dart';

late NovaAudioHandler audioHandler;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize media_kit
  MediaKit.ensureInitialized();

  audioHandler = await AudioService.init(
    builder: () => NovaAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.nova.player.channel.audio',
      androidNotificationChannelName: 'Nova Player Audio',
      androidNotificationOngoing: true,
      androidNotificationIcon: 'mipmap/ic_launcher',
      notificationColor: const Color(0xFF6C63FF),
      androidShowNotificationBadge: true,
    ),
  );
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
        ChangeNotifierProvider(create: (_) => PlaybackViewModel()),
      ],
      child: const NovaPlayerApp(),
    ),
  );
}

class NovaPlayerApp extends StatelessWidget {
  const NovaPlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NovaPlayer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
