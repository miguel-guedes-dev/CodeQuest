import 'package:flutter/material.dart';

/// Card de resposta — a cor muda para verde/vermelho após o jogador selecionar.
class OptionCard extends StatelessWidget {
  const OptionCard({Key? key, required this.option, required this.color,})
    : super(key: key);
  final String option;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      child: ListTile(
        title: Text(
          option,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22.0, color: Colors.black),
        ),
      ),
    );
  }
}
