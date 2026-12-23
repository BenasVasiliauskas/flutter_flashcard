class QuestionModel {
  final String question;
  final List<String> answers;

  QuestionModel({required this.question, required this.answers});
  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      question: json['question'] as String,
      answers: List<String>.from(json['answers']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'question': question, 'answers': answers};
  }
}
