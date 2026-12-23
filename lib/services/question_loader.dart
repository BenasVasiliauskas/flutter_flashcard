import 'package:flutter/services.dart';
import 'package:qa_viewer/questions.dart';

class QuestionLoader {
  static Future<List<Question>> load() async {
    final raw = await rootBundle.loadString('assets/questions.txt');

    final questionRegex = RegExp(
      r'(NEW QUESTION|Question)\s+(\d+)',
      caseSensitive: false,
    );

    final matches = questionRegex.allMatches(raw).toList();

    List<Question> questions = [];

    for (int i = 0; i < matches.length; i++) {
      final start = matches[i].end;
      final end = (i + 1 < matches.length) ? matches[i + 1].start : raw.length;

      final block = raw.substring(start, end).trim();
      final id = matches[i].group(2)!;

      final lines = block.split('\n');

      String questionText = '';
      List<String> options = [];
      List<String> answers = [];
      String explanation = '';

      bool readingExplanation = false;
      bool optionsStarted = false;

      for (var line in lines) {
        line = line.trim();
        if (line.isEmpty) continue;

        // OPTION lines
        if (RegExp(r'^[A-D]\.').hasMatch(line)) {
          optionsStarted = true;
          options.add(line);
          continue;
        }

        // ANSWER
        if (line.startsWith('Answer:') || line.startsWith('Correct Answer:')) {
          answers = line
              .replaceAll('Answer:', '')
              .replaceAll('Correct Answer:', '')
              .trim()
              .split('')
              .where((c) => RegExp(r'[A-D]').hasMatch(c))
              .toList();
          continue;
        }

        // EXPLANATION START
        if (line.startsWith('Explanation')) {
          readingExplanation = true;
          continue;
        }

        // EXPLANATION BODY
        if (readingExplanation) {
          explanation += '$line ';
          continue;
        }

        // QUESTION TEXT (ONLY BEFORE OPTIONS)
        if (!optionsStarted) {
          questionText += '$line ';
        }
      }

      questions.add(
        Question(
          id: id,
          text: questionText.trim(),
          options: options,
          answers: answers,
          explanation: explanation.trim(),
        ),
      );
    }

    return questions;
  }
}
