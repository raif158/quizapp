class QuestionModel {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswer;
  final String type;

  const QuestionModel({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
    this.type = 'multiple_choice',
  });

  factory QuestionModel.fromMap(Map<String, dynamic> data, String id) {
    return QuestionModel(
      id: id,
      question: data['question'] as String,
      options: List<String>.from(data['options'] ?? []),
      correctAnswer: data['correctAnswer'] as int,
      type: data['type'] as String? ?? 'multiple_choice',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
      'type': type,
    };
  }
}
