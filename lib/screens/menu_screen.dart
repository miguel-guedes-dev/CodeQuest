import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/user_model.dart';
import 'category_screen.dart';
import 'ranking_screen.dart';
import 'history_screen.dart';
import 'stats_screen.dart';
import 'welcome_screen.dart';

/// Menu principal pós-login: acesso ao jogo, ranking, histórico, estatísticas e logout.
class MenuScreen extends StatelessWidget {
  final User user;
  const MenuScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.quiz, color: Colors.white, size: 32),
                  const SizedBox(width: 10),
                  const Text('CodeQuest',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Olá, ${user.nome}!',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        Text(user.email,
                            style: const TextStyle(color: neutral, fontSize: 13)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              const Text('Menu Principal',
                  style: TextStyle(
                      color: neutral, fontSize: 13, letterSpacing: 1.5)),
              const SizedBox(height: 12),
              _MenuItem(
                icon: Icons.play_circle_fill,
                label: 'Jogar',
                subtitle: 'Escolhe categoria ou nível',
                color: const Color(0xFF2DC653),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => CategoryScreen(user: user))),
              ),
              const SizedBox(height: 12),
              _MenuItem(
                icon: Icons.leaderboard,
                label: 'Ranking',
                subtitle: 'Top 5 melhores pontuações',
                color: const Color(0xFFF7C948),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RankingScreen())),
              ),
              const SizedBox(height: 12),
              _MenuItem(
                icon: Icons.history,
                label: 'Histórico',
                subtitle: 'As tuas últimas partidas',
                color: const Color(0xFF64B5F6),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => HistoryScreen(user: user))),
              ),
              const SizedBox(height: 12),
              _MenuItem(
                icon: Icons.bar_chart,
                label: 'Estatísticas',
                subtitle: 'Acertos por categoria',
                color: const Color(0xFFBA68C8),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => StatsScreen(user: user))),
              ),
              const SizedBox(height: 12),
              _MenuItem(
                icon: Icons.logout,
                label: 'Sair',
                subtitle: 'Terminar sessão',
                color: const Color(0xFFE84855),
                onTap: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                    (_) => false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                Text(subtitle,
                    style: const TextStyle(color: neutral, fontSize: 13)),
              ],
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: neutral),
          ],
        ),
      ),
    );
  }
}
