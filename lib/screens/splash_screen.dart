import 'dart:async';
import 'package:flutter/material.dart';

import '../utils/room_theme.dart';
import 'enter_name_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const EnterNameScreen()),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _dot(Color color) => Container(
    width: 8,
    height: 8,
    margin: const EdgeInsets.symmetric(horizontal: 3),
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: ColoredBox(
          color: RoomColors.background,
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    color: RoomColors.purple,
                    borderRadius: BorderRadius.circular(32),
                    border:
                    Border.all(color: Colors.white.withValues(alpha: 0.25)),
                  ),
                  child: const Icon(Icons.sports_esports_rounded,
                      size: 56, color: Colors.white),
                ),
                const SizedBox(height: 22),
                Text('Game Room', style: RoomText.title(size: 30)),
                const SizedBox(height: 6),
                Text('Play together', style: RoomText.body()),
                const Spacer(flex: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _dot(RoomColors.teal),
                    _dot(RoomColors.pink),
                    _dot(RoomColors.blue),
                  ],
                ),
                const SizedBox(height: 10),
                Text('Loading', style: RoomText.body(size: 12)),
                const SizedBox(height: 4),
                Text('Version 1.0',
                    style: RoomText.body(size: 11)
                        .copyWith(color: Colors.white38)),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}