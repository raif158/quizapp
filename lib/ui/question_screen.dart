import 'package:flutter/material.dart';
import 'package:quizapp/ui/result_screen.dart';
import '../model/question_model.dart';
import '../repo/questionrepo.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int currentIndex = 0;
  int score = 0;
  List<QuestionModel> questionList = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddQuestionScreen()),
          );
        },
        child: Icon(Icons.add),
      ),
      body: StreamBuilder<List<QuestionModel>>(
        stream: QuestionFireBaseProvider().getQuestionList(),
        builder: (context, snapshot) {
          print("StreamBuilder state: ${snapshot.connectionState}");
          print("StreamBuilder hasData: ${snapshot.hasData}");
          print("StreamBuilder hasError: ${snapshot.hasError}");

          if (snapshot.hasError) {
            print("Error in StreamBuilder: ${snapshot.error}");
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text(
                    "Error loading questions",
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(snapshot.error.toString(), textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(() {}),
                    child: const Text("Retry"),
                  ),
                ],
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text("Loading questions..."),
                ],
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.question_mark, size: 64, color: Colors.blue),
                  const SizedBox(height: 16),
                  const Text(
                    "No questions available",
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  const Text("Tap + to add questions"),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(() {}),
                    child: const Text("Retry"),
                  ),
                ],
              ),
            );
          }

          questionList = snapshot.data!;
          print("Loaded ${questionList.length} questions");

          if (currentIndex >= questionList.length) {
            return ResultScreen(score: score, total: questionList.length);
          }

          final question = questionList[currentIndex];
          print("Current question: ${question.question}");
          print("Current options: ${question.options}");

          return _buildQuestionWidget(question);
        },
      ),
    );
  }

  Widget _buildQuestionWidget(QuestionModel question) {
    switch (question.type) {
      case 'multiple_choice':
        return _buildMultipleChoiceQuestion(question);
      case 'fill_blank':
        return _buildFillBlankQuestion(question);
      case 'true_false':
        return _buildTrueFalseQuestion(question);
      default:
        return _buildMultipleChoiceQuestion(question);
    }
  }

  Widget _buildMultipleChoiceQuestion(QuestionModel question) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Question ${currentIndex + 1}/${questionList.length}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question.question,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              "Select your answer:",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: question.options.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      title: Text(
                        question.options[index],
                        style: const TextStyle(fontSize: 16),
                      ),
                      leading: Radio<int>(
                        value: index,
                        groupValue: null,
                        onChanged: (value) {
                          _checkAnswer(question, index);
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFillBlankQuestion(QuestionModel question) {
    TextEditingController answerController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: Text("Question ${currentIndex + 1}/${questionList.length}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question.question,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: answerController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Your answer',
                hintText: 'Type your answer here',
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  _checkFillBlankAnswer(question, answerController.text);
                },
                child: Text('Submit Answer'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrueFalseQuestion(QuestionModel question) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Question ${currentIndex + 1}/${questionList.length}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question.question,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              "Select True or False:",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Column(
                children: [
                  Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      title: Text('True'),
                      leading: Radio<int>(
                        value: 0,
                        groupValue: null,
                        onChanged: (value) {
                          _checkAnswer(question, 0);
                        },
                      ),
                    ),
                  ),
                  Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      title: Text('False'),
                      leading: Radio<int>(
                        value: 1,
                        groupValue: null,
                        onChanged: (value) {
                          _checkAnswer(question, 1);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _checkAnswer(QuestionModel question, int selectedIndex) {
    if (selectedIndex == question.correctAnswer) {
      score++;
      print("Correct! Score: $score");
    } else {
      print("Wrong! Correct answer is: ${question.correctAnswer}");
    }
    setState(() {
      currentIndex++;
    });
  }

  void _checkFillBlankAnswer(QuestionModel question, String answer) {
    if (answer.trim().toLowerCase() == question.options[0].toLowerCase()) {
      score++;
      print("Correct! Score: $score");
    } else {
      print("Wrong! Correct answer is: ${question.options[0]}");
    }
    setState(() {
      currentIndex++;
    });
  }
}

class AddQuestionScreen extends StatefulWidget {
  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final _formKey = GlobalKey<FormState>();
  String _questionType = 'multiple_choice';
  final TextEditingController _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
  ];
  final TextEditingController _correctAnswerController =
      TextEditingController();
  final TextEditingController _fillBlankAnswerController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Question')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                value: _questionType,
                items: [
                  DropdownMenuItem(
                    value: 'multiple_choice',
                    child: Text('Multiple Choice'),
                  ),
                  DropdownMenuItem(
                    value: 'fill_blank',
                    child: Text('Fill in the Blank'),
                  ),
                  DropdownMenuItem(
                    value: 'true_false',
                    child: Text('True/False'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _questionType = value!;
                  });
                },
                decoration: InputDecoration(labelText: 'Question Type'),
              ),
              SizedBox(height: 20),
              TextFormField(
                controller: _questionController,
                decoration: InputDecoration(labelText: 'Question'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a question';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              if (_questionType == 'multiple_choice')
                ..._buildMultipleChoiceFields(),
              if (_questionType == 'fill_blank') ..._buildFillBlankFields(),
              if (_questionType == 'true_false') ..._buildTrueFalseFields(),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _addQuestion,
                child: Text('Add Question'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMultipleChoiceFields() {
    return [
      Text('Options:', style: TextStyle(fontWeight: FontWeight.bold)),
      SizedBox(height: 10),
      ...List.generate(_optionControllers.length, (index) {
        return Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _optionControllers[index],
                decoration: InputDecoration(labelText: 'Option ${index + 1}'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter option ${index + 1}';
                  }
                  return null;
                },
              ),
            ),
            if (index >= 2)
              IconButton(
                icon: Icon(Icons.remove),
                onPressed: () {
                  setState(() {
                    _optionControllers.removeAt(index);
                  });
                },
              ),
          ],
        );
      }),
      ElevatedButton(
        onPressed: () {
          setState(() {
            _optionControllers.add(TextEditingController());
          });
        },
        child: Text('Add Option'),
      ),
      SizedBox(height: 20),
      TextFormField(
        controller: _correctAnswerController,
        decoration: InputDecoration(
          labelText: 'Correct Answer Index (0-based)',
          hintText: '0, 1, 2, etc.',
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter correct answer index';
          }
          final intValue = int.tryParse(value);
          if (intValue == null ||
              intValue < 0 ||
              intValue >= _optionControllers.length) {
            return 'Enter valid index between 0 and ${_optionControllers.length - 1}';
          }
          return null;
        },
      ),
    ];
  }

  List<Widget> _buildFillBlankFields() {
    return [
      TextFormField(
        controller: _fillBlankAnswerController,
        decoration: InputDecoration(labelText: 'Correct Answer'),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter the correct answer';
          }
          return null;
        },
      ),
    ];
  }

  List<Widget> _buildTrueFalseFields() {
    return [
      Text('Correct Answer:', style: TextStyle(fontWeight: FontWeight.bold)),
      RadioListTile<int>(
        title: Text('True'),
        value: 0,
        groupValue: _correctAnswerController.text.isEmpty
            ? null
            : int.tryParse(_correctAnswerController.text),
        onChanged: (value) {
          setState(() {
            _correctAnswerController.text = value.toString();
          });
        },
      ),
      RadioListTile<int>(
        title: Text('False'),
        value: 1,
        groupValue: _correctAnswerController.text.isEmpty
            ? null
            : int.tryParse(_correctAnswerController.text),
        onChanged: (value) {
          setState(() {
            _correctAnswerController.text = value.toString();
          });
        },
      ),
    ];
  }

  void _addQuestion() {
    if (_formKey.currentState!.validate()) {
      final question = QuestionModel(
        id: '',
        question: _questionController.text,
        options: _getOptions(),
        correctAnswer: _getCorrectAnswer(),
        type: _questionType,
      );

      QuestionFireBaseProvider().addQuestion(question).then((_) {
        Navigator.pop(context);
      });
    }
  }

  List<String> _getOptions() {
    switch (_questionType) {
      case 'multiple_choice':
        return _optionControllers.map((controller) => controller.text).toList();
      case 'fill_blank':
        return [_fillBlankAnswerController.text];
      case 'true_false':
        return ['True', 'False'];
      default:
        return [];
    }
  }

  int _getCorrectAnswer() {
    switch (_questionType) {
      case 'multiple_choice':
        return int.parse(_correctAnswerController.text);
      case 'fill_blank':
        return 0;
      case 'true_false':
        return int.parse(_correctAnswerController.text);
      default:
        return 0;
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    _correctAnswerController.dispose();
    _fillBlankAnswerController.dispose();
    super.dispose();
  }
}
