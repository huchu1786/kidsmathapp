class StoryModel {
  final String id;
  final String topic;
  final String storyText;
  final String question;
  final String answer;
  final List<String> options;
  final String hint;

  StoryModel({
    required this.id,
    required this.topic,
    required this.storyText,
    required this.question,
    required this.answer,
    required this.options,
    required this.hint,
  });
}
