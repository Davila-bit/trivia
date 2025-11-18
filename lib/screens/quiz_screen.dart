import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/api_service.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Question> _questions = [];
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _loading = true;
  bool _answered = false;
  String _selectedAnswer = "";
  String _feedbackText = "";

  // Catppuccin Mocha colors
  static const Color crust = Color(0xFF11111b);
  static const Color base = Color(0xFF1e1e2e);
  static const Color mantle = Color(0xFF181825);
  static const Color surface0 = Color(0xFF313244);
  static const Color surface1 = Color(0xFF45475a);
  static const Color text = Color(0xFFcdd6f4);
  static const Color subtext = Color(0xFFbac2de);
  static const Color green = Color(0xFFa6e3a1);
  static const Color red = Color(0xFFf38ba8);
  static const Color mauve = Color(0xFFcba6f7);
  static const Color blue = Color(0xFF89b4fa);
  static const Color lavender = Color(0xFFb4befe);
  static const Color peach = Color(0xFFfab387);

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final questions = await ApiService.fetchQuestions();
      setState(() {
        _questions = questions;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load questions. Please try again.'),
            backgroundColor: red,
          ),
        );
      }
    }
  }

  void _submitAnswer(String selectedAnswer) {
    setState(() {
      _answered = true;
      _selectedAnswer = selectedAnswer;
      final correctAnswer = _questions[_currentQuestionIndex].correctAnswer;
      if (selectedAnswer == correctAnswer) {
        _score++;
        _feedbackText = "Correct! The answer is $correctAnswer.";
      } else {
        _feedbackText = "Incorrect. The correct answer is $correctAnswer.";
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      _answered = false;
      _selectedAnswer = "";
      _feedbackText = "";
      _currentQuestionIndex++;
    });
  }

  Widget _buildOptionButton(String option) {
    Color buttonColor;
    if (_answered) {
      if (option == _questions[_currentQuestionIndex].correctAnswer) {
        buttonColor = green;
      } else if (option == _selectedAnswer) {
        buttonColor = red;
      } else {
        buttonColor = surface1;
      }
    } else {
      buttonColor = surface0;
    }

    return Container(
      margin: EdgeInsets.symmetric(vertical: 6),
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _answered ? null : () => _submitAnswer(option),
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          foregroundColor: text,
          padding: EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Text(
          option,
          style: TextStyle(fontSize: 16),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: base,
        body: Center(
          child: CircularProgressIndicator(color: mauve),
        ),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        backgroundColor: base,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: red),
              SizedBox(height: 16),
              Text(
                'Failed to load questions',
                style: TextStyle(color: text, fontSize: 20),
              ),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _loading = true;
                  });
                  _loadQuestions();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: mauve,
                  foregroundColor: crust,
                ),
                child: Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_currentQuestionIndex >= _questions.length) {
      return Scaffold(
        backgroundColor: base,
        body: Center(
          child: Container(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.emoji_events, size: 80, color: peach),
                SizedBox(height: 24),
                Text(
                  'Quiz Complete!',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: text,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Your Score',
                  style: TextStyle(fontSize: 20, color: subtext),
                ),
                SizedBox(height: 8),
                Text(
                  '$_score / ${_questions.length}',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: _score >= _questions.length * 0.7 ? green : _score >= _questions.length * 0.4 ? peach : red,
                  ),
                ),
                SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _currentQuestionIndex = 0;
                      _score = 0;
                      _answered = false;
                      _selectedAnswer = "";
                      _feedbackText = "";
                      _loading = true;
                    });
                    _loadQuestions();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mauve,
                    foregroundColor: crust,
                    padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  ),
                  child: Text('Play Again', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = _questions[_currentQuestionIndex];

    return Scaffold(
      backgroundColor: base,
      appBar: AppBar(
        backgroundColor: mantle,
        elevation: 0,
        title: Text(
          'Gaming Trivia',
          style: TextStyle(color: text, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress bar
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: (_currentQuestionIndex + 1) / _questions.length,
                        backgroundColor: surface0,
                        valueColor: AlwaysStoppedAnimation<Color>(lavender),
                        minHeight: 8,
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    '${_currentQuestionIndex + 1}/${_questions.length}',
                    style: TextStyle(
                      color: subtext,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),

              // Score
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: surface0,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.star, color: peach, size: 24),
                    SizedBox(width: 8),
                    Text(
                      'Score: $_score',
                      style: TextStyle(
                        color: text,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24),

              // Question
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: mantle,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  question.question,
                  style: TextStyle(
                    fontSize: 20,
                    color: text,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 24),

              // Options
              ...question.options.map((option) => _buildOptionButton(option)),

              SizedBox(height: 16),

              // Feedback
              if (_answered)
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _selectedAnswer == _questions[_currentQuestionIndex].correctAnswer
                        ? green.withValues(alpha: 0.2)
                        : red.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedAnswer == _questions[_currentQuestionIndex].correctAnswer
                          ? green
                          : red,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _selectedAnswer == _questions[_currentQuestionIndex].correctAnswer
                            ? Icons.check_circle
                            : Icons.cancel,
                        color: _selectedAnswer == _questions[_currentQuestionIndex].correctAnswer
                            ? green
                            : red,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _feedbackText,
                          style: TextStyle(
                            color: text,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              Spacer(),

              // Next button
              if (_answered)
                ElevatedButton(
                  onPressed: _nextQuestion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: crust,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Next Question',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
