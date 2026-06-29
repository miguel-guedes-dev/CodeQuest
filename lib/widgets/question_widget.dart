import 'package:flutter/material.dart';
import '../constants.dart';

class QuestionWidget extends StatelessWidget {
  const QuestionWidget({
    Key? key,
    required this.question,
    required this.indexAction,
    required this.totalQuestions,
    required this.category,
    required this.level,
  }) : super(key: key);

  final String question;
  final int indexAction;
  final int totalQuestions;
  final String category;
  final int level;

  @override
  Widget build(BuildContext context) {
    final catColor = categoryColors[category] ?? neutral;
    final lvlColor = levelColors[level];
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Badge(label: category, color: catColor),
              const SizedBox(width: 8),
              _Badge(label: levelLabels[level], color: lvlColor),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Pergunta ${indexAction + 1}/$totalQuestions',
            style: const TextStyle(color: neutral, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            question,
            style: const TextStyle(fontSize: 20.0, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}
