import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/local_db.dart';
import '../models/question_model.dart';
import '../models/result_model.dart';
import '../models/user_model.dart';
import '../widgets/option_card.dart';
import '../widgets/question_widget.dart';
import '../widgets/next_button.dart';
import '../widgets/result_box.dart';

/// Ecrã de jogo principal — apresenta perguntas, calcula pontuação e guarda resultado.
class HomeScreen extends StatefulWidget {
  final User user;
  final String? category;
  final int? level;

  const HomeScreen({
    super.key,
    required this.user,
    this.category,
    this.level,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Question>> _questionsFuture;
  int _index = 0;
  int _score = 0;
  int _correctCount = 0;
  bool _isPressed = false;
  bool _isAlreadySelected = false;
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _questionsFuture = _loadQuestions();
  }

  Future<List<Question>> _loadQuestions() async {
    final db = LocalDb();
    if (widget.category != null) {
      return db.getQuestionsByCategory(widget.category!);
    } else if (widget.level != null) {
      return db.getQuestionsByLevel(widget.level!);
    }
    return [];
  }

  void _checkAnswer(bool isCorrect, int questionLevel, int optionIndex) {
    if (_isAlreadySelected) return;
    final delta = scoreForLevel(questionLevel, isCorrect);
    setState(() {
      _isPressed = true;
      _isAlreadySelected = true;
      _selectedIndex = optionIndex;
      _score = (_score + delta).clamp(0, 99999);
      if (isCorrect) _correctCount++;
    });
  }

  void _nextQuestion(List<Question> questions) {
    if (!_isPressed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, escolhe uma opção'),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.symmetric(vertical: 20),
        ),
      );
      return;
    }
    if (_index == questions.length - 1) {
      _saveAndShowResult(questions.length);
    } else {
      setState(() {
        _index++;
        _isPressed = false;
        _isAlreadySelected = false;
        _selectedIndex = null;
      });
    }
  }

  Future<void> _saveAndShowResult(int total) async {
    await LocalDb().saveResult(GameResult(
      userId: widget.user.id,
      userNome: widget.user.nome,
      pontuacao: _score,
      nivel: widget.level ?? 0,
      categoria: widget.category ?? 'Todos',
      data: DateTime.now().toIso8601String().substring(0, 10),
      acertos: _correctCount,
      total: total,
    ));
    if (!mounted) return;
    final modeLabel =
        widget.category ?? levelLabels[widget.level ?? 1];
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => ResultBox(
        score: _score,
        correctCount: _correctCount,
        totalQuestions: total,
        modeLabel: modeLabel,
        onPlayAgain: () {
          Navigator.of(context).pop();
          setState(() {
            _index = 0;
            _score = 0;
            _correctCount = 0;
            _isPressed = false;
            _isAlreadySelected = false;
            _questionsFuture = _loadQuestions();
          });
        },
        onBackToMenu: () {
          Navigator.of(context).pop(); // fecha dialog
          Navigator.of(context).pop(); // sai do HomeScreen
          Navigator.of(context).pop(); // sai do CategoryScreen
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Question>>(
      future: _questionsFuture,
      builder: (ctx, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: background,
            body: Center(
                child: CircularProgressIndicator(color: Colors.white)),
          );
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Scaffold(
            backgroundColor: background,
            appBar: AppBar(
                backgroundColor: background, foregroundColor: Colors.white),
            body: const Center(
              child: Text('Sem perguntas disponíveis.',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          );
        }
        final questions = snapshot.data!;
        final q = questions[_index];
        final options = q.options;
        final optionKeys = options.keys.toList();
        final optionVals = options.values.toList();

        return Scaffold(
          backgroundColor: background,
          appBar: AppBar(
            backgroundColor: background,
            foregroundColor: Colors.white,
            elevation: 0,
            title: Text(
              widget.category ?? levelLabels[widget.level ?? 1],
              style: const TextStyle(fontSize: 16),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: Chip(
                  backgroundColor: Colors.white12,
                  label: Text(
                    '$_score pts',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: SingleChildScrollView(
              key: ValueKey(_index),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  QuestionWidget(
                    indexAction: _index,
                    question: q.question,
                    totalQuestions: questions.length,
                    category: q.category,
                    level: q.level,
                  ),
                  const Divider(color: neutral),
                  const SizedBox(height: 8),
                  for (int i = 0; i < optionKeys.length; i++)
                    GestureDetector(
                      onTap: () => _checkAnswer(optionVals[i], q.level, i),
                      child: OptionCard(
                        option: optionKeys[i],
                        color: _isPressed
                            ? optionVals[i]
                                ? correct
                                : i == _selectedIndex
                                    ? incorrect
                                    : neutral
                            : neutral,
                      ),
                    ),
                  if (_isPressed) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.lightbulb_outline,
                              color: Color(0xFFF7C948), size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              q.explanation,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 90),
                ],
              ),
            ),
          ),
          floatingActionButton: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: GestureDetector(
              onTap: () => _nextQuestion(questions),
              child: NextButton(
                label: _index == questions.length - 1
                    ? 'Ver Resultado'
                    : 'Próxima Pergunta',
              ),
            ),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
        );
      },
    );
  }
}
