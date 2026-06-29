import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/local_db.dart';

/// Ecrã de ranking global — mostra as 5 melhores pontuações de todos os jogadores.
class RankingScreen extends StatelessWidget {
  const RankingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: Colors.white,
        title: const Text('Ranking'),
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: LocalDb().getTopRanking(),
        builder: (ctx, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.white));
          }
          final rows = snapshot.data ?? [];
          if (rows.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.leaderboard, color: neutral, size: 60),
                  SizedBox(height: 16),
                  Text('Ainda não há resultados.\nJoga para seres o primeiro!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: neutral, fontSize: 16)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rows.length,
            itemBuilder: (ctx, i) {
              final row = rows[i];
              final nome = row['user_nome'] as String;
              final pontos = row['pontuacao'] as int;
              final cat = row['categoria'] as String;
              final nivel = row['nivel'] as int;
              final data = row['data'] as String;
              final modeLabel = nivel > 0 ? levelLabels[nivel] : cat;

              final medalColor = i == 0
                  ? const Color(0xFFFFD700)
                  : i == 1
                      ? const Color(0xFFC0C0C0)
                      : i == 2
                          ? const Color(0xFFCD7F32)
                          : neutral;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(12),
                  border: i < 3
                      ? Border.all(color: medalColor.withValues(alpha: 0.5))
                      : null,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 36,
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          color: medalColor,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(nome,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                          Text('$modeLabel · $data',
                              style: const TextStyle(
                                  color: neutral, fontSize: 12)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: medalColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$pontos pts',
                        style: TextStyle(
                            color: medalColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 15),
                      ),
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
