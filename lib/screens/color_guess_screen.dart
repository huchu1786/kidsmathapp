import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/bouncy_button.dart';

class ColorGuessScreen extends StatefulWidget {
  const ColorGuessScreen({Key? key}) : super(key: key);

  @override
  State<ColorGuessScreen> createState() => _ColorGuessScreenState();
}

class _ColorGuessScreenState extends State<ColorGuessScreen> {
  late ConfettiController _confetti;

  static const List<Map<String, dynamic>> _colors = [
    {'name': 'Red', 'color': Color(0xFFFF6B6B)},
    {'name': 'Orange', 'color': Color(0xFFFF9F43)},
    {'name': 'Yellow', 'color': Color(0xFFFFD93D)},
    {'name': 'Green', 'color': Color(0xFF57D163)},
    {'name': 'Sky Blue', 'color': Color(0xFF4DC9F6)},
    {'name': 'Purple', 'color': Color(0xFFC44DFF)},
    {'name': 'Pink', 'color': Color(0xFFFF6B9D)},
    {'name': 'Teal', 'color': Color(0xFF1ABC9C)},
    {'name': 'Coral', 'color': Color(0xFFFF7F50)},
    {'name': 'Mint', 'color': Color(0xFF98FF98)},
    {'name': 'Gold', 'color': Color(0xFFFFD700)},
    {'name': 'Violet', 'color': Color(0xFF8B5CF6)},
  ];

  late Map<String, dynamic> _target;
  late List<Map<String, dynamic>> _options;
  int _score = 0;
  int _round = 0;
  int _total = 10;
  bool _answered = false;
  int? _selectedIndex;
  bool _gameOver = false;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _newRound();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _newRound() {
    final rand = Random();
    final shuffled = List<Map<String, dynamic>>.from(_colors)..shuffle(rand);
    setState(() {
      _target = shuffled.first;
      _options = shuffled.take(6).toList()..shuffle(rand);
      _answered = false;
      _selectedIndex = null;
    });
  }

  void _guess(int index) {
    if (_answered) return;
    final correct = _options[index]['name'] == _target['name'];
    setState(() {
      _answered = true;
      _selectedIndex = index;
      _round++;
      if (correct) {
        _score++;
        _confetti.play();
      }
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      if (_round >= _total) {
        setState(() => _gameOver = true);
      } else {
        _newRound();
      }
    });
  }

  void _restart() {
    setState(() {
      _score = 0;
      _round = 0;
      _gameOver = false;
    });
    _newRound();
  }

  @override
  Widget build(BuildContext context) {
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
                        child: Text('🎨 Color Guess', style: AppTheme.titleStyle, textAlign: TextAlign.center),
                      ),
                    ],
                  ),
                ),

                // Score bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _chip('Score', '$_score', AppTheme.lemonYellow),
                      _chip('Round', '$_round/$_total', AppTheme.skyBlue),
                    ],
                  ),
                ),

                const SizedBox(height: 8),
                // Progress
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: _round / _total,
                      minHeight: 10,
                      backgroundColor: Colors.black12,
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.mint),
                    ),
                  ),
                ),

                if (!_gameOver) ...[
                  const SizedBox(height: 16),
                  Text(
                    'What color is this?',
                    style: AppTheme.bodyStyle.copyWith(fontSize: 16, color: AppTheme.slate800.withOpacity(0.7)),
                  ),
                  const SizedBox(height: 16),

                  // Color box
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: _target['color'],
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: AppTheme.slate800, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: (_target['color'] as Color).withOpacity(0.5),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                  ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),

                  const SizedBox(height: 28),

                  // Options grid
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                        ),
                        itemCount: _options.length,
                        itemBuilder: (ctx, i) {
                          final isCorrect = _options[i]['name'] == _target['name'];
                          final isSelected = _selectedIndex == i;
                          Color borderCol = AppTheme.slate800.withOpacity(0.2);
                          Color bg = Colors.white.withOpacity(0.8);
                          if (_answered) {
                            if (isCorrect) {
                              borderCol = Colors.green;
                              bg = Colors.green.shade100;
                            } else if (isSelected) {
                              borderCol = Colors.red;
                              bg = Colors.red.shade100;
                            }
                          }
                          return GestureDetector(
                            onTap: () => _guess(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: borderCol, width: 2),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: _options[i]['color'],
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppTheme.slate800.withOpacity(0.3)),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(_options[i]['name'], style: AppTheme.bodyStyle.copyWith(fontSize: 16)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ] else ...[
                  // Game Over
                  Expanded(
                    child: Center(
                      child: Container(
                        margin: const EdgeInsets.all(24),
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: AppTheme.slate800, width: 4),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🎉', style: TextStyle(fontSize: 60)),
                            Text('Game Over!', style: AppTheme.titleStyle),
                            const SizedBox(height: 8),
                            Text(
                              '$_score / $_total correct',
                              style: AppTheme.titleStyle.copyWith(fontSize: 26, color: Colors.deepPurple),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _score >= 9 ? '🌟 Color Expert!' : _score >= 7 ? '👍 Great Job!' : '📚 Keep Learning!',
                              style: AppTheme.bodyStyle,
                            ),
                            const SizedBox(height: 24),
                            BouncyButton(
                              text: 'Play Again',
                              onPressed: _restart,
                              color: AppTheme.skyBlue,
                              width: 160,
                              height: 54,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 16),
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

  Widget _chip(String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.slate800, width: 2),
      ),
      child: Row(
        children: [
          Text('$label: ', style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
          Text(val, style: AppTheme.titleStyle.copyWith(fontSize: 18)),
        ],
      ),
    );
  }
}
