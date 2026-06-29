import 'package:flutter/material.dart';
import '../constants.dart';

/// Diálogo de fim de jogo — mostra pontuação, acertos e mensagem motivacional.
class ResultBox extends StatelessWidget {
  const ResultBox({
    Key? key,
    required this.score,
    required this.correctCount,
    required this.totalQuestions,
    required this.modeLabel,
    required this.onPlayAgain,
    required this.onBackToMenu,
  }) : super(key: key);

  final int score;
  final int correctCount;
  final int totalQuestions;
  final String modeLabel;
  final VoidCallback onPlayAgain;
  final VoidCallback onBackToMenu;

  @override
  Widget build(BuildContext context) {
    final ratio = totalQuestions > 0 ? correctCount / totalQuestions : 0.0;
    final message = ratio >= 0.7
        ? 'Excelente!'
        : ratio >= 0.5
            ? 'Bom trabalho!'
            : 'Continua a tentar!';
    final circleColor = ratio >= 0.7
        ? correct
        : ratio >= 0.5
            ? Colors.yellow
            : incorrect;

    return AlertDialog(
      backgroundColor: background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(modeLabel,
                style: const TextStyle(color: neutral, fontSize: 13)),
            const SizedBox(height: 16),
            CircleAvatar(
              radius: 55,
              backgroundColor: circleColor,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$score',
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  const Text('pontos',
                      style: TextStyle(fontSize: 12, color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '$correctCount/$totalQuestions corretas',
              style: const TextStyle(color: neutral, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(message,
                style: TextStyle(
                    color: circleColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: background,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: onPlayAgain,
                child: const Text('Jogar Novamente',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: onBackToMenu,
                child: const Text('Voltar ao Menu'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
