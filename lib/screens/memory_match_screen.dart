import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/storage_service.dart';
import '../services/audio_service.dart';
import '../theme.dart';
import '../services/ad_service.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/bouncy_button.dart';

enum MemoryDifficulty { easy, medium, hard }

class MemoryMatchScreen extends StatefulWidget {
  const MemoryMatchScreen({Key? key}) : super(key: key);

  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class CardItem {
  final String id;
  final String content;
  bool isFaceUp;
  bool isMatched;

  CardItem({required this.id, required this.content, this.isFaceUp = false, this.isMatched = false});
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen> {
  List<CardItem> _cards = [];
  CardItem? _firstSelected;
  bool _isProcessing = false;
  MemoryDifficulty _difficulty = MemoryDifficulty.easy;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ads = context.read<AdService>();
      ads.loadBannerAd();
      ads.loadRewardedAd();
    });
    _startNewGame();
  }

  void _startNewGame() {
    List<CardItem> items = [];
    final random = Random();
    
    int pairs;
    switch (_difficulty) {
      case MemoryDifficulty.easy: pairs = 6; break;
      case MemoryDifficulty.medium: pairs = 8; break;
      case MemoryDifficulty.hard: pairs = 10; break;
    }
    
    // Generate pairs
    for (int i = 0; i < pairs; i++) {
      int a = random.nextInt(10) + 1;
      int b = random.nextInt(10) + 1;
      
      // Make problems harder for harder details
      if (_difficulty == MemoryDifficulty.hard) {
        a = random.nextInt(20) + 1;
        b = random.nextInt(20) + 1;
      }
      
      String equation = '$a + $b';
      String answer = '${a + b}';
      String id = 'pair_$i';

      items.add(CardItem(id: id, content: equation));
      items.add(CardItem(id: id, content: answer));
    }

    items.shuffle();
    setState(() {
      _cards = items;
      _firstSelected = null;
      _isProcessing = false;
    });
  }

  void _onCardTap(CardItem card) async {
    if (_isProcessing || card.isFaceUp || card.isMatched) return;

    setState(() {
      card.isFaceUp = true;
    });
    context.read<AudioService>().playSfx(SfxType.click);

    if (_firstSelected == null) {
      _firstSelected = card;
    } else {
      // Check match
      _isProcessing = true;
      if (_firstSelected!.id == card.id) {
        // Match
        context.read<AudioService>().playSfx(SfxType.correct);
        setState(() {
          _firstSelected!.isMatched = true;
          card.isMatched = true;
          _firstSelected = null;
          _isProcessing = false;
        });
        _checkWin();
      } else {
        // No match
        context.read<AudioService>().playSfx(SfxType.wrong);
        await Future.delayed(Duration(milliseconds: 1000));
        setState(() {
          _firstSelected!.isFaceUp = false;
          card.isFaceUp = false;
          _firstSelected = null;
          _isProcessing = false;
        });
      }
    }
  }

  void _checkWin() {
    if (_cards.every((c) => c.isMatched)) {
      context.read<AudioService>().playSfx(SfxType.win);
      
      int points = 50;
      if (_difficulty == MemoryDifficulty.medium) points = 75;
      if (_difficulty == MemoryDifficulty.hard) points = 100;
      
      context.read<StorageService>().updateScore(points);
      
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          backgroundColor: AppTheme.softPurple,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text("You Won!", style: AppTheme.titleStyle, textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.emoji_events_rounded, size: 80, color: Colors.yellow),
              SizedBox(height: 16),
              Text("Great memory!", style: AppTheme.bodyStyle),
            ],
          ),
          actions: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BouncyButton(
                    text: "Play Again",
                    onPressed: () {
                      Navigator.pop(context);
                      _startNewGame();
                      context.read<AdService>().loadRewardedAd();
                    },
                    color: AppTheme.mint,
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
                              Navigator.pop(context);
                              _startNewGame();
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
    }
  }

  @override
  Widget build(BuildContext context) {
    int crossAxisCount = 3; // Default for Easy (12 cards -> 4 rows of 3)
    if (_difficulty == MemoryDifficulty.medium) crossAxisCount = 4; // 16 cards -> 4 rows of 4
    if (_difficulty == MemoryDifficulty.hard) crossAxisCount = 4; // 20 cards -> 5 rows of 4

    return BackgroundWrapper(
      child: Column(
        children: [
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
                    "Memory Match",
                    style: AppTheme.titleStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                // Difficulty Selector
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.slate800, width: 2),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<MemoryDifficulty>(
                      value: _difficulty,
                      icon: Icon(Icons.speed_rounded, color: AppTheme.slate800),
                      onChanged: (MemoryDifficulty? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _difficulty = newValue;
                            _startNewGame();
                          });
                        }
                      },
                      items: MemoryDifficulty.values.map((MemoryDifficulty classType) {
                        String label;
                        switch (classType) {
                          case MemoryDifficulty.easy: label = 'Easy'; break;
                          case MemoryDifficulty.medium: label = 'Med'; break;
                          case MemoryDifficulty.hard: label = 'Hard'; break;
                        }
                        return DropdownMenuItem<MemoryDifficulty>(
                          value: classType,
                          child: Text(label, style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.8,
              ),
              itemCount: _cards.length,
              itemBuilder: (context, index) {
                final card = _cards[index];
                return GestureDetector(
                  onTap: () => _onCardTap(card),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    decoration: BoxDecoration(
                      color: card.isFaceUp || card.isMatched ? AppTheme.white : AppTheme.skyBlue,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.slate800, width: 2),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 3, offset: Offset(0, 3))],
                    ),
                    transform: Matrix4.identity()..scale(card.isMatched ? 0.9 : 1.0),
                    child: Center(
                      child: card.isFaceUp || card.isMatched
                          ? FittedBox(
                              fit: BoxFit.contain,
                              child: Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Text(
                                  card.content,
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.slate800),
                                ),
                              ),
                            )
                          : Icon(Icons.question_mark_rounded, size: 32, color: Colors.white),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
