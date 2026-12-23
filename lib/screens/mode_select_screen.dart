import 'package:flutter/material.dart';
import 'quiz_screen.dart';

class ModeSelectScreen extends StatelessWidget {
  const ModeSelectScreen({super.key});

  void _open(BuildContext context, String title, String path) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(title: title, questionsPath: path),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'What do you want to practise?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _open(
                context,
                'Salesforce Admin',
                'assets/salesforce_questions.txt',
              ),
              child: const Text('Salesforce Admin'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () =>
                  _open(context, 'Kotlin', 'assets/kotlin_questions.txt'),
              child: const Text('Kotlin'),
            ),
          ],
        ),
      ),
    );
  }
}
