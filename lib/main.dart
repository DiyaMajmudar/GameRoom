import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/game_provider.dart';
import 'screens/splash_screen.dart';
import 'utils/room_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Online play needs Firebase. Playing against the computer still works.
    debugPrint('Firebase init failed: $e');
  }
  runApp(
    ChangeNotifierProvider(
      create: (_) => GameProvider(),
      child: const GameRoomApp(),
    ),
  );
}

class GameRoomApp extends StatelessWidget {
  const GameRoomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Game Room',
      debugShowCheckedModeBanner: false,
      theme: RoomTheme.dark,
      // - Keeps text readable when the phone's font size is very large.
      // - Keeps the app phone-width (centered) on wide screens.
      builder: (context, child) {
        final scale = MediaQuery.textScalerOf(context).clamp(
          minScaleFactor: 0.9,
          maxScaleFactor: 1.15,
        );
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: scale),
          child: ColoredBox(
            color: RoomColors.backgroundDeep,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: child,
              ),
            ),
          ),
        );
      },
      home: const SplashScreen(),
    );
  }
}