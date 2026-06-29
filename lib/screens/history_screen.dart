import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/local_db.dart';
import '../models/user_model.dart';

/// Ecrã que exibe o histórico das últimas 20 partidas do utilizador.
class HistoryScreen extends StatefulWidget {
  final User user;
  const HistoryScreen({super.key, required this.user});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<Map<String, dynamic>>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = LocalDb().getUserHistory(widget.user.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: Colors.white,
        title: const Text('Histórico'),
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.white));
          }
          final history = snapshot.data ?? [];
          if (history.isEmpty) {
            return const Center(
              child: Text(
                'Ainda não jogaste nenhuma partida.',
                style: TextStyle(color: neutral, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: history.length,
            itemBuilder: (context, index) {
              final r = history[index];
              final pontuacao = r['pontuacao'] as int;
              final acertos = r['acertos'] as int;
              final total = r['total'] as int;
              final nivel = r['nivel'] as int;
              final categoria = r['categoria'] as String;
              final data = r['data'] as String;

              // Determina rótulo do modo de jogo
              final modeLabel = nivel == 0
                  ? categoria
                  : nivel <= levelLabels.length - 1
                      ? levelLabels[nivel]
                      : 'Nível $nivel';

              // Percentagem de acertos para a cor do card
              final pct = total > 0 ? acertos / total : 0.0;
              final scoreColor = pct >= 0.7
                  ? correct
                  : pct >= 0.4
                      ? const Color(0xFFF7C948)
                      : incorrect;

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: scoreColor.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    // Indicador de pontuação
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: scoreColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '$pontuacao',
                          style: TextStyle(
                            color: scoreColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            modeLabel,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$acertos/$total corretas  ·  $data',
                            style:
                                const TextStyle(color: neutral, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${(pct * 100).round()}%',
                      style: TextStyle(
                          color: scoreColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
