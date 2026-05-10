import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/storage_service.dart';
import '../services/audio_service.dart';
import '../services/ad_service.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/bouncy_button.dart';

enum MathDifficulty { easy, medium, hard }

class MathPracticeScreen extends StatefulWidget {
  const MathPracticeScreen({Key? key}) : super(key: key);

  @override
  State<MathPracticeScreen> createState() => _MathPracticeScreenState();
}

class _MathPracticeScreenState extends State<MathPracticeScreen> {
  int _num1 = 0;
  int _num2 = 0;
  String _operator = '+';
  int _answer = 0;
  List<int> _options = [];
  int _streak = 0;
  Color _backgroundColor = Colors.transparent;
  MathDifficulty _difficulty = MathDifficulty.easy;

  @override
  void initState() {
    super.initState();
    _generateProblem();
  }

  void _generateProblem() {
    setState(() {
      _backgroundColor = Colors.transparent;
      final random = Random();
      
      switch (_difficulty) {
        case MathDifficulty.easy:
          // 1-20, Addition/Subtraction
          bool isAddition = random.nextBool();
          _num1 = random.nextInt(20) + 1;
          _num2 = random.nextInt(20) + 1;
          if (!isAddition && _num1 < _num2) {
             final temp = _num1; _num1 = _num2; _num2 = temp;
          }
          _operator = isAddition ? '+' : '-';
          _answer = isAddition ? _num1 + _num2 : _num1 - _num2;
          break;

        case MathDifficulty.medium:
          // 1-100, Addition/Subtraction
          bool isAddition = random.nextBool();
          _num1 = random.nextInt(100) + 1;
          _num2 = random.nextInt(100) + 1;
          if (!isAddition && _num1 < _num2) {
             final temp = _num1; _num1 = _num2; _num2 = temp;
          }
          _operator = isAddition ? '+' : '-';
          _answer = isAddition ? _num1 + _num2 : _num1 - _num2;
          break;

        case MathDifficulty.hard:
          // Multiplication/Division
          bool isMultiplication = random.nextBool();
          if (isMultiplication) {
            _num1 = random.nextInt(12) + 1;
            _num2 = random.nextInt(12) + 1;
            _operator = 'x';
            _answer = _num1 * _num2;
          } else {
            // Division (ensure clean integer result)
            int quotient = random.nextInt(12) + 1;
            int divisor = random.nextInt(10) + 1;
            _num1 = quotient * divisor;
            _num2 = divisor;
            _operator = '÷';
            _answer = quotient;
          }
          break;
      }

      _options = [_answer];
      while (_options.length < 3) {
        int r;
        if (_difficulty == MathDifficulty.hard) {
           r = _answer + random.nextInt(10) - 5;
        } else {
           r = _answer + random.nextInt(20) - 10;
        }
        
        if (r >= 0 && !_options.contains(r)) {
          _options.add(r);
        }
      }
      _options.shuffle();
    });
  }

  void _checkAnswer(int selected) async {
    if (selected == _answer) {
      // Correct
      setState(() {
        _streak++;
        _backgroundColor = Colors.green.withOpacity(0.3);
      });
      context.read<AudioService>().playSfx(SfxType.correct);
      
      int points = 5 + _streak;
      if (_difficulty == MathDifficulty.medium) points += 5;
      if (_difficulty == MathDifficulty.hard) points += 10;
      
      context.read<StorageService>().updateScore(points);
      
      await Future.delayed(Duration(milliseconds: 500));
      _generateProblem();
    } else {
      // Wrong
      setState(() {
        _streak = 0;
        _backgroundColor = Colors.red.withOpacity(0.3);
      });
      context.read<AudioService>().playSfx(SfxType.wrong);
      await Future.delayed(Duration(milliseconds: 500));
      setState(() => _backgroundColor = Colors.transparent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          BackgroundWrapper(child: SizedBox.expand()),
          AnimatedContainer(
            duration: Duration(milliseconds: 300),
            color: _backgroundColor,
            child: Column(
              children: [
                // Header
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back_rounded, size: 32, color: AppTheme.slate800),
                          onPressed: () => Navigator.pop(context),
                        ),
                        // Difficulty Dropdown
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.slate800, width: 2),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<MathDifficulty>(
                              value: _difficulty,
                              icon: Icon(Icons.speed_rounded, color: AppTheme.slate800),
                              onChanged: (MathDifficulty? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    _difficulty = newValue;
                                    _streak = 0;
                                    _generateProblem();
                                  });
                                }
                              },
                              items: MathDifficulty.values.map((MathDifficulty classType) {
                                String label;
                                switch (classType) {
                                  case MathDifficulty.easy: label = 'Easy'; break;
                                  case MathDifficulty.medium: label = 'Medium'; break;
                                  case MathDifficulty.hard: label = 'Hard'; break;
                                }
                                return DropdownMenuItem<MathDifficulty>(
                                  value: classType,
                                  child: Text(label, style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.orangeAccent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text("Streak: 🔥 $_streak", style: AppTheme.buttonTextStyle),
                        ),
                      ],
                    ),
                  ),
                ),

                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Mascot
                          Icon(Icons.calculate_rounded, size: 80, color: AppTheme.softPurple)
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .scale(begin: Offset(1, 1), end: Offset(1.1, 1.1), duration: 1.seconds),
                          
                          SizedBox(height: 30),

                          // Problem
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: AppTheme.slate800, width: 4),
                              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
                            ),
                            child: Text(
                              "$_num1 $_operator $_num2 = ?",
                              style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppTheme.slate800),
                            ),
                          ),

                          SizedBox(height: 40),

                          // Options
                          Wrap(
                            spacing: 20,
                            runSpacing: 20,
                            alignment: WrapAlignment.center,
                            children: _options.map((opt) {
                              return BouncyButton(
                                text: opt.toString(),
                                onPressed: () => _checkAnswer(opt),
                                width: 100,
                                height: 80,
                                color: AppTheme.skyBlue,
                              );
                            }).toList(),
                          ),

                          SizedBox(height: 20),

                          // Rewarded Ad Button
                          Consumer<AdService>(
                            builder: (context, adService, child) {
                              return TextButton.icon(
                                onPressed: () {
                                  adService.showRewardedAd(
                                    onUserEarnedReward: (reward) {
                                      context.read<StorageService>().updateScore(reward.amount.toInt());
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text("You earned ${reward.amount} points!", style: AppTheme.buttonTextStyle),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    },
                                  );
                                },
                                icon: Icon(Icons.video_library_rounded, color: AppTheme.slate800),
                                label: Text("Watch Ad for +10 Points", style: AppTheme.bodyStyle),
                              );
                            },
                          ),
                          SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
