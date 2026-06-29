import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/local_db.dart';
import '../models/user_model.dart';
import 'home_screen.dart';

/// Ecrã de seleção do modo de jogo: por categoria ou por nível de dificuldade.
class CategoryScreen extends StatefulWidget {
  final User user;
  const CategoryScreen({super.key, required this.user});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  Map<String, int> _categoryCounts = {};
  Map<int, int> _levelCounts = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    final db = LocalDb();
    final counts = <String, int>{};
    for (final cat in categories) {
      counts[cat] = await db.countQuestions(category: cat);
    }
    final levels = <int, int>{};
    for (int l = 1; l <= 3; l++) {
      levels[l] = await db.countQuestions(level: l);
    }
    if (mounted) {
      setState(() {
        _categoryCounts = counts;
        _levelCounts = levels;
        _loading = false;
      });
    }
  }

  void _startGame({String? category, int? level}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          user: widget.user,
          category: category,
          level: level,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: Colors.white,
        title: const Text('Como queres jogar?'),
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Por Categoria'),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.4,
                    children: categories.map((cat) {
                      final color = categoryColors[cat]!;
                      final icon = categoryIcons[cat]!;
                      final count = _categoryCounts[cat] ?? 0;
                      return _GameCard(
                        label: cat,
                        count: count,
                        color: color,
                        icon: icon,
                        onTap: () => _startGame(category: cat),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  _sectionTitle('Por Nível de Dificuldade'),
                  const SizedBox(height: 10),
                  Column(
                    children: List.generate(3, (i) {
                      final level = i + 1;
                      final color = levelColors[level];
                      final count = _levelCounts[level] ?? 0;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _GameCard(
                          label: levelNames[level],
                          count: count,
                          color: color,
                          icon: level == 1
                              ? Icons.star_border
                              : level == 2
                                  ? Icons.star_half
                                  : Icons.star,
                          onTap: () => _startGame(level: level),
                          wide: true,
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _sectionTitle(String title) => Text(title,
      style: const TextStyle(
          color: neutral, fontSize: 13, letterSpacing: 1.5));
}

class _GameCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;
  final bool wide;

  const _GameCard({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
    required this.onTap,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha:0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha:0.5)),
        ),
        child: wide
            ? Row(
                children: [
                  Icon(icon, color: color, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(label,
                            style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.bold,
                                fontSize: 15)),
                        Text('$count perguntas',
                            style: const TextStyle(color: neutral, fontSize: 12)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: neutral),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: color, size: 26),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                              fontSize: 13),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      Text('$count perguntas',
                          style: const TextStyle(color: neutral, fontSize: 11)),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
