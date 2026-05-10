import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../theme.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/bouncy_button.dart';

class FunQuizScreen extends StatefulWidget {
  const FunQuizScreen({Key? key}) : super(key: key);

  @override
  State<FunQuizScreen> createState() => _FunQuizScreenState();
}

class _FunQuizScreenState extends State<FunQuizScreen> {
  late ConfettiController _confetti;

  static const Map<String, List<Map<String, dynamic>>> _quizData = {
    'Animals 🐾': [
      {'q': 'Which animal is the fastest on land?', 'opts': ['Cheetah', 'Lion', 'Horse', 'Leopard'], 'ans': 0},
      {'q': 'How many legs does a spider have?', 'opts': ['6', '8', '10', '4'], 'ans': 1},
      {'q': 'What do you call a baby kangaroo?', 'opts': ['Cub', 'Pup', 'Joey', 'Lamb'], 'ans': 2},
      {'q': 'Which is the largest land animal?', 'opts': ['Giraffe', 'Elephant', 'Rhino', 'Hippo'], 'ans': 1},
      {'q': 'What does a caterpillar turn into?', 'opts': ['Moth', 'Butterfly', 'Either', 'Dragonfly'], 'ans': 2},
    ],
    'Space 🚀': [
      {'q': 'Which planet is closest to the Sun?', 'opts': ['Venus', 'Earth', 'Mercury', 'Mars'], 'ans': 2},
      {'q': 'How many planets are in our solar system?', 'opts': ['7', '8', '9', '10'], 'ans': 1},
      {'q': 'What is the name of Earth\'s moon?', 'opts': ['Phobos', 'Titan', 'Luna', 'Io'], 'ans': 2},
      {'q': 'Which is the largest planet?', 'opts': ['Saturn', 'Jupiter', 'Uranus', 'Neptune'], 'ans': 1},
      {'q': 'What is a shooting star really?', 'opts': ['A star', 'A meteor', 'A comet', 'An asteroid'], 'ans': 1},
    ],
    'Science 🔬': [
      {'q': 'What gas do plants absorb?', 'opts': ['Oxygen', 'Nitrogen', 'Carbon Dioxide', 'Helium'], 'ans': 2},
      {'q': 'How many bones are in the human body?', 'opts': ['186', '206', '226', '166'], 'ans': 1},
      {'q': 'What is H2O?', 'opts': ['Salt', 'Sugar', 'Water', 'Air'], 'ans': 2},
      {'q': 'Which organ pumps blood?', 'opts': ['Brain', 'Liver', 'Lungs', 'Heart'], 'ans': 3},
      {'q': 'What color is the sky on a clear day?', 'opts': ['Green', 'Red', 'Blue', 'White'], 'ans': 2},
    ],
    'Geography 🌍': [
      {'q': 'What is the largest ocean?', 'opts': ['Atlantic', 'Indian', 'Pacific', 'Arctic'], 'ans': 2},
      {'q': 'Which country has the most people?', 'opts': ['USA', 'India', 'China', 'Brazil'], 'ans': 2},
      {'q': 'What is the tallest mountain?', 'opts': ['K2', 'Everest', 'Kilimanjaro', 'Alps'], 'ans': 1},
      {'q': 'Which continent is Egypt in?', 'opts': ['Asia', 'Europe', 'Africa', 'Australia'], 'ans': 2},
      {'q': 'What is the capital of France?', 'opts': ['Rome', 'Madrid', 'Berlin', 'Paris'], 'ans': 3},
    ],
    'Mixed 🌈': [
      {'q': 'How many colors are in a rainbow?', 'opts': ['5', '6', '7', '8'], 'ans': 2},
      {'q': 'What is the largest fruit?', 'opts': ['Watermelon', 'Pumpkin', 'Jackfruit', 'Durian'], 'ans': 2},
      {'q': 'Which instrument has 88 keys?', 'opts': ['Guitar', 'Violin', 'Piano', 'Flute'], 'ans': 2},
      {'q': 'How many sides does a hexagon have?', 'opts': ['5', '6', '7', '8'], 'ans': 1},
      {'q': 'What is the hottest planet?', 'opts': ['Mercury', 'Venus', 'Mars', 'Jupiter'], 'ans': 1},
    ],
  };

  String? _selectedCategory;
  List<Map<String, dynamic>> _questions = [];
  int _currentQ = 0;
  int _score = 0;
  bool _answered = false;
  int? _selectedAnswer;
  bool _done = false;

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

  void _startQuiz(String category) {
    setState(() {
      _selectedCategory = category;
      _questions = List.from(_quizData[category]!)..shuffle(Random());
      _currentQ = 0;
      _score = 0;
      _answered = false;
      _selectedAnswer = null;
      _done = false;
    });
  }

  void _answer(int index) {
    if (_answered) return;
    final correct = index == _questions[_currentQ]['ans'];
    setState(() {
      _answered = true;
      _selectedAnswer = index;
      if (correct) {
        _score++;
        _confetti.play();
      }
    });
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      if (_currentQ + 1 >= _questions.length) {
        setState(() => _done = true);
      } else {
        setState(() {
          _currentQ++;
          _answered = false;
          _selectedAnswer = null;
        });
      }
    });
  }

  void _reset() {
    setState(() {
      _selectedCategory = null;
      _done = false;
    });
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
                        onPressed: () {
                          if (_selectedCategory != null) {
                            setState(() => _selectedCategory = null);
                          } else {
                            Navigator.pop(context);
                          }
                        },
                      ),
                      Expanded(
                        child: Text('🧠 Fun Quiz', style: AppTheme.titleStyle, textAlign: TextAlign.center),
                      ),
                    ],
                  ),
                ),

                if (_selectedCategory == null) ...[
                  // Category picker
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(
                          'Choose a Category!',
                          style: AppTheme.titleStyle.copyWith(fontSize: 22),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ..._quizData.keys.map((cat) {
                          final colors = [AppTheme.skyBlue, AppTheme.mint, AppTheme.softPurple, AppTheme.lemonYellow, Colors.orangeAccent.shade100];
                          final idx = _quizData.keys.toList().indexOf(cat);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: GestureDetector(
                              onTap: () => _startQuiz(cat),
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: colors[idx % colors.length],
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(color: AppTheme.slate800, width: 3),
                                  boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
                                ),
                                child: Row(
                                  children: [
                                    Text(cat, style: AppTheme.titleStyle.copyWith(fontSize: 20)),
                                    const Spacer(),
                                    const Icon(Icons.arrow_forward_ios_rounded),
                                  ],
                                ),
                              ),
                            ).animate().slideX(begin: -0.2, end: 0, duration: 300.ms, delay: (idx * 80).ms),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ] else if (_done) ...[
                  // Results
                  Expanded(
                    child: Center(
                      child: Container(
                        margin: const EdgeInsets.all(24),
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: AppTheme.slate800, width: 4),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _score >= 4 ? '🌟' : _score >= 2 ? '👍' : '📚',
                              style: const TextStyle(fontSize: 64),
                            ),
                            Text(
                              _score >= 4 ? 'Amazing!' : _score >= 2 ? 'Good Job!' : 'Keep Learning!',
                              style: AppTheme.titleStyle,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '$_score / ${_questions.length} correct',
                              style: AppTheme.titleStyle.copyWith(fontSize: 26, color: Colors.deepPurple),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                BouncyButton(
                                  text: 'Again',
                                  onPressed: () => _startQuiz(_selectedCategory!),
                                  color: AppTheme.skyBlue,
                                  width: 110,
                                  height: 50,
                                ),
                                const SizedBox(width: 12),
                                BouncyButton(
                                  text: 'Menu',
                                  onPressed: _reset,
                                  color: AppTheme.lemonYellow,
                                  width: 110,
                                  height: 50,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  // Quiz in progress
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        // Progress
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Question ${_currentQ + 1}/${_questions.length}', style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
                            Text('Score: $_score', style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: (_currentQ + 1) / _questions.length,
                            minHeight: 8,
                            backgroundColor: Colors.black12,
                            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.skyBlue),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Question
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppTheme.slate800, width: 3),
                        boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 10)],
                      ),
                      child: Text(
                        _questions[_currentQ]['q'],
                        style: AppTheme.bodyStyle.copyWith(fontSize: 20),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ).animate().scale(duration: 300.ms, curve: Curves.easeOut),

                  const SizedBox(height: 20),

                  // Options
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 2.4,
                        ),
                        itemCount: (_questions[_currentQ]['opts'] as List).length,
                        itemBuilder: (ctx, i) {
                          final opts = _questions[_currentQ]['opts'] as List;
                          final correctIndex = _questions[_currentQ]['ans'];
                          Color bg = Colors.white.withOpacity(0.9);
                          Color borderCol = AppTheme.slate800.withOpacity(0.2);
                          if (_answered) {
                            if (i == correctIndex) {
                              bg = Colors.green.shade100;
                              borderCol = Colors.green;
                            } else if (i == _selectedAnswer) {
                              bg = Colors.red.shade100;
                              borderCol = Colors.red;
                            }
                          }
                          return GestureDetector(
                            onTap: () => _answer(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: borderCol, width: 2),
                                boxShadow: [const BoxShadow(color: Colors.black12, blurRadius: 6)],
                              ),
                              child: Center(
                                child: Text(
                                  opts[i],
                                  style: AppTheme.bodyStyle.copyWith(fontSize: 16),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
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
}
