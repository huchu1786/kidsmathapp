import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/storage_service.dart';
import '../services/audio_service.dart';
import '../services/data_service.dart';
import '../services/ad_service.dart';
import '../models/story_model.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/bouncy_button.dart';

class StoryAdventureScreen extends StatefulWidget {
  const StoryAdventureScreen({Key? key}) : super(key: key);

  @override
  State<StoryAdventureScreen> createState() => _StoryAdventureScreenState();
}

class _StoryAdventureScreenState extends State<StoryAdventureScreen> {
  String _selectedTopic = 'Space';
  StoryModel? _currentStory;
  bool _showHint = false;

  final List<String> _topics = ['Space', 'Dinos', 'Magic'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ads = context.read<AdService>();
      ads.loadBannerAd();
      ads.loadRewardedAd();
    });
    _loadStory();
  }

  void _loadStory() {
    setState(() {
      _currentStory = DataService.getRandomStory(_selectedTopic);
      _showHint = false;
    });
  }

  void _checkAnswer(String selected) {
    if (_currentStory == null) return;

    if (selected == _currentStory!.answer) {
      // Correct
      context.read<AudioService>().playSfx(SfxType.correct);
      context.read<StorageService>().updateScore(20);
      
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          backgroundColor: AppTheme.mint,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text("Awesome!", style: AppTheme.titleStyle),
          content: Text("You solved the story!", style: AppTheme.bodyStyle),
          actions: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                   BouncyButton(
                    text: "Next Story",
                    onPressed: () {
                      Navigator.pop(context);
                      _loadStory();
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
                              Navigator.pop(context);
                              _loadStory();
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
          content: Text("Oops! Try again.", style: AppTheme.buttonTextStyle),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: Column(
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
                    "Story Adventure",
                    style: AppTheme.titleStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(width: 48),
              ],
            ),
          ),

          // Topic Selector
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: _topics.map((topic) {
                final isSelected = _selectedTopic == topic;
                return Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _selectedTopic = topic);
                      _loadStory();
                    },
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.softPurple : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.slate800, width: 2),
                      ),
                      child: Text(
                        topic,
                        style: AppTheme.bodyStyle.copyWith(
                          color: isSelected ? Colors.white : AppTheme.slate800,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          SizedBox(height: 20),

          // Story Card
          if (_currentStory != null)
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(color: AppTheme.slate800, width: 4),
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
                      ),
                      child: Column(
                        children: [
                          Text(
                            _currentStory!.storyText,
                            style: AppTheme.bodyStyle.copyWith(fontSize: 20),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 20),
                          Divider(thickness: 2, color: AppTheme.slate800.withOpacity(0.1)),
                          SizedBox(height: 20),
                          Text(
                            _currentStory!.question,
                            style: AppTheme.titleStyle.copyWith(fontSize: 24, color: AppTheme.skyBlue),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ).animate().fadeIn().slideY(begin: 0.2, end: 0),

                    SizedBox(height: 20),

                    // Hint
                    if (_showHint)
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.yellow.shade100,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.orange, width: 2),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lightbulb, color: Colors.orange),
                            SizedBox(width: 8),
                            Text(_currentStory!.hint, style: AppTheme.bodyStyle.copyWith(fontSize: 16)),
                          ],
                        ),
                      ).animate().fadeIn()
                    else
                      TextButton.icon(
                        onPressed: () => setState(() => _showHint = true),
                        icon: Icon(Icons.lightbulb_outline, color: Colors.orange),
                        label: Text("Need a hint?", style: TextStyle(color: Colors.orange, fontSize: 18)),
                      ),

                    SizedBox(height: 40),

                    // Options
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      alignment: WrapAlignment.center,
                      children: _currentStory!.options.map((opt) {
                        return BouncyButton(
                          text: opt,
                          onPressed: () => _checkAnswer(opt),
                          width: 120,
                          color: AppTheme.softPurple,
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
