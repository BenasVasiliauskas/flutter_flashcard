import 'package:flutter/material.dart';
import '../questions.dart';

class BrowseScreen extends StatelessWidget {
  final List<Question> questions;
  final Map<String, AnswerStatus> statusMap;
  final Function(Question) onSelect;

  const BrowseScreen({
    super.key,
    required this.questions,
    required this.statusMap,
    required this.onSelect,
  });

  Color _colorFor(AnswerStatus s) {
    switch (s) {
      case AnswerStatus.correct:
        return Colors.green.shade200;
      case AnswerStatus.wrong:
        return Colors.red.shade200;
      case AnswerStatus.unanswered:
        return Colors.grey.shade300;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Browse Questions")),  
      body: ListView.builder(
        itemCount: questions.length,
        itemBuilder: (context, i) {
          final q = questions[i];
          final status = statusMap[q.id] ?? AnswerStatus.unanswered;

          return ListTile(
            tileColor: _colorFor(status), 
            title: Text(
              "Q${q.id}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              q.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,  
            ),
            onTap: () {
              onSelect(q);
              Navigator.pop(context);
            },
          );
        },
      ),
    );
  }
}
