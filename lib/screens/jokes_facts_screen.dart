import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';

class JokesFactsScreen extends StatefulWidget {
  const JokesFactsScreen({Key? key}) : super(key: key);

  @override
  State<JokesFactsScreen> createState() => _JokesFactsScreenState();
}

class _JokesFactsScreenState extends State<JokesFactsScreen> {
  static const List<Map<String, String>> _jokes = [
    {'q': 'Why can\'t a bicycle stand on its own?', 'a': 'Because it\'s two-tired! 🚲'},
    {'q': 'What do you call a fish without eyes?', 'a': 'A fsh! 🐟'},
    {'q': 'Why did the scarecrow win an award?', 'a': 'Because he was outstanding in his field! 🌾'},
    {'q': 'What do you call a sleeping dinosaur?', 'a': 'A dino-snore! 🦕'},
    {'q': 'Why did the math book look so sad?', 'a': 'Because it had too many problems! 📚'},
    {'q': 'What do you call a bear with no teeth?', 'a': 'A gummy bear! 🐻'},
    {'q': 'Why did the banana go to the doctor?', 'a': 'Because it wasn\'t peeling well! 🍌'},
    {'q': 'What do clouds wear under their shorts?', 'a': 'Thunderwear! ⛈️'},
    {'q': 'What is a vampire\'s favorite fruit?', 'a': 'A blood orange! 🧛'},
    {'q': 'Why don\'t scientists trust atoms?', 'a': 'Because they make up everything! ⚛️'},
    {'q': 'What do you call a lazy kangaroo?', 'a': 'A pouch potato! 🦘'},
    {'q': 'Why was the computer cold?', 'a': 'It left its Windows open! 💻'},
    {'q': 'What do you call cheese that isn\'t yours?', 'a': 'Nacho cheese! 🧀'},
    {'q': 'Why can\'t Elsa have a balloon?', 'a': 'Because she\'ll let it go! 🎈'},
    {'q': 'What do you call a fake noodle?', 'a': 'An impasta! 🍝'},
  ];

  static const List<String> _facts = [
    '🐝 A bee has five eyes!',
    '🌊 The ocean covers about 71% of Earth\'s surface.',
    '🐘 Elephants are the only animals that can\'t jump!',
    '🍯 Honey never spoils — they found 3000-year-old honey in Egyptian tombs!',
    '🦷 Snails have thousands of tiny teeth on their tongues.',
    '⚡ Lightning strikes Earth about 100 times every second!',
    '🌙 The Moon is moving away from Earth by 3.8cm each year.',
    '🐬 Dolphins sleep with one eye open.',
    '🌡️ Hot water can freeze faster than cold water — called the Mpemba effect!',
    '🦋 Butterflies taste with their feet!',
    '🐋 A blue whale\'s heart is the size of a small car.',
    '🎵 Music can make plants grow faster!',
    '🌈 Rainbows are actually full circles — we just see half from the ground.',
    '🍓 Strawberries are not actually berries, but bananas are!',
    '👃 Your nose can detect over 1 trillion different smells.',
  ];

  String? _jokeQuestion;
  String? _jokeAnswer;
  bool _showAnswer = false;
  String? _fact;
  final Random _rand = Random();

  void _newJoke() {
    final joke = _jokes[_rand.nextInt(_jokes.length)];
    setState(() {
      _jokeQuestion = joke['q'];
      _jokeAnswer = joke['a'];
      _showAnswer = false;
      _fact = null;
    });
  }

  void _revealAnswer() {
    setState(() => _showAnswer = true);
  }

  void _newFact() {
    setState(() {
      _fact = _facts[_rand.nextInt(_facts.length)];
      _jokeQuestion = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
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
                    child: Text('😄 Jokes & Facts', style: AppTheme.titleStyle, textAlign: TextAlign.center),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const SizedBox(height: 8),

                    if (_jokeQuestion == null && _fact == null) ...[
                      const Text('😂', style: TextStyle(fontSize: 80)).animate(onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(1,1), end: const Offset(1.1, 1.1), duration: 600.ms),
                      const SizedBox(height: 16),
                      Text(
                        'Ready to laugh & learn?',
                        style: AppTheme.titleStyle.copyWith(fontSize: 22),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pick a joke or a fun fact!',
                        style: AppTheme.bodyStyle.copyWith(color: Colors.grey),
                      ),
                    ],

                    // Joke card
                    if (_jokeQuestion != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppTheme.lemonYellow,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppTheme.slate800, width: 3),
                          boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 10)],
                        ),
                        child: Column(
                          children: [
                            const Text('🤔', style: TextStyle(fontSize: 48)),
                            const SizedBox(height: 12),
                            Text(
                              _jokeQuestion!,
                              style: AppTheme.bodyStyle.copyWith(fontSize: 18),
                              textAlign: TextAlign.center,
                            ),
                            if (!_showAnswer) ...[
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: _revealAnswer,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                                ),
                                child: Text('Show Answer!', style: AppTheme.bodyStyle.copyWith(color: Colors.white)),
                              ),
                            ] else ...[
                              const SizedBox(height: 16),
                              const Divider(),
                              const SizedBox(height: 12),
                              Text(
                                _jokeAnswer!,
                                style: AppTheme.titleStyle.copyWith(fontSize: 22, color: Colors.deepOrange),
                                textAlign: TextAlign.center,
                              ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
                            ],
                          ],
                        ),
                      ),
                    ],

                    // Fact card
                    if (_fact != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppTheme.skyBlue.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppTheme.skyBlue, width: 3),
                          boxShadow: [BoxShadow(color: AppTheme.skyBlue.withOpacity(0.2), blurRadius: 12)],
                        ),
                        child: Column(
                          children: [
                            const Text('🤩', style: TextStyle(fontSize: 48)),
                            const SizedBox(height: 8),
                            Text(
                              'Did You Know?',
                              style: AppTheme.titleStyle.copyWith(fontSize: 18, color: Colors.blueAccent),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _fact!,
                              style: AppTheme.bodyStyle.copyWith(fontSize: 20),
                              textAlign: TextAlign.center,
                            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 40),

                    // Buttons
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      alignment: WrapAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _newJoke,
                          icon: const Text('😂', style: TextStyle(fontSize: 20)),
                          label: const Text('Tell Me a Joke!'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orangeAccent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            textStyle: AppTheme.buttonTextStyle.copyWith(fontSize: 18),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _newFact,
                          icon: const Text('🤯', style: TextStyle(fontSize: 20)),
                          label: const Text('Fun Fact!'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.skyBlue,
                            foregroundColor: AppTheme.slate800,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            textStyle: AppTheme.buttonTextStyle.copyWith(fontSize: 18),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
