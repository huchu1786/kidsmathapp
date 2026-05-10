import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';

class SnakeGameScreen extends StatefulWidget {
  const SnakeGameScreen({Key? key}) : super(key: key);

  @override
  State<SnakeGameScreen> createState() => _SnakeGameScreenState();
}

class _SnakeGameScreenState extends State<SnakeGameScreen> {
  static const int gridSize = 20;
  static const int cellSize = 16;

  List<Offset> _snake = [];
  Offset _food = Offset.zero;
  String _dir = 'right';
  String _nextDir = 'right';
  Timer? _timer;
  int _score = 0;
  int _best = 0;
  bool _running = false;
  bool _gameOver = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _initGame() {
    setState(() {
      _snake = [
        const Offset(10, 10),
        const Offset(9, 10),
        const Offset(8, 10),
      ];
      _dir = 'right';
      _nextDir = 'right';
      _score = 0;
      _gameOver = false;
      _running = false;
      _started = false;
      _spawnFood();
    });
  }

  void _startGame() {
    setState(() {
      _running = true;
      _started = true;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 180), (_) => _tick());
  }

  void _spawnFood() {
    final rand = Random();
    Offset pos;
    do {
      pos = Offset(rand.nextInt(gridSize).toDouble(), rand.nextInt(gridSize).toDouble());
    } while (_snake.contains(pos));
    _food = pos;
  }

  void _tick() {
    if (!_running || _gameOver) return;
    setState(() {
      _dir = _nextDir;
      Offset head = _snake.first;
      Offset newHead;
      switch (_dir) {
        case 'up': newHead = Offset(head.dx, head.dy - 1); break;
        case 'down': newHead = Offset(head.dx, head.dy + 1); break;
        case 'left': newHead = Offset(head.dx - 1, head.dy); break;
        default: newHead = Offset(head.dx + 1, head.dy); break;
      }

      // Wall collision
      if (newHead.dx < 0 || newHead.dx >= gridSize || newHead.dy < 0 || newHead.dy >= gridSize) {
        _endGame();
        return;
      }
      // Self collision
      if (_snake.contains(newHead)) {
        _endGame();
        return;
      }

      _snake.insert(0, newHead);
      if (newHead == _food) {
        _score += 10;
        if (_score > _best) _best = _score;
        _spawnFood();
      } else {
        _snake.removeLast();
      }
    });
  }

  void _endGame() {
    _timer?.cancel();
    setState(() {
      _gameOver = true;
      _running = false;
    });
  }

  void _changeDir(String newDir) {
    const opposites = {'up': 'down', 'down': 'up', 'left': 'right', 'right': 'left'};
    if (opposites[newDir] != _dir) {
      _nextDir = newDir;
    }
    if (!_started) _startGame();
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: Focus(
          autofocus: true,
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent) {
              if (event.logicalKey == LogicalKeyboardKey.arrowUp) _changeDir('up');
              if (event.logicalKey == LogicalKeyboardKey.arrowDown) _changeDir('down');
              if (event.logicalKey == LogicalKeyboardKey.arrowLeft) _changeDir('left');
              if (event.logicalKey == LogicalKeyboardKey.arrowRight) _changeDir('right');
            }
            return KeyEventResult.handled;
          },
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
                      onPressed: () { _timer?.cancel(); Navigator.pop(context); },
                    ),
                    Expanded(
                      child: Text('🐍 Snake', style: AppTheme.titleStyle, textAlign: TextAlign.center),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh_rounded, size: 32),
                      color: AppTheme.slate800,
                      onPressed: () { _timer?.cancel(); _initGame(); },
                    ),
                  ],
                ),
              ),

              // Scores
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _chip('Score', '$_score', AppTheme.skyBlue),
                  _chip('Best', '$_best', Colors.orangeAccent),
                ],
              ),

              const SizedBox(height: 12),

              // Game board
              Expanded(
                child: Center(
                  child: GestureDetector(
                    onVerticalDragUpdate: (d) {
                      if (d.delta.dy < -3) _changeDir('up');
                      if (d.delta.dy > 3) _changeDir('down');
                    },
                    onHorizontalDragUpdate: (d) {
                      if (d.delta.dx < -3) _changeDir('left');
                      if (d.delta.dx > 3) _changeDir('right');
                    },
                    child: Container(
                      width: (gridSize * cellSize).toDouble(),
                      height: (gridSize * cellSize).toDouble(),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D1117),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.slate800.withOpacity(0.4), width: 2),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8)),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Grid dots
                          CustomPaint(
                            size: Size((gridSize * cellSize).toDouble(), (gridSize * cellSize).toDouble()),
                            painter: _GridPainter(),
                          ),
                          // Food
                          Positioned(
                            left: _food.dx * cellSize,
                            top: _food.dy * cellSize,
                            child: Container(
                              width: cellSize.toDouble(),
                              height: cellSize.toDouble(),
                              decoration: BoxDecoration(
                                color: Colors.redAccent,
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.6), blurRadius: 8)],
                              ),
                              child: const Center(child: Text('🍎', style: TextStyle(fontSize: 10))),
                            ),
                          ),
                          // Snake
                          for (int i = 0; i < _snake.length; i++)
                            Positioned(
                              left: _snake[i].dx * cellSize,
                              top: _snake[i].dy * cellSize,
                              child: Container(
                                width: cellSize.toDouble() - 1,
                                height: cellSize.toDouble() - 1,
                                decoration: BoxDecoration(
                                  color: i == 0
                                      ? const Color(0xFF57d163)
                                      : const Color(0xFF3da84a),
                                  borderRadius: BorderRadius.circular(i == 0 ? 6 : 3),
                                ),
                              ),
                            ),
                          // Overlay
                          if (!_started || _gameOver)
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.65),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _gameOver ? '💀 Game Over!' : '🐍 Snake',
                                      style: AppTheme.titleStyle.copyWith(color: Colors.white, fontSize: 28),
                                    ),
                                    if (_gameOver)
                                      Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Text('Score: $_score', style: AppTheme.bodyStyle.copyWith(color: Colors.white70)),
                                      ),
                                    const SizedBox(height: 16),
                                    ElevatedButton(
                                      onPressed: () { _timer?.cancel(); _initGame(); Future.delayed(const Duration(milliseconds: 100), _startGame); },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF57d163),
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                                      ),
                                      child: Text(_gameOver ? 'Play Again' : 'Start Game', style: AppTheme.bodyStyle.copyWith(color: Colors.white)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Controls
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _ctrlBtn('▲', () => _changeDir('up')),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _ctrlBtn('◀', () => _changeDir('left')),
                        const SizedBox(width: 58),
                        _ctrlBtn('▶', () => _changeDir('right')),
                      ],
                    ),
                    _ctrlBtn('▼', () => _changeDir('down')),
                  ],
                ),
              ),
            ],
        ),
      ),
    );
  }

  Widget _chip(String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.slate800, width: 2),
      ),
      child: Row(
        children: [
          Text('$label: ', style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
          Text(val, style: AppTheme.titleStyle.copyWith(fontSize: 20)),
        ],
      ),
    );
  }

  Widget _ctrlBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.slate800, width: 2),
          boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
        ),
        child: Center(
          child: Text(label, style: AppTheme.titleStyle.copyWith(fontSize: 22)),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.04)..strokeWidth = 0.5;
    for (int i = 0; i <= 20; i++) {
      canvas.drawLine(Offset(i * 16.0, 0), Offset(i * 16.0, size.height), paint);
      canvas.drawLine(Offset(0, i * 16.0), Offset(size.width, i * 16.0), paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
