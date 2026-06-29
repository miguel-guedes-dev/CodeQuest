/// Modelo de uma pergunta do quiz.
/// [options] é um Map onde a chave é o texto da opção e o valor indica se é correta.
class Question {
  final String id;
  final String question;
  final Map<String, bool> options;
  final String category;
  final int level;
  final String explanation;

  Question({
    required this.id,
    required this.question,
    required this.options,
    required this.category,
    required this.level,
    required this.explanation,
  });
}
