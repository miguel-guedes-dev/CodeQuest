/// Representa o resultado de uma sessão de jogo de um utilizador.
class GameResult {
  final int? id;
  final int userId;
  final String userNome;
  final int pontuacao;
  final int nivel;       // 0 = jogou por categoria; 1-3 = nível escolhido
  final String categoria; // nome da categoria ou 'Todos'
  final String data;
  final int acertos;     // número de respostas corretas
  final int total;       // total de perguntas respondidas

  const GameResult({
    this.id,
    required this.userId,
    required this.userNome,
    required this.pontuacao,
    required this.nivel,
    required this.categoria,
    required this.data,
    required this.acertos,
    required this.total,
  });

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'user_nome': userNome,
        'pontuacao': pontuacao,
        'nivel': nivel,
        'categoria': categoria,
        'data': data,
        'acertos': acertos,
        'total': total,
      };
}
