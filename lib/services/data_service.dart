import 'dart:math';
import '../models/story_model.dart';

class DataService {
  static final List<StoryModel> _stories = [
    StoryModel(
      id: '1',
      topic: 'Space',
      storyText: 'Buzz the astronaut saw 3 stars on the left and 4 stars on the right.',
      question: 'How many stars did he see in total?',
      answer: '7',
      options: ['6', '7', '8', '9'],
      hint: 'Count 3 and then add 4 more!',
    ),
    StoryModel(
      id: '2',
      topic: 'Space',
      storyText: 'A rocket had 10 gallons of fuel. It used 2 gallons to launch.',
      question: 'How much fuel is left?',
      answer: '8',
      options: ['7', '8', '9', '10'],
      hint: 'Take away 2 from 10.',
    ),
    StoryModel(
      id: '3',
      topic: 'Dinos',
      storyText: 'T-Rex found 5 big bones. Stegosaurus gave him 2 more.',
      question: 'How many bones does T-Rex have now?',
      answer: '7',
      options: ['5', '6', '7', '8'],
      hint: 'Add 5 and 2 together.',
    ),
    StoryModel(
      id: '4',
      topic: 'Dinos',
      storyText: 'There were 8 dino eggs. 3 of them hatched.',
      question: 'How many eggs are still waiting to hatch?',
      answer: '5',
      options: ['4', '5', '6', '3'],
      hint: 'Subtract 3 from 8.',
    ),
    StoryModel(
      id: '5',
      topic: 'Magic',
      storyText: 'The wizard had 6 magic wands. He broke 1 by mistake.',
      question: 'How many working wands does he have?',
      answer: '5',
      options: ['4', '5', '6', '7'],
      hint: 'What is 6 minus 1?',
    ),
    StoryModel(
      id: '6',
      topic: 'Magic',
      storyText: 'A fairy collected 4 blue flowers and 4 pink flowers.',
      question: 'How many flowers did she collect?',
      answer: '8',
      options: ['7', '8', '9', '10'],
      hint: 'Double 4!',
    ),
     StoryModel(
      id: '7',
      topic: 'Space',
      storyText: 'The alien has 2 eyes. His friend has 3 eyes.',
      question: 'How many eyes do they have together?',
      answer: '5',
      options: ['4', '5', '6', '3'],
      hint: '2 plus 3 equals?',
    ),
    StoryModel(
      id: '8',
      topic: 'Dinos',
      storyText: 'Baby dino ate 1 leaf. Mommy dino ate 9 leaves.',
      question: 'How many leaves did they eat in total?',
      answer: '10',
      options: ['9', '10', '11', '8'],
      hint: '1 plus 9 is...',
    ),
    StoryModel(
      id: '9',
      topic: 'Magic',
      storyText: 'The potion needs 3 drops of dew and 2 drops of rain.',
      question: 'How many drops in total?',
      answer: '5',
      options: ['4', '5', '6', '7'],
      hint: 'Add 3 and 2.',
    ),
    StoryModel(
      id: '10',
      topic: 'Space',
      storyText: 'There are 9 planets (including Pluto!). 1 disappeared.',
      question: 'How many planets are left?',
      answer: '8',
      options: ['7', '8', '9', '10'],
      hint: '9 minus 1.',
    ),
    // New Stories
    StoryModel(
      id: '11',
      topic: 'Dinos',
      storyText: 'A herd of 12 Triceratops met 5 more at the lake.',
      question: 'How many Triceratops are there now?',
      answer: '17',
      options: ['15', '16', '17', '18'],
      hint: '12 plus 5.',
    ),
    StoryModel(
      id: '12',
      topic: 'Magic',
      storyText: 'The dragon has 4 legs. How many legs do 3 dragons have?',
      question: 'Count the legs!',
      answer: '12',
      options: ['10', '11', '12', '14'],
      hint: '4 times 3 (or 4 + 4 + 4).',
    ),
    StoryModel(
      id: '13',
      topic: 'Space',
      storyText: 'Astronauts collected 20 moon rocks. They dropped 5.',
      question: 'How many rocks do they have left?',
      answer: '15',
      options: ['10', '15', '20', '25'],
      hint: '20 take away 5.',
    ),
    StoryModel(
      id: '14',
      topic: 'Dinos',
      storyText: 'Pterodactyl flies 10 miles each hour. How far in 2 hours?',
      question: 'Calculate the miles.',
      answer: '20',
      options: ['10', '20', '30', '12'],
      hint: '10 plus 10.',
    ),
    StoryModel(
      id: '15',
      topic: 'Magic',
      storyText: 'A potion needs 5 bat wings. The witch is making 3 potions.',
      question: 'How many bat wings does she need?',
      answer: '15',
      options: ['10', '12', '15', '20'],
      hint: '5 times 3.',
    ),
    StoryModel(
      id: '16',
      topic: 'Space',
      storyText: 'There are 2 teams of 6 astronauts.',
      question: 'How many astronauts in total?',
      answer: '12',
      options: ['10', '12', '14', '6'],
      hint: 'Double 6.',
    ),
    StoryModel(
      id: '17',
      topic: 'Dinos',
      storyText: '15 baby dinos are playing. 7 go to sleep.',
      question: 'How many are still playing?',
      answer: '8',
      options: ['7', '8', '9', '6'],
      hint: '15 minus 7.',
    ),
    StoryModel(
      id: '18',
      topic: 'Magic',
      storyText: 'The wizard has 24 crystals. He puts them in packs of 6.',
      question: 'How many packs did he make?',
      answer: '4',
      options: ['3', '4', '5', '6'],
      hint: 'How many 6s fit in 24?',
    ),
    StoryModel(
      id: '19',
      topic: 'Space',
      storyText: 'The rocket countdown started at 20. It stopped at 12.',
      question: 'How many seconds passed?',
      answer: '8',
      options: ['6', '8', '10', '12'],
      hint: 'Difference between 20 and 12.',
    ),
    StoryModel(
      id: '20',
      topic: 'Dinos',
      storyText: 'T-Rex ate 2 steaks every day for a week (7 days).',
      question: 'How many steaks did he eat?',
      answer: '14',
      options: ['10', '12', '14', '16'],
      hint: '2 times 7.',
    ),
  ];

  static List<StoryModel> getStoriesByTopic(String topic) {
    return _stories.where((s) => s.topic == topic).toList();
  }

  static StoryModel getRandomStory(String topic) {
    if (topic == 'Space' || topic == 'Dinos' || topic == 'Magic') {
      // Use generator for infinite stories
      return _StoryGenerator.generate(topic);
    }
    // Fallback if needed (though generator covers all)
    final stories = getStoriesByTopic(topic);
    if (stories.isEmpty) return _stories.first;
    return stories[Random().nextInt(stories.length)];
  }

  static Map<String, dynamic> generateMathProblem() {
    final random = Random();
    final isAddition = random.nextBool();
    int a = random.nextInt(10) + 1; // 1-10
    int b = random.nextInt(10) + 1; // 1-10
    
    // Ensure subtraction doesn't result in negative
    if (!isAddition && a < b) {
      final temp = a;
      a = b;
      b = temp;
    }

    final answer = isAddition ? a + b : a - b;
    final operator = isAddition ? '+' : '-';

    return {
      'question': '$a $operator $b = ?',
      'answer': answer,
    };
  }
}

class _StoryGenerator {
  static final Random _random = Random();
  
  static final List<String> _names = ['Buzz', 'Rex', 'Luna', 'Zog', 'Pip', 'Mia', 'Leo', 'Toby', 'Nova', 'Sky'];
  
  static final Map<String, List<String>> _objects = {
    'Space': ['stars', 'planets', 'moon rocks', 'aliens', 'rockets', 'comets'],
    'Dinos': ['eggs', 'bones', 'leaves', 'footprints', 'ferns', 'rocks'],
    'Magic': ['wands', 'potions', 'crystals', 'scrolls', 'hats', 'feathers'],
  };

  static StoryModel generate(String topic) {
    List<String> topicObjects = _objects[topic] ?? ['items'];
    String object = topicObjects[_random.nextInt(topicObjects.length)];
    String name = _names[_random.nextInt(_names.length)];
    
    int type = _random.nextInt(3); // 0: Add, 1: Sub, 2: Mult
    
    int a, b;
    String text, question, hint;
    int ans;

    if (type == 0) { // Addition
      a = _random.nextInt(10) + 1;
      b = _random.nextInt(10) + 1;
      ans = a + b;
      text = "$name found $a $object today. Yesterday, $name found $b $object.";
      question = "How many $object in total?";
      hint = "Add $a and $b.";
    } else if (type == 1) { // Subtraction
      a = _random.nextInt(10) + 5;
      b = _random.nextInt(5) + 1;
      ans = a - b;
      text = "$name had $a $object. $b $object disappeared.";
      question = "How many $object are left?";
      hint = "Subtract $b from $a.";
    } else { // Multiplication
      a = _random.nextInt(5) + 2;
      b = _random.nextInt(4) + 2;
      ans = a * b;
      text = "$name has $a boxes. Each box has $b $object.";
      question = "How many $object altogether?";
      hint = "Multiply $a by $b.";
    }

    // Generate options
    Set<String> options = {ans.toString()};
    while (options.length < 4) {
      options.add((ans + _random.nextInt(10) - 5).abs().toString());
    }
    List<String> optionsList = options.toList()..shuffle();

    return StoryModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      topic: topic,
      storyText: text,
      question: question,
      answer: ans.toString(),
      options: optionsList,
      hint: hint,
    );
  }
}
