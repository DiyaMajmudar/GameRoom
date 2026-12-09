import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import '../utils/room_theme.dart';
import '../widgets/room_kit.dart';
import 'online_game_screen.dart';

class JoinGameScreen extends StatefulWidget {
  const JoinGameScreen({super.key});

  @override
  State<JoinGameScreen> createState() => _JoinGameScreenState();
}

class _JoinGameScreenState extends State<JoinGameScreen> {
  /// Number of characters in a room code (matches RoomCodeGenerator).
  static const int codeLength = 6;

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = (data?.text ?? '')
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (text.isEmpty) return;
    final code = text.length > codeLength ? text.substring(0, codeLength) : text;
    _controller.text = code;
    _controller.selection = TextSelection.collapsed(offset: code.length);
    if (mounted) setState(() => _error = null);
  }

  Future<void> _join() async {
    final code = _controller.text;
    if (code.length < codeLength) {
      setState(() => _error = 'Enter the $codeLength-character code');
      return;
    }
    FocusScope.of(context).unfocus();
    final provider = context.read<GameProvider>();
    final navigator = Navigator.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await provider.joinGame(code);
      if (!mounted) return;
      if (result.error != null) {
        setState(() {
          _loading = false;
          _error = result.error;
        });
        return;
      }
      // The room decides which game opens, so any code works.
      navigator.pushReplacement(
        MaterialPageRoute(builder: (_) => const OnlineGameScreen()),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = "Couldn't join. Check your connection and retry.";
      });
    }
  }

  Widget _codeBoxes() {
    final code = _controller.text;
    final activeIndex = code.length < codeLength ? code.length : -1;

    return SizedBox(
      height: 60,
      child: Stack(
        children: [
          Row(
            children: [
              for (var i = 0; i < codeLength; i++)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: RoomColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _error != null
                            ? RoomColors.pink
                            : i == activeIndex
                            ? RoomColors.gold
                            : RoomColors.border,
                        width: i == activeIndex ? 1.8 : 1,
                      ),
                    ),
                    child: Text(
                      i < code.length ? code[i] : '',
                      style: RoomText.title(size: 24),
                    ),
                  ),
                ),
            ],
          ),
          // Invisible text field that receives the typing.
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                autofocus: true,
                maxLength: codeLength,
                enableInteractiveSelection: false,
                textCapitalization: TextCapitalization.characters,
                keyboardType: TextInputType.visiblePassword,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                  TextInputFormatter.withFunction(
                        (old, value) =>
                        value.copyWith(text: value.text.toUpperCase()),
                  ),
                ],
                onChanged: (_) => setState(() => _error = null),
                onSubmitted: (_) => _join(),
                decoration: const InputDecoration(counterText: ''),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: RoomBackground(
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: RoomHeader(
                title: 'Join a room',
                subtitle: 'The game opens automatically',
                onBack: _loading ? null : () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: CenteredScroll(
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Enter the room code',
                        style: RoomText.heading(size: 20)),
                    const SizedBox(height: 18),
                    _codeBoxes(),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 36,
                      child: Text(
                        _error ?? "Enter the code shown on your friend's phone.",
                        textAlign: TextAlign.center,
                        style: RoomText.body(
                          size: 12,
                          color: _error != null
                              ? RoomColors.pink
                              : RoomColors.muted,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: 170,
                      child: RoomGhostButton(
                        text: 'Paste code',
                        height: 42,
                        icon: Icons.content_paste_rounded,
                        onPressed: _paste,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            RoomFooter(
              children: [
                RoomButton(
                  text: _loading ? 'Joining...' : 'Join room',
                  icon: Icons.vpn_key_rounded,
                  onPressed: _loading ? null : _join,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}