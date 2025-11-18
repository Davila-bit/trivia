import 'package:html_unescape/html_unescape.dart';

class Question {
  final String question;
  final List<String> options;
  final String correctAnswer;

  Question({
    required this.question,
    required this.options,
    required this.correctAnswer,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    var unescape = HtmlUnescape();

    // Decode HTML entities and combine all answers
    List<String> options = List<String>.from(json['incorrect_answers'])
        .map((answer) => unescape.convert(answer))
        .toList();

    String correctAnswer = unescape.convert(json['correct_answer']);
    options.add(correctAnswer);
    options.shuffle();

    return Question(
      question: unescape.convert(json['question']),
      options: options,
      correctAnswer: correctAnswer,
    );
  }
}
