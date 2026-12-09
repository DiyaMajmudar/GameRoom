import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import '../utils/room_theme.dart';
import '../widgets/room_kit.dart';
import 'game_room_screen.dart';

class EnterNameScreen extends StatefulWidget {
  const EnterNameScreen({super.key});

  @override
  State<EnterNameScreen> createState() => _EnterNameScreenState();
}

class _EnterNameScreenState extends State<EnterNameScreen> {
  static const int minLength = 2;
  static const int maxLength = 15;

  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller.text = context.read<GameProvider>().playerName;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.length < minLength) {
      setState(() => _error = 'Enter at least $minLength characters');
      return;
    }
    context.read<GameProvider>().setPlayerName(name);
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(); // opened from the hub to change the name
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const GameRoomScreen()),
      );
    }
  }

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final canGoBack = Navigator.of(context).canPop();

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: RoomBackground(
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: canGoBack
                  ? RoomHeader(
                title: 'Your name',
                onBack: () => Navigator.of(context).pop(),
              )
                  : const SizedBox(height: 16),
            ),
            Expanded(
              child: CenteredScroll(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RoomAvatar(
                      name: _controller.text,
                      color: RoomColors.forName(_controller.text),
                      size: 88,
                    ),
                    const SizedBox(height: 18),
                    Text('Welcome', style: RoomText.body(size: 13)),
                    const SizedBox(height: 4),
                    Text("Let's set you up", style: RoomText.heading(size: 24)),
                    const SizedBox(height: 22),
                    TextField(
                      controller: _controller,
                      maxLength: maxLength,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      onChanged: (_) => setState(() => _error = null),
                      style: RoomText.heading(size: 17),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: 'Your name',
                        hintStyle: RoomText.body(size: 15),
                        errorText: _error,
                        filled: true,
                        fillColor: RoomColors.surface,
                        prefixIcon: const Icon(Icons.person_rounded,
                            color: RoomColors.gold),
                        enabledBorder: _border(RoomColors.border),
                        focusedBorder: _border(RoomColors.gold, 1.6),
                        errorBorder: _border(RoomColors.pink),
                        focusedErrorBorder: _border(RoomColors.pink, 1.6),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Your friend sees this name in the room.',
                      textAlign: TextAlign.center,
                      style: RoomText.body(size: 12),
                    ),
                  ],
                ),
              ),
            ),
            RoomFooter(
              children: [
                RoomButton(
                  text: 'Continue',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: _submit,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}