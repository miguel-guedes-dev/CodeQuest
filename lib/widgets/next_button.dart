import 'package:flutter/material.dart';
import '../constants.dart';

/// Botão de avanço — o rótulo muda para "Ver Resultado" na última pergunta.
class NextButton extends StatelessWidget {
  final String label;
  const NextButton({Key? key, this.label = 'Próxima Pergunta'}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: neutral,
        borderRadius: BorderRadius.circular(10.0),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14.0),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
