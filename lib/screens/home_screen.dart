import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../services/storage_service.dart';
import '../services/audio_service.dart';
import '../services/ad_service.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';
import 'counting_fun_screen.dart';
import 'math_practice_screen.dart';
import 'memory_match_screen.dart';
import 'story_adventure_screen.dart';
import 'learn_tables_screen.dart';
import 'tic_tac_toe_screen.dart';
import 'snake_game_screen.dart';
import 'whack_a_mole_screen.dart';
import 'timed_math_screen.dart';
import 'color_guess_screen.dart';
import 'reaction_time_screen.dart';
import 'word_scramble_screen.dart';
import 'fun_quiz_screen.dart';
import 'jokes_facts_screen.dart';
import 'exit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ─── Game data ─────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _mathGames = [
    {
      'title': 'Counting Fun', 'emoji': '🧸',
      'desc': 'Count & learn numbers',
      'gradient': [Color(0xFF4DC9F6), Color(0xFF0099D6)],
    },
    {
      'title': 'Math Practice', 'emoji': '🧮',
      'desc': 'Add, subtract & more',
      'gradient': [Color(0xFF57D163), Color(0xFF1E8A2A)],
    },
    {
      'title': 'Timed Math', 'emoji': '⏱️',
      'desc': '60-second math blitz',
      'gradient': [Color(0xFFFFD93D), Color(0xFFE09000)],
    },
    {
      'title': 'Learn Tables', 'emoji': '✖️',
      'desc': 'Master multiplication',
      'gradient': [Color(0xFFFF9F43), Color(0xFFCC5500)],
    },
  ];

  final List<Map<String, dynamic>> _funGames = [
    {
      'title': 'Tic-Tac-Toe', 'emoji': '✖️⭕',
      'desc': 'Beat the computer!',
      'gradient': [Color(0xFFFF6B9D), Color(0xFFCC0055)],
    },
    {
      'title': 'Snake', 'emoji': '🐍',
      'desc': 'Eat, grow & survive!',
      'gradient': [Color(0xFF57D163), Color(0xFF1A7A28)],
    },
    {
      'title': 'Whack-a-Mole', 'emoji': '🐹',
      'desc': 'Tap the moles fast!',
      'gradient': [Color(0xFFFFD93D), Color(0xFFBB8800)],
    },
    {
      'title': 'Memory Match', 'emoji': '🃏',
      'desc': 'Find matching pairs',
      'gradient': [Color(0xFFC44DFF), Color(0xFF8800CC)],
    },
    {
      'title': 'Color Guess', 'emoji': '🎨',
      'desc': 'Name the color!',
      'gradient': [Color(0xFF4DC9F6), Color(0xFF005F99)],
    },
    {
      'title': 'Reaction Time', 'emoji': '⚡',
      'desc': 'Test your speed!',
      'gradient': [Color(0xFFFF9F43), Color(0xFFBB4400)],
    },
  ];

  final List<Map<String, dynamic>> _learnFun = [
    {
      'title': 'Story Adventure', 'emoji': '📖',
      'desc': 'Fun learning stories',
      'gradient': [Color(0xFF57D163), Color(0xFF0D6620)],
    },
    {
      'title': 'Word Scramble', 'emoji': '🔡',
      'desc': 'Unscramble words!',
      'gradient': [Color(0xFFFF6B9D), Color(0xFF990044)],
    },
    {
      'title': 'Fun Quiz', 'emoji': '🧠',
      'desc': 'Animals, Space & more',
      'gradient': [Color(0xFF4DC9F6), Color(0xFF004488)],
    },
    {
      'title': 'Jokes & Facts', 'emoji': '😄',
      'desc': 'Laugh & learn!',
      'gradient': [Color(0xFFFFD93D), Color(0xFFCC7700)],
    },
  ];

  void _navigate(BuildContext ctx, String title) {
    Widget? screen;
    switch (title) {
      case 'Counting Fun':   screen = const CountingFunScreen(); break;
      case 'Math Practice':  screen = const MathPracticeScreen(); break;
      case 'Timed Math':     screen = const TimedMathScreen(); break;
      case 'Learn Tables':   screen = const LearnTablesScreen(); break;
      case 'Tic-Tac-Toe':   screen = const TicTacToeScreen(); break;
      case 'Snake':          screen = const SnakeGameScreen(); break;
      case 'Whack-a-Mole':  screen = const WhackAMoleScreen(); break;
      case 'Memory Match':   screen = const MemoryMatchScreen(); break;
      case 'Color Guess':    screen = const ColorGuessScreen(); break;
      case 'Reaction Time':  screen = const ReactionTimeScreen(); break;
      case 'Story Adventure':screen = const StoryAdventureScreen(); break;
      case 'Word Scramble':  screen = const WordScrambleScreen(); break;
      case 'Fun Quiz':       screen = const FunQuizScreen(); break;
      case 'Jokes & Facts':  screen = const JokesFactsScreen(); break;
    }
    if (screen != null) {
      Navigator.push(ctx, PageRouteBuilder(
        pageBuilder: (_, __, ___) => screen!,
        transitionsBuilder: (_, anim, __, child) =>
            SlideTransition(position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)), child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<StorageService>().profile;
    final audioService = context.watch<AudioService>();

    return WillPopScope(
      onWillPop: () async {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const ExitScreen()));
        return false;
      },
      child: BackgroundWrapper(
        child: Column(
          children: [
            // ── Premium Header ────────────────────────────────────────────
            SafeArea(
              bottom: false,
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: AppTheme.glassCard(radius: 22),
                child: Row(
                  children: [
                    // Avatar
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4DC9F6), Color(0xFFC44DFF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(color: const Color(0xFF4DC9F6).withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          profile?.avatar ?? '🦁',
                          style: const TextStyle(fontSize: 28),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile?.name ?? 'Guest',
                            style: AppTheme.titleStyle.copyWith(fontSize: 20),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFD93D), Color(0xFFFF9F43)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(color: const Color(0xFFFFD93D).withOpacity(0.4), blurRadius: 8),
                              ],
                            ),
                            child: Text(
                              '⭐ Score: ${profile?.totalScore ?? 0}',
                              style: AppTheme.bodyStyle.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: const Color(0xFF7A4000),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Sound toggle
                    GestureDetector(
                      onTap: () => context.read<AudioService>().toggleMute(),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)],
                        ),
                        child: Icon(
                          audioService.isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                          color: AppTheme.slate800,
                          size: 22,
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Exit
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExitScreen())),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFFFF6B9D), Color(0xFFFF3366)]),
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: const Color(0xFFFF6B9D).withOpacity(0.4), blurRadius: 10)],
                        ),
                        child: const Icon(Icons.exit_to_app_rounded, color: Colors.white, size: 22),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Gradient Tab Bar ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, 4)),
                  ],
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4DC9F6), Color(0xFF0099CC)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: const Color(0xFF4DC9F6).withOpacity(0.45), blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  indicatorPadding: const EdgeInsets.all(4),
                  labelStyle: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                  unselectedLabelStyle: AppTheme.bodyStyle.copyWith(fontSize: 14),
                  labelColor: Colors.white,
                  unselectedLabelColor: AppTheme.slate800.withOpacity(0.7),
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: '🧮 Math'),
                    Tab(text: '🎮 Games'),
                    Tab(text: '📚 Learn'),
                  ],
                ),
              ),
            ),

            // ── Game Grid ─────────────────────────────────────────────────
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildGrid(_mathGames, context),
                  _buildGrid(_funGames, context),
                  _buildGrid(_learnFun, context),
                ],
              ),
            ),

            // ── Banner Ad ─────────────────────────────────────────────────
            Consumer<AdService>(
              builder: (context, adService, child) {
                if (adService.isBannerLoaded && adService.bannerAd != null) {
                  return Container(
                    width: adService.bannerAd!.size.width.toDouble(),
                    height: adService.bannerAd!.size.height.toDouble(),
                    child: AdWidget(ad: adService.bannerAd!),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(List<Map<String, dynamic>> items, BuildContext ctx) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.05,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        final grad = item['gradient'] as List<Color>;
        return GestureDetector(
          onTap: () => _navigate(ctx, item['title']),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: grad,
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: grad.first.withOpacity(0.5),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                  spreadRadius: 1,
                ),
                BoxShadow(
                  color: Colors.white.withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(-2, -2),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Shine overlay
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(28),
                        topRight: Radius.circular(28),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withOpacity(0.2),
                          Colors.white.withOpacity(0),
                        ],
                      ),
                    ),
                  ),
                ),

                // Content
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          item['emoji'],
                          style: const TextStyle(fontSize: 36),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item['title'],
                      textAlign: TextAlign.center,
                      style: AppTheme.bodyStyle.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.white,
                        shadows: [Shadow(color: Colors.black.withOpacity(0.3), offset: const Offset(0, 2), blurRadius: 4)],
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item['desc'],
                      textAlign: TextAlign.center,
                      style: AppTheme.bodyStyle.copyWith(
                        fontSize: 11,
                        color: Colors.white.withOpacity(0.82),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
              .animate(delay: (i * 70).ms)
              .scale(duration: 350.ms, curve: Curves.easeOutBack)
              .fadeIn(duration: 350.ms)
              .shimmer(duration: 2.seconds, delay: 3.seconds, color: Colors.white.withOpacity(0.5)) // Added shimmer
              .animate(onPlay: (c) => c.repeat(reverse: true)) // Continuous floating
              .moveY(begin: -2, end: 2, duration: 2.seconds, curve: Curves.easeInOut),
        );
      },
    );
  }
}
