import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';

class WhackAMoleScreen extends StatefulWidget {
  const WhackAMoleScreen({Key? key}) : super(key: key);

  @override
  State<WhackAMoleScreen> createState() => _WhackAMoleScreenState();
}

class _WhackAMoleScreenState extends State<WhackAMoleScreen> {
  static const int _totalTime = 30;
  late ConfettiController _confetti;
  List<bool> _moles = List.filled(9, false);
  List<bool> _whacked = List.filled(9, false);
  int _score = 0;
  int _timeLeft = _totalTime;
  bool _running = false;
  Timer? _gameTimer;
  Timer? _moleTimer;
  int? _activeMole;
  List<int> _scores = [];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _moleTimer?.cancel();
    _confetti.dispose();
    super.dispose();
  }

  void _startGame() {
    setState(() {
      _moles = List.filled(9, false);
      _whacked = List.filled(9, false);
      _score = 0;
      _timeLeft = _totalTime;
      _running = true;
      _activeMole = null;
    });

    _gameTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft <= 1) {
        t.cancel();
        _moleTimer?.cancel();
        setState(() {
          _running = false;
          _moles = List.filled(9, false);
        });
        _confetti.play();
        _scores.add(_score);
      } else {
        setState(() => _timeLeft--);
      }
    });

    _scheduleNextMole();
  }

  void _scheduleNextMole() {
    final delay = 400 + Random().nextInt(700);
    _moleTimer = Timer(Duration(milliseconds: delay), () {
      if (!_running || !mounted) return;
      final idx = Random().nextInt(9);
      setState(() {
        if (_activeMole != null) _moles[_activeMole!] = false;
        _activeMole = idx;
        _moles[idx] = true;
      });

      // Auto-hide mole
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted && _running) {
          setState(() => _moles[idx] = false);
          _scheduleNextMole();
        }
      });
    });
  }

  void _whackMole(int i) {
    if (!_running || !_moles[i]) return;
    setState(() {
      _score += 10;
      _moles[i] = false;
      _whacked[i] = true;
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _whacked[i] = false);
    });
  }

  int get _bestScore => _scores.isEmpty ? 0 : _scores.reduce(max);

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
                        child: Text('🐹 Whack-a-Mole', style: AppTheme.titleStyle, textAlign: TextAlign.center),
                      ),
                    ],
                  ),
                ),

                // Stats
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _chip('Score', '$_score', Colors.orangeAccent.shade100),
                    _chip('Time', '${_timeLeft}s', _timeLeft <= 10 ? Colors.redAccent.shade100 : AppTheme.skyBlue),
                    _chip('Best', '$_bestScore', AppTheme.mint),
                  ],
                ),

                // Timer bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: _timeLeft / _totalTime,
                      minHeight: 12,
                      backgroundColor: Colors.black12,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _timeLeft > 15 ? Colors.green : _timeLeft > 8 ? Colors.orange : Colors.red,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Game grid
                Expanded(
                  child: Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                        ),
                        itemCount: 9,
                        itemBuilder: (ctx, i) {
                          return GestureDetector(
                            onTap: () => _whackMole(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              decoration: BoxDecoration(
                                color: _whacked[i]
                                    ? Colors.green.shade200
                                    : _moles[i]
                                        ? Colors.yellow.shade200
                                        : Colors.white.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _moles[i] ? Colors.orange : AppTheme.slate800.withOpacity(0.2),
                                  width: _moles[i] ? 3 : 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _moles[i] ? Colors.orange.withOpacity(0.4) : Colors.black12,
                                    blurRadius: _moles[i] ? 15 : 6,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: _whacked[i]
                                    ? Text('💥', style: TextStyle(fontSize: 40)).animate().scale(duration: 200.ms)
                                    : _moles[i]
                                        ? Text('🐹', style: TextStyle(fontSize: 44)).animate().slideY(begin: 0.5, end: 0, duration: 150.ms)
                                        : Text('🕳️', style: TextStyle(fontSize: 36, color: Colors.black26)),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: _running
                      ? const SizedBox.shrink()
                      : Column(
                          children: [
                            if (!_running && _scores.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: AppTheme.lemonYellow,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppTheme.slate800, width: 2),
                                  ),
                                  child: Text(
                                    'Last Score: $_score',
                                    style: AppTheme.titleStyle.copyWith(fontSize: 22),
                                  ),
                                ),
                              ),
                            ElevatedButton.icon(
                              onPressed: _startGame,
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: Text(_scores.isEmpty ? 'Start Game!' : 'Play Again!'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orangeAccent,
                                foregroundColor: AppTheme.slate800,
                                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                textStyle: AppTheme.buttonTextStyle.copyWith(fontSize: 20),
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

  Widget _chip(String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.slate800, width: 2),
      ),
      child: Column(
        children: [
          Text(label, style: AppTheme.bodyStyle.copyWith(fontSize: 12)),
          Text(val, style: AppTheme.titleStyle.copyWith(fontSize: 20)),
        ],
      ),
    );
  }
}
