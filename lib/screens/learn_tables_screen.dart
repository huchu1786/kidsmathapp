import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/storage_service.dart';
import '../services/ad_service.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';

class LearnTablesScreen extends StatefulWidget {
  const LearnTablesScreen({Key? key}) : super(key: key);

  @override
  State<LearnTablesScreen> createState() => _LearnTablesScreenState();
}

class _LearnTablesScreenState extends State<LearnTablesScreen> {
  int _selectedNumber = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ads = context.read<AdService>();
      ads.loadBannerAd();
      ads.loadRewardedAd();
    });
  }

  @override
  Widget build(BuildContext context) {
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
                    "Learn Tables",
                    style: AppTheme.titleStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                Consumer<AdService>(
                  builder: (context, adService, _) {
                    if (!adService.isRewardedLoaded) return SizedBox(width: 48);
                    return IconButton(
                      icon: Icon(Icons.video_library_rounded, color: AppTheme.slate800, size: 32),
                      tooltip: 'Watch Ad for Bonus',
                      onPressed: () {
                         adService.showRewardedAd(
                            onUserEarnedReward: (reward) {
                              context.read<StorageService>().updateScore(50);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Bonus +50 Points!", style: AppTheme.buttonTextStyle), backgroundColor: Colors.green),
                              );
                            }
                          );
                      },
                    );
                  }
                ),
              ],
            ),
          ),

          // Number Selector
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16),
              itemCount: 20,
              itemBuilder: (context, index) {
                final number = index + 1;
                final isSelected = _selectedNumber == number;
                return Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedNumber = number),
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      width: 60,
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.skyBlue : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? AppTheme.slate800 : Colors.black12,
                          width: isSelected ? 3 : 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          "$number",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : AppTheme.slate800,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          SizedBox(height: 20),

          // Table View
          Expanded(
            child: Container(
              margin: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: AppTheme.slate800, width: 4),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
              ),
              child: ListView.separated(
                padding: EdgeInsets.all(24),
                itemCount: 10,
                separatorBuilder: (_, __) => Divider(color: Colors.grey.shade200),
                itemBuilder: (context, index) {
                  final multiplier = index + 1;
                  final result = _selectedNumber * multiplier;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("$_selectedNumber", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.skyBlue)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: Text("x", style: TextStyle(fontSize: 20, color: Colors.grey)),
                        ),
                        Text("$multiplier", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.softPurple)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: Text("=", style: TextStyle(fontSize: 28, color: AppTheme.slate800)),
                        ),
                        Text("$result", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.mint)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
