import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../services/storage_service.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/bouncy_button.dart';

class TimedMathScreen extends StatefulWidget {
  const TimedMathScreen({Key? key}) : super(key: key);

  @override
  State<TimedMathScreen> createState() => _TimedMathScreenState();
}

class _TimedMathScreenState extends State<TimedMathScreen> {
  static const int _totalTime = 60;
  late ConfettiController _confetti;
  final TextEditingController _inputCtrl = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  int _num1 = 0;
  int _num2 = 0;
  String _operator = '+';
  int _answer = 0;
  int _score = 0;
  int _streak = 0;
  int _timeLeft = _totalTime;
  bool _running = false;
  String _result = '';
  Color _resultColor = Colors.green;
  Timer? _timer;
  bool _gameOver = false;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    _generateProblem();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _inputCtrl.dispose();
    _focusNode.dispose();
    _confetti.dispose();
    super.dispose();
  }

  void _startGame() {
    setState(() {
      _score = 0;
      _streak = 0;
      _timeLeft = _totalTime;
      _running = true;
      _gameOver = false;
      _result = '';
    });
    _generateProblem();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft <= 1) {
        t.cancel();
        setState(() {
          _running = false;
          _gameOver = true;
        });
        _confetti.play();
        context.read<StorageService>().updateScore(_score);
      } else {
        setState(() => _timeLeft--);
      }
    });
    _focusNode.requestFocus();
  }

  void _generateProblem() {
    final rand = Random();
    final ops = ['+', '-', '×', '÷'];
    final op = ops[rand.nextInt(_score < 50 ? 2 : 4)];
    setState(() {
      _operator = op;
      switch (op) {
        case '+':
          _num1 = rand.nextInt(50) + 1;
          _num2 = rand.nextInt(50) + 1;
          _answer = _num1 + _num2;
          break;
        case '-':
          _num1 = rand.nextInt(50) + 1;
          _num2 = rand.nextInt(_num1) + 1;
          _answer = _num1 - _num2;
          break;
        case '×':
          _num1 = rand.nextInt(10) + 1;
          _num2 = rand.nextInt(10) + 1;
          _answer = _num1 * _num2;
          break;
        case '÷':
          _answer = rand.nextInt(10) + 1;
          _num2 = rand.nextInt(10) + 1;
          _num1 = _answer * _num2;
          break;
      }
      _inputCtrl.clear();
      _result = '';
    });
  }

  void _checkAnswer() {
    final userAns = int.tryParse(_inputCtrl.text.trim());
    if (userAns == null) return;

    if (userAns == _answer) {
      setState(() {
        _streak++;
        final bonus = 10 + _streak * 2;
        _score += bonus;
        _result = '✅ +$bonus pts! Streak: $_streak🔥';
        _resultColor = Colors.green;
      });
      _generateProblem();
    } else {
      setState(() {
        _streak = 0;
        _result = '❌ Wrong! Answer was $_answer';
        _resultColor = Colors.red;
      });
      _inputCtrl.clear();
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) setState(() => _result = '');
      });
    }
    _focusNode.requestFocus();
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
                        child: Text('⏱️ Timed Math', style: AppTheme.titleStyle, textAlign: TextAlign.center),
                      ),
                    ],
                  ),
                ),

                // Stats row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _chip('Score', '$_score', AppTheme.lemonYellow),
                    _chip('Streak', '🔥$_streak', Colors.orangeAccent.shade100),
                    _chip('Time', '${_timeLeft}s', _timeLeft <= 10 ? Colors.redAccent.shade100 : AppTheme.skyBlue),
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
                        _timeLeft > 30 ? Colors.green : _timeLeft > 15 ? Colors.orange : Colors.red,
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!_gameOver) ...[
                          // Problem
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: AppTheme.slate800, width: 4),
                              boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 16, offset: Offset(0, 8))],
                            ),
                            child: Text(
                              '$_num1 $_operator $_num2 = ?',
                              style: TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.slate800,
                                fontFamily: 'Fredoka',
                              ),
                            ),
                          ).animate().scale(duration: 250.ms, curve: Curves.easeOut),

                          const SizedBox(height: 24),

                          // Input
                          if (_running)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 140,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppTheme.slate800, width: 3),
                                  ),
                                  child: TextField(
                                    controller: _inputCtrl,
                                    focusNode: _focusNode,
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    style: AppTheme.titleStyle.copyWith(fontSize: 32),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      hintText: '?',
                                    ),
                                    onSubmitted: (_) => _checkAnswer(),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                BouncyButton(
                                  text: '✔',
                                  onPressed: _checkAnswer,
                                  color: AppTheme.mint,
                                  width: 70,
                                  height: 60,
                                ),
                              ],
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
                            ).animate().slideY(begin: 0.3, end: 0, duration: 200.ms),

                          if (!_running && !_gameOver)
                            BouncyButton(
                              text: '▶  Start!',
                              onPressed: _startGame,
                              color: AppTheme.skyBlue,
                              width: 180,
                              height: 64,
                            ),
                        ] else ...[
                          // Game Over screen
                          Container(
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: AppTheme.slate800, width: 4),
                            ),
                            child: Column(
                              children: [
                                const Text('🎉', style: TextStyle(fontSize: 64)),
                                Text('Time\'s Up!', style: AppTheme.titleStyle),
                                const SizedBox(height: 10),
                                Text('Final Score: $_score', style: AppTheme.titleStyle.copyWith(fontSize: 28, color: Colors.deepPurple)),
                                const SizedBox(height: 20),
                                BouncyButton(
                                  text: 'Play Again',
                                  onPressed: _startGame,
                                  color: AppTheme.skyBlue,
                                  width: 160,
                                  height: 56,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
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
              colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.yellow],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.slate800, width: 2),
      ),
      child: Column(
        children: [
          Text(label, style: AppTheme.bodyStyle.copyWith(fontSize: 12)),
          Text(val, style: AppTheme.titleStyle.copyWith(fontSize: 18)),
        ],
      ),
    );
  }
}
