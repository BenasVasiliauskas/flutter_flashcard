class Question {
  final String id;
  final String text;
  final List<String> options;
  final List<String> answers;
  final String explanation;

  Question({
    required this.id,
    required this.text,
    required this.options,
    required this.answers,
    required this.explanation,
  });
}

enum AnswerStatus { correct, wrong, unanswered }
