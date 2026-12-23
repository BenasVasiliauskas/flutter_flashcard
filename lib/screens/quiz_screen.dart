import 'dart:math';
import 'package:flutter/material.dart';
import 'package:qa_viewer/questions.dart';
import '../services/question_loader.dart';
import 'browse_screen.dart';

class QuizScreen extends StatefulWidget {
  final String title;
  final String questionsPath;

  const QuizScreen({
    super.key,
    required this.title,
    required this.questionsPath,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Question> questions = [];
  Question? current;
  final Map<String, AnswerStatus> questionStatus = {};

  final Set<String> selected = {};
  final List<Question> wrongQuestionPool = [];
  final Set<String> wrongQuestionIds = {};

  bool submitted = false;
  bool? lastAnswerCorrect;
  bool loaded = false;
  int correctAnswers = 0;
  int wrongAnswers = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      print('QUIZ SCREEN PATH: ${widget.questionsPath}');

      questions = await QuestionLoader.load(widget.questionsPath);

      for (var q in questions) {
        questionStatus[q.id] = AnswerStatus.unanswered;
      }

      if (questions.isEmpty) {
        setState(() => loaded = true);
        return;
      }

      questions.shuffle(Random());

      setState(() {
        current = questions.first;
        loaded = true;
      });
    } catch (e, stackTrace) {
      print('QUESTION LOADING ERROR: $e');
      print(stackTrace);

      setState(() {
        loaded = true;
      });

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Loading failed: $e')));
      }
    }
  }

  bool checkAnswer() {
    final correct = current!.answers.toSet();
    final isRight =
        correct.length == selected.length && correct.containsAll(selected);

    if (isRight) {
      correctAnswers++;
      questionStatus[current!.id] = AnswerStatus.correct;

      if (wrongQuestionIds.contains(current!.id)) {
        wrongQuestionIds.remove(current!.id);
        wrongQuestionPool.removeWhere((q) => q.id == current!.id);
      }
    } else {
      wrongAnswers++;
      questionStatus[current!.id] = AnswerStatus.wrong;

      if (!wrongQuestionIds.contains(current!.id)) {
        wrongQuestionIds.add(current!.id);
        wrongQuestionPool.add(current!);
      }
    }

    return isRight;
  }

  void nextQuestion() {
    setState(() {
      selected.clear();
      submitted = false;
      lastAnswerCorrect = null;
      questions.shuffle();
      current = questions.first;
    });
  }

  void retryWrongQuestion() {
    if (wrongQuestionPool.isEmpty) return;

    setState(() {
      selected.clear();
      submitted = false;
      lastAnswerCorrect = null;
      wrongQuestionPool.shuffle();
      current = wrongQuestionPool.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (current == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Center(
          child: loaded
              ? Text('No questions found in ${widget.questionsPath}')
              : const CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flashcard Quiz'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BrowseScreen(
                    questions: questions,
                    statusMap: questionStatus,
                    onSelect: (q) {
                      setState(() {
                        current = q;
                        selected.clear();
                        submitted = false;
                        lastAnswerCorrect = null;
                      });
                    },
                  ),
                ),
              );
            },
            icon: const Icon(Icons.list),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Text(
                '✅ $correctAnswers   ❌ $wrongAnswers   📃 ${wrongQuestionPool.length}',
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // QUESTION
              Text(
                current!.text,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // OPTIONS
              ...current!.options.map((o) {
                final letter = o.substring(0, 1);
                return CheckboxListTile(
                  title: Text(o),
                  value: selected.contains(letter),
                  onChanged: submitted
                      ? null
                      : (v) {
                          setState(() {
                            v! ? selected.add(letter) : selected.remove(letter);
                          });
                        },
                );
              }),

              const SizedBox(height: 10),

              // SUBMIT BUTTON
              if (!submitted)
                Center(
                  child: ElevatedButton(
                    onPressed: selected.isEmpty
                        ? null
                        : () {
                            setState(() {
                              submitted = true;
                              lastAnswerCorrect = checkAnswer();
                            });
                          },
                    child: const Text('Submit'),
                  ),
                ),

              // RESULT
              if (submitted) ...[
                const SizedBox(height: 10),
                Text(
                  lastAnswerCorrect!
                      ? '✅ Correct!'
                      : '❌ Incorrect\nCorrect Answer(s): ${current!.answers.join(', ')}',
                  style: TextStyle(
                    fontSize: 18,
                    color: lastAnswerCorrect! ? Colors.green : Colors.red,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Explanation:\n${current!.explanation}',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),

                // ACTION BUTTONS
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: nextQuestion,
                      child: const Text('Next Question'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: wrongQuestionPool.isEmpty
                          ? null
                          : retryWrongQuestion,
                      child: const Text('Retry Wrong'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
