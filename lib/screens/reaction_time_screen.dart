import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/bouncy_button.dart';

class ReactionTimeScreen extends StatefulWidget {
  const ReactionTimeScreen({Key? key}) : super(key: key);

  @override
  State<ReactionTimeScreen> createState() => _ReactionTimeScreenState();
}

class _ReactionTimeScreenState extends State<ReactionTimeScreen> {
  // States: idle, waiting, ready, result, toosoon
  String _state = 'idle';
  int? _best;
  int? _last;
  List<int> _results = [];
  Timer? _waitTimer;
  DateTime? _startTime;

  @override
  void dispose() {
    _waitTimer?.cancel();
    super.dispose();
  }

  void _handleTap() {
    switch (_state) {
      case 'idle':
      case 'result':
      case 'toosoon':
        _startWaiting();
        break;
      case 'waiting':
        // Too soon!
        _waitTimer?.cancel();
        setState(() => _state = 'toosoon');
        break;
      case 'ready':
        _recordResult();
        break;
    }
  }

  void _startWaiting() {
    setState(() => _state = 'waiting');
    final delay = Duration(milliseconds: 2000 + (3000 * (DateTime.now().millisecondsSinceEpoch % 1000) ~/ 1000));
    _waitTimer = Timer(delay, () {
      if (mounted) {
        setState(() => _state = 'ready');
        _startTime = DateTime.now();
      }
    });
  }

  void _recordResult() {
    final elapsed = DateTime.now().difference(_startTime!).inMilliseconds;
    setState(() {
      _last = elapsed;
      _results.add(elapsed);
      if (_best == null || elapsed < _best!) _best = elapsed;
      _state = 'result';
    });
  }

  String get _statusText {
    switch (_state) {
      case 'idle': return 'Tap to start!';
      case 'waiting': return '⏳ Wait for it...';
      case 'ready': return '🟢 TAP NOW!';
      case 'result': return 'You tapped in\n${_last}ms';
      case 'toosoon': return '😅 Too soon!\nTap to retry';
      default: return '';
    }
  }

  Color get _boxColor {
    switch (_state) {
      case 'idle': return Colors.white.withOpacity(0.7);
      case 'waiting': return Colors.redAccent.shade100;
      case 'ready': return Colors.green.shade300;
      case 'result': return AppTheme.skyBlue;
      case 'toosoon': return Colors.orange.shade200;
      default: return Colors.white;
    }
  }

  String get _ratingText {
    if (_last == null) return '';
    if (_last! < 150) return '⚡ LIGHTNING!';
    if (_last! < 200) return '🚀 Amazing!';
    if (_last! < 250) return '👍 Great!';
    if (_last! < 350) return '😊 Good!';
    return '🐢 Keep Practicing!';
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
                    child: Text('⚡ Reaction Time', style: AppTheme.titleStyle, textAlign: TextAlign.center),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded, size: 32),
                    color: AppTheme.slate800,
                    onPressed: () {
                      _waitTimer?.cancel();
                      setState(() { _state = 'idle'; _results.clear(); _best = null; _last = null; });
                    },
                  ),
                ],
              ),
            ),

            // Stats
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _chip('Best', _best != null ? '${_best}ms' : '--', AppTheme.lemonYellow),
                _chip('Last', _last != null ? '${_last}ms' : '--', AppTheme.skyBlue),
                _chip('Attempts', '${_results.length}', AppTheme.mint),
              ],
            ),

            const SizedBox(height: 24),

            // Main tap area
            Expanded(
              child: GestureDetector(
                onTap: _handleTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: _boxColor,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: AppTheme.slate800, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: _state == 'ready' ? Colors.green.withOpacity(0.5) : Colors.black12,
                          blurRadius: _state == 'ready' ? 30 : 10,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _state == 'ready' ? '⚡' : _state == 'result' ? '🎯' : '👆',
                          style: const TextStyle(fontSize: 64),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _statusText,
                          textAlign: TextAlign.center,
                          style: AppTheme.titleStyle.copyWith(
                            fontSize: _state == 'result' ? 36 : 28,
                            color: _state == 'ready' ? Colors.white : AppTheme.slate800,
                          ),
                        ),
                        if (_state == 'result') ...[
                          const SizedBox(height: 8),
                          Text(
                            _ratingText,
                            style: AppTheme.bodyStyle.copyWith(fontSize: 20, color: Colors.deepPurple),
                          ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
                          const SizedBox(height: 24),
                          Text(
                            'Tap to try again!',
                            style: AppTheme.bodyStyle.copyWith(color: AppTheme.slate800.withOpacity(0.6)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // History
            if (_results.length > 1)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('Last ${_results.length > 5 ? 5 : _results.length} Results',
                        style: AppTheme.bodyStyle.copyWith(fontSize: 14, color: Colors.grey)),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: _results.reversed.take(5).map((r) {
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: r < 200 ? Colors.green.shade100 : r < 300 ? Colors.orange.shade100 : Colors.red.shade100,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppTheme.slate800.withOpacity(0.2)),
                          ),
                          child: Text('${r}ms', style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),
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
          Text(val, style: AppTheme.titleStyle.copyWith(fontSize: 18)),
        ],
      ),
    );
  }
}
