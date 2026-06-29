import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/local_db.dart';
import '../models/user_model.dart';

/// Ecrã de estatísticas: percentagem de acertos por categoria para o utilizador.
class StatsScreen extends StatefulWidget {
  final User user;
  const StatsScreen({super.key, required this.user});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late Future<List<Map<String, dynamic>>> _statsFuture;

  @override
  void initState() {
    super.initState();
    _statsFuture = LocalDb().getUserStats(widget.user.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: Colors.white,
        title: const Text('Estatísticas'),
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _statsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.white));
          }
          final stats = snapshot.data ?? [];
          if (stats.isEmpty) {
            return const Center(
              child: Text(
                'Ainda não tens estatísticas.\nJoga algumas partidas!',
                style: TextStyle(color: neutral, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            );
          }

          // Total geral agregado de todas as categorias
          int totalAcertos = 0;
          int totalPerguntas = 0;
          for (final s in stats) {
            totalAcertos += (s['acertos'] as int? ?? 0);
            totalPerguntas += (s['total'] as int? ?? 0);
          }
          final globalPct =
              totalPerguntas > 0 ? totalAcertos / totalPerguntas : 0.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Card de resumo geral
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      const Text('Resultado Global',
                          style: TextStyle(color: neutral, fontSize: 13)),
                      const SizedBox(height: 6),
                      Text(
                        '${(globalPct * 100).round()}%',
                        style: TextStyle(
                          color: globalPct >= 0.7
                              ? correct
                              : globalPct >= 0.4
                                  ? const Color(0xFFF7C948)
                                  : incorrect,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$totalAcertos de $totalPerguntas perguntas corretas',
                        style:
                            const TextStyle(color: neutral, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const Text('Por Categoria',
                    style: TextStyle(
                        color: neutral, fontSize: 13, letterSpacing: 1.5)),
                const SizedBox(height: 12),
                // Um card por categoria
                ...stats.map((s) {
                  final cat = s['categoria'] as String;
                  final acertos = s['acertos'] as int? ?? 0;
                  final total = s['total'] as int? ?? 0;
                  final jogos = s['jogos'] as int? ?? 0;
                  final melhor = s['melhor'] as int? ?? 0;
                  final pct = total > 0 ? acertos / total : 0.0;
                  final barColor = pct >= 0.7
                      ? correct
                      : pct >= 0.4
                          ? const Color(0xFFF7C948)
                          : incorrect;
                  final icon = categoryIcons[cat] ?? Icons.quiz;
                  final cardColor =
                      categoryColors[cat] ?? const Color(0xFF6C63FF);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: cardColor.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(icon, color: cardColor, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                cat,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14),
                              ),
                            ),
                            Text(
                              '${(pct * 100).round()}%',
                              style: TextStyle(
                                  color: barColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Barra de progresso animada
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pct,
                            minHeight: 8,
                            backgroundColor: Colors.white12,
                            color: barColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '$acertos/$total corretas',
                              style: const TextStyle(
                                  color: neutral, fontSize: 11),
                            ),
                            Text(
                              '$jogos ${jogos == 1 ? 'jogo' : 'jogos'}  ·  Melhor: $melhor pts',
                              style: const TextStyle(
                                  color: neutral, fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}
