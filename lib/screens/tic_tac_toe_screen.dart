import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({Key? key}) : super(key: key);

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  late ConfettiController _confetti;
  List<String> _board = List.filled(9, '');
  bool _playerTurn = true;
  String _status = "Your turn! (✖)";
  List<int> _winLine = [];
  int _playerWins = 0;
  int _aiWins = 0;
  int _draws = 0;
  bool _gameOver = false;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _resetGame() {
    setState(() {
      _board = List.filled(9, '');
      _playerTurn = true;
      _status = "Your turn! (✖)";
      _winLine = [];
      _gameOver = false;
    });
  }

  void _playerMove(int index) {
    if (_board[index].isNotEmpty || !_playerTurn || _gameOver) return;
    setState(() {
      _board[index] = 'X';
      _playerTurn = false;
    });

    final win = _checkWinner(_board);
    if (win != null) {
      setState(() {
        _winLine = win;
        _status = "🎉 You Win!";
        _playerWins++;
        _gameOver = true;
      });
      _confetti.play();
      return;
    }
    if (_board.every((c) => c.isNotEmpty)) {
      setState(() {
        _status = "It's a Draw!";
        _draws++;
        _gameOver = true;
      });
      return;
    }
    setState(() => _status = "AI is thinking...");
    Future.delayed(const Duration(milliseconds: 400), _aiMove);
  }

  void _aiMove() {
    if (_gameOver) return;
    int best = -9999;
    int bestIndex = -1;
    for (int i = 0; i < 9; i++) {
      if (_board[i].isEmpty) {
        _board[i] = 'O';
        int score = _minimax(_board, false, -9999, 9999, 0);
        _board[i] = '';
        if (score > best) {
          best = score;
          bestIndex = i;
        }
      }
    }
    if (bestIndex == -1) return;
    setState(() {
      _board[bestIndex] = 'O';
      _playerTurn = true;
    });

    final win = _checkWinner(_board);
    if (win != null) {
      setState(() {
        _winLine = win;
        _status = "🤖 AI Wins!";
        _aiWins++;
        _gameOver = true;
      });
      return;
    }
    if (_board.every((c) => c.isNotEmpty)) {
      setState(() {
        _status = "It's a Draw!";
        _draws++;
        _gameOver = true;
      });
      return;
    }
    setState(() => _status = "Your turn! (✖)");
  }

  int _minimax(List<String> board, bool isMax, int alpha, int beta, int depth) {
    final win = _checkWinner(board);
    if (win != null) return isMax ? -10 + depth : 10 - depth;
    if (board.every((c) => c.isNotEmpty)) return 0;

    if (isMax) {
      int best = -9999;
      for (int i = 0; i < 9; i++) {
        if (board[i].isEmpty) {
          board[i] = 'O';
          best = max(best, _minimax(board, false, alpha, beta, depth + 1));
          board[i] = '';
          alpha = max(alpha, best);
          if (beta <= alpha) break;
        }
      }
      return best;
    } else {
      int best = 9999;
      for (int i = 0; i < 9; i++) {
        if (board[i].isEmpty) {
          board[i] = 'X';
          best = min(best, _minimax(board, true, alpha, beta, depth + 1));
          board[i] = '';
          beta = min(beta, best);
          if (beta <= alpha) break;
        }
      }
      return best;
    }
  }

  List<int>? _checkWinner(List<String> b) {
    const lines = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8],
      [0, 3, 6], [1, 4, 7], [2, 5, 8],
      [0, 4, 8], [2, 4, 6],
    ];
    for (final line in lines) {
      if (b[line[0]].isNotEmpty &&
          b[line[0]] == b[line[1]] &&
          b[line[1]] == b[line[2]]) {
        return line;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Header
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
                        child: Text(
                          'Tic-Tac-Toe',
                          style: AppTheme.titleStyle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh_rounded, size: 32),
                        color: AppTheme.slate800,
                        onPressed: _resetGame,
                      ),
                    ],
                  ),
                ),

                // Score row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _scoreChip('You', _playerWins, AppTheme.skyBlue),
                    _scoreChip('Draw', _draws, AppTheme.lemonYellow),
                    _scoreChip('AI', _aiWins, Colors.redAccent.shade100),
                  ],
                ),

                const SizedBox(height: 16),

                // Status
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.slate800, width: 2),
                  ),
                  child: Text(
                    _status,
                    style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
                  ),
                ).animate().scale(duration: 300.ms, curve: Curves.easeOut),

                const SizedBox(height: 24),

                // Board
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                    ),
                    itemCount: 9,
                    itemBuilder: (ctx, i) {
                      final isWin = _winLine.contains(i);
                      final val = _board[i];
                      return GestureDetector(
                        onTap: () => _playerMove(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isWin
                                ? Colors.yellow.shade200
                                : Colors.white.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isWin ? Colors.orange : AppTheme.slate800.withOpacity(0.2),
                              width: isWin ? 3 : 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isWin ? Colors.orange.withOpacity(0.4) : Colors.black12,
                                blurRadius: isWin ? 15 : 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: val.isEmpty
                                ? const SizedBox()
                                : Text(
                                    val == 'X' ? '✖' : '⭕',
                                    style: TextStyle(
                                      fontSize: 52,
                                      color: val == 'X' ? AppTheme.skyBlue.withAlpha(220) : Colors.redAccent,
                                    ),
                                  ).animate().scale(
                                    duration: 250.ms,
                                    curve: Curves.elasticOut,
                                  ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 30),

                if (_gameOver)
                  ElevatedButton.icon(
                    onPressed: _resetGame,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Play Again'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.skyBlue,
                      foregroundColor: AppTheme.slate800,
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      textStyle: AppTheme.buttonTextStyle.copyWith(fontSize: 20),
                    ),
                  ).animate().scale(duration: 300.ms),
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

  Widget _scoreChip(String label, int score, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.slate800, width: 2),
      ),
      child: Column(
        children: [
          Text(label, style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
          Text('$score', style: AppTheme.titleStyle.copyWith(fontSize: 24)),
        ],
      ),
    );
  }
}
