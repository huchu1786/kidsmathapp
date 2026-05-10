import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/bouncy_button.dart';

class WordScrambleScreen extends StatefulWidget {
  const WordScrambleScreen({Key? key}) : super(key: key);

  @override
  State<WordScrambleScreen> createState() => _WordScrambleScreenState();
}

class _WordScrambleScreenState extends State<WordScrambleScreen> {
  late ConfettiController _confetti;
  final TextEditingController _ctrl = TextEditingController();
  final FocusNode _focus = FocusNode();

  static const List<Map<String, String>> _wordBank = [
    {'word': 'APPLE', 'hint': '🍎 A red or green fruit'},
    {'word': 'RABBIT', 'hint': '🐰 A fluffy hopping animal'},
    {'word': 'OCEAN', 'hint': '🌊 A large body of salt water'},
    {'word': 'PLANET', 'hint': '🪐 Earth is one of these'},
    {'word': 'TIGER', 'hint': '🐯 A striped big cat'},
    {'word': 'MUSIC', 'hint': '🎵 You listen and dance to this'},
    {'word': 'CLOUD', 'hint': '☁️ Floats in the sky'},
    {'word': 'BRIDGE', 'hint': '🌉 Helps you cross water'},
    {'word': 'FLOWER', 'hint': '🌸 A plant with colorful petals'},
    {'word': 'CASTLE', 'hint': '🏰 Where kings and queens live'},
    {'word': 'ROCKET', 'hint': '🚀 Goes to space'},
    {'word': 'PENGUIN', 'hint': '🐧 A bird that cannot fly'},
    {'word': 'DOLPHIN', 'hint': '🐬 Smart ocean mammal'},
    {'word': 'RAINBOW', 'hint': '🌈 Appears after rain'},
    {'word': 'MONKEY', 'hint': '🐒 Swings on trees'},
    {'word': 'PIZZA', 'hint': '🍕 Round Italian food'},
    {'word': 'BUTTER', 'hint': '🧈 Spread on bread'},
    {'word': 'GUITAR', 'hint': '🎸 A string instrument'},
    {'word': 'GARDEN', 'hint': '🌻 Place to grow plants'},
    {'word': 'DRAGON', 'hint': '🐉 A mythical fire-breathing creature'},
  ];

  List<Map<String, String>> _remaining = [];
  late Map<String, String> _current;
  String _scrambled = '';
  String _result = '';
  Color _resultColor = Colors.green;
  int _score = 0;
  bool _hintUsed = false;
  bool _solved = false;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _remaining = List.from(_wordBank)..shuffle();
    _nextWord();
  }

  @override
  void dispose() {
    _confetti.dispose();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  String _scrambleWord(String word) {
    final chars = word.split('');
    do { chars.shuffle(); } while (chars.join() == word);
    return chars.join();
  }

  void _nextWord() {
    if (_remaining.isEmpty) _remaining = List.from(_wordBank)..shuffle();
    setState(() {
      _current = _remaining.removeAt(0);
      _scrambled = _scrambleWord(_current['word']!);
      _ctrl.clear();
      _result = '';
      _hintUsed = false;
      _solved = false;
    });
    _focus.requestFocus();
  }

  void _checkAnswer() {
    final answer = _ctrl.text.trim().toUpperCase();
    if (answer == _current['word']) {
      final pts = _hintUsed ? 5 : 10;
      setState(() {
        _score += pts;
        _result = '✅ Correct! +$pts pts';
        _resultColor = Colors.green;
        _solved = true;
      });
      _confetti.play();
      Future.delayed(const Duration(milliseconds: 1000), _nextWord);
    } else {
      setState(() {
        _result = '❌ Try again!';
        _resultColor = Colors.red;
      });
      _ctrl.clear();
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) setState(() => _result = '');
      });
    }
  }

  void _useHint() {
    setState(() {
      _hintUsed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final letters = _scrambled.split('');
    return BackgroundWrapper(
      child: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded, size: 32),
                        color: AppTheme.slate800,
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text('🔡 Word Scramble', style: AppTheme.titleStyle, textAlign: TextAlign.center),
                      ),
                    ],
                  ),
                ),

                // Score
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.lemonYellow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.slate800, width: 2),
                    ),
                    child: Text('Score: $_score', style: AppTheme.titleStyle.copyWith(fontSize: 22)),
                  ),
                ),

                const SizedBox(height: 24),

                // Hint (if used)
                if (_hintUsed) ...[
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.skyBlue.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.skyBlue, width: 2),
                    ),
                    child: Text(
                      'Hint: ${_current['hint']}',
                      style: AppTheme.bodyStyle.copyWith(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Scrambled word
                Wrap(
                  spacing: 8,
                  children: letters.map((letter) {
                    return Container(
                      width: 44,
                      height: 54,
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.softPurple, width: 3),
                        boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
                      ),
                      child: Center(
                        child: Text(
                          letter,
                          style: AppTheme.titleStyle.copyWith(fontSize: 24, color: Colors.deepPurple),
                        ),
                      ),
                    );
                  }).toList(),
                ).animate().scale(duration: 300.ms, curve: Curves.elasticOut),

                const SizedBox(height: 24),

                // Input
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.slate800, width: 3),
                          ),
                          child: TextField(
                            controller: _ctrl,
                            focusNode: _focus,
                            textAlign: TextAlign.center,
                            textCapitalization: TextCapitalization.characters,
                            style: AppTheme.titleStyle.copyWith(fontSize: 28, letterSpacing: 4),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Type answer...',
                              contentPadding: EdgeInsets.symmetric(vertical: 12),
                            ),
                            onSubmitted: (_) => _checkAnswer(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      BouncyButton(
                        text: '✔',
                        onPressed: _checkAnswer,
                        color: AppTheme.mint,
                        width: 60,
                        height: 56,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                if (_result.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: _resultColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _resultColor, width: 2),
                    ),
                    child: Text(_result, style: AppTheme.bodyStyle.copyWith(color: _resultColor)),
                  ).animate().scale(duration: 200.ms),

                const Spacer(),

                // Buttons
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      if (!_hintUsed && !_solved)
                        OutlinedButton.icon(
                          onPressed: _useHint,
                          icon: const Icon(Icons.lightbulb_outline),
                          label: const Text('Hint (-5pts)'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.orange,
                            side: const BorderSide(color: Colors.orange, width: 2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                        ),
                      OutlinedButton.icon(
                        onPressed: _nextWord,
                        icon: const Icon(Icons.skip_next_rounded),
                        label: const Text('Skip'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.slate800,
                          side: BorderSide(color: AppTheme.slate800.withOpacity(0.3), width: 2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
            ),
          ),
        ],
      ),
    );
  }
}
