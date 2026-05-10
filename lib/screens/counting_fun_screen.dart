import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../services/storage_service.dart';
import '../services/audio_service.dart';
import '../theme.dart';
import '../services/ad_service.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/bouncy_button.dart';

enum Difficulty { easy, medium, hard }

class CountingFunScreen extends StatefulWidget {
  const CountingFunScreen({Key? key}) : super(key: key);

  @override
  State<CountingFunScreen> createState() => _CountingFunScreenState();
}

class _CountingFunScreenState extends State<CountingFunScreen> {
  late ConfettiController _confettiController;
  int _targetNumber = 1;
  String _targetEmoji = '🧸';
  List<int> _options = [];
  Difficulty _difficulty = Difficulty.easy;
  int _level = 1;
  String _lastEmoji = '';
  
  // Massive list of 50+ unique items (Fruits, Animals, Plants, Objects)
  final List<String> _emojis = [
    // Fruits & Veg
    '🍎', '🍌', '🍇', '🍉', '🍓', '🍒', '🍍', '🥝', '🥑', '🌽', '🥕', '🥦', '🍄', '🍋', '🍐',
    // Animals
    '🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼', '🐨', '🐯', '🦁', '🐮', '🐷', '🐸', '🐙', '🦋', '🐞', '🐠', '🐢', '🦕',
    // Plants & Nature
    '🌵', '🎄', '🌲', '🌳', '🌴', '🌻', '🌼', '🌷', '🌹', '🍀', '🍁', '🍄',
    // Objects
    '🚗', '🚀', '⭐', '🎈', '⚽', '🏀', '🎸', '🧸', '📚', '✏️', '👑', '💎', '🔔', '🎁', '🧩'
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    // Load Banner & Rewarded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ads = context.read<AdService>();
      ads.loadBannerAd();
      ads.loadRewardedAd();
    });
    _generateLevel();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _generateLevel() {
    setState(() {
      int max;
      switch (_difficulty) {
        case Difficulty.easy:
          max = 10;
          break;
        case Difficulty.medium:
          max = 20;
          break;
        case Difficulty.hard:
          max = 50;
          break;
      }

      _targetNumber = Random().nextInt(max) + 1;
      
      // Ensure we don't repeat the same emoji twice in a row
      String newEmoji;
      do {
        newEmoji = _emojis[Random().nextInt(_emojis.length)];
      } while (newEmoji == _lastEmoji);
      
      _targetEmoji = newEmoji;
      _lastEmoji = newEmoji;
      
      // Generate options
      _options = [_targetNumber];
      while (_options.length < 4) {
        int range = max + 5; 
        int r = Random().nextInt(range) + 1;
        if (!_options.contains(r)) {
          _options.add(r);
        }
      }
      _options.shuffle();
    });
  }

  void _checkAnswer(int answer) {
    if (answer == _targetNumber) {
      // Correct
      _confettiController.play();
      context.read<AudioService>().playSfx(SfxType.correct);
      
      int points = 10;
      if (_difficulty == Difficulty.medium) points = 20;
      if (_difficulty == Difficulty.hard) points = 30;

      context.read<StorageService>().updateScore(points);
      
      setState(() {
        _level++;
      });
      
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          backgroundColor: AppTheme.mint,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text("Correct!", style: AppTheme.titleStyle, textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.star, size: 80, color: Colors.yellow),
              SizedBox(height: 10),
              Text("+$points points", style: AppTheme.buttonTextStyle),
            ],
          ),
          actions: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                   BouncyButton(
                    text: "Next",
                    onPressed: () {
                      Navigator.pop(context);
                      _generateLevel();
                      // Load next ad
                      context.read<AdService>().loadRewardedAd();
                    },
                    color: AppTheme.skyBlue,
                  ),
                  SizedBox(height: 12),
                  Consumer<AdService>(
                    builder: (context, adService, _) {
                      if (!adService.isRewardedLoaded) return SizedBox.shrink();
                      return TextButton.icon(
                        onPressed: () {
                          adService.showRewardedAd(
                            onUserEarnedReward: (reward) {
                              context.read<StorageService>().updateScore(100);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Bonus +100 Points!", style: AppTheme.buttonTextStyle), backgroundColor: Colors.green),
                              );
                              Navigator.pop(context); // Close dialog
                              _generateLevel(); // Next level
                            }
                          );
                        },
                        icon: Icon(Icons.video_library_rounded, color: AppTheme.slate800),
                        label: Text("Watch Ad (+100)", style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
                      );
                    }
                  ),
                ],
              ),
            )
          ],
        ),
      );
    } else {
      // Wrong
      context.read<AudioService>().playSfx(SfxType.wrong);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Try again!", style: AppTheme.buttonTextStyle),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double emojiSize = 60;
    if (_difficulty == Difficulty.medium) emojiSize = 45;
    if (_difficulty == Difficulty.hard) emojiSize = 30;

    return BackgroundWrapper(
      child: Stack(
        children: [
          Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_rounded, size: 32, color: AppTheme.slate800),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        "Count the $_targetEmoji",
                        style: AppTheme.titleStyle,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    // Difficulty Selector
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.slate800, width: 2),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                               color: AppTheme.lemonYellow,
                               borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              "Lvl $_level",
                              style: AppTheme.bodyStyle.copyWith(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                          SizedBox(width: 8),
                          DropdownButtonHideUnderline(
                            child: DropdownButton<Difficulty>(
                              value: _difficulty,
                              icon: Icon(Icons.speed_rounded, color: AppTheme.slate800, size: 20),
                              isDense: true,
                              onChanged: (Difficulty? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    _difficulty = newValue;
                                    _level = 1; // Reset level on difficulty change
                                    _generateLevel();
                                  });
                                }
                              },
                              items: Difficulty.values.map((Difficulty classType) {
                                String label;
                                switch (classType) {
                                  case Difficulty.easy: label = 'Easy'; break;
                                  case Difficulty.medium: label = 'Med'; break;
                                  case Difficulty.hard: label = 'Hard'; break;
                                }
                                return DropdownMenuItem<Difficulty>(
                                  value: classType,
                                  child: Text(label, style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: List.generate(_targetNumber, (index) {
                        return Text(
                          _targetEmoji,
                          style: TextStyle(fontSize: emojiSize),
                        );
                      }),
                    ),
                  ),
                ),
              ),

              // Options
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                child: Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: _options.map((option) {
                    return BouncyButton(
                      text: option.toString(),
                      onPressed: () => _checkAnswer(option),
                      width: 80,
                      height: 80,
                      color: AppTheme.softPurple,
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: 10),
            ],
          ),
          
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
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
