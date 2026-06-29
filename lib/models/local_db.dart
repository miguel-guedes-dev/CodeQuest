import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import './question_model.dart';
import './user_model.dart';
import './result_model.dart';

/// Serviço singleton que gere a base de dados SQLite local.
/// Versão 2: adiciona colunas acertos e total na tabela results.
class LocalDb {
  static final LocalDb _instance = LocalDb._internal();
  factory LocalDb() => _instance;
  LocalDb._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'codequest.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: _createDb,
      onUpgrade: _onUpgrade,
    );
  }

  /// Cria as tabelas na primeira instalação.
  Future<void> _createDb(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE results (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        user_nome TEXT NOT NULL,
        pontuacao INTEGER NOT NULL,
        nivel INTEGER NOT NULL,
        categoria TEXT NOT NULL,
        data TEXT NOT NULL,
        acertos INTEGER NOT NULL DEFAULT 0,
        total INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE questions (
        id INTEGER PRIMARY KEY,
        pergunta TEXT NOT NULL,
        categoria TEXT NOT NULL,
        nivel INTEGER NOT NULL,
        opcao_a TEXT NOT NULL,
        opcao_b TEXT NOT NULL,
        opcao_c TEXT NOT NULL,
        opcao_d TEXT NOT NULL,
        resposta_correta TEXT NOT NULL,
        explicacao TEXT NOT NULL
      )
    ''');
    await _seedQuestions(db);
  }

  /// Migração da v1 para v2: adiciona colunas acertos e total.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
          'ALTER TABLE results ADD COLUMN acertos INTEGER NOT NULL DEFAULT 0');
      await db.execute(
          'ALTER TABLE results ADD COLUMN total INTEGER NOT NULL DEFAULT 0');
    }
  }

  // ── Autenticação ────────────────────────────────────────────────────────────

  /// Hash SHA-256 da palavra-passe — nunca guardamos a password em claro.
  String _hash(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  Future<User?> registerUser(String nome, String email, String password) async {
    final db = await database;
    try {
      final id = await db.insert('users', {
        'nome': nome,
        'email': email.trim().toLowerCase(),
        'password_hash': _hash(password),
      });
      return User(
          id: id, nome: nome, email: email, passwordHash: _hash(password));
    } catch (_) {
      // Email já registado (violação de UNIQUE constraint)
      return null;
    }
  }

  Future<User?> loginUser(String email, String password) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ? AND password_hash = ?',
      whereArgs: [email.trim().toLowerCase(), _hash(password)],
    );
    if (rows.isEmpty) return null;
    final r = rows.first;
    return User(
      id: r['id'] as int,
      nome: r['nome'] as String,
      email: r['email'] as String,
      passwordHash: r['password_hash'] as String,
    );
  }

  // ── Resultados ──────────────────────────────────────────────────────────────

  Future<void> saveResult(GameResult result) async {
    final db = await database;
    await db.insert('results', result.toMap());
  }

  /// Top 5 pontuações globais para o ranking.
  Future<List<Map<String, dynamic>>> getTopRanking() async {
    final db = await database;
    return db.rawQuery('''
      SELECT user_nome, pontuacao, categoria, nivel, data
      FROM results
      ORDER BY pontuacao DESC
      LIMIT 5
    ''');
  }

  /// Histórico das últimas 20 partidas do utilizador autenticado.
  Future<List<Map<String, dynamic>>> getUserHistory(int userId) async {
    final db = await database;
    return db.rawQuery('''
      SELECT pontuacao, acertos, total, nivel, categoria, data
      FROM results
      WHERE user_id = ?
      ORDER BY id DESC
      LIMIT 20
    ''', [userId]);
  }

  /// Estatísticas do utilizador agrupadas por categoria.
  Future<List<Map<String, dynamic>>> getUserStats(int userId) async {
    final db = await database;
    return db.rawQuery('''
      SELECT categoria,
             COUNT(*) as jogos,
             SUM(acertos) as acertos,
             SUM(total) as total,
             MAX(pontuacao) as melhor
      FROM results
      WHERE user_id = ?
      GROUP BY categoria
      ORDER BY categoria
    ''', [userId]);
  }

  // ── Perguntas ───────────────────────────────────────────────────────────────

  Future<List<Question>> getQuestionsByCategory(String category) async {
    final db = await database;
    final rows = await db.query('questions',
        where: 'categoria = ?', whereArgs: [category]);
    return _toQuestions(rows)..shuffle();
  }

  Future<List<Question>> getQuestionsByLevel(int level) async {
    final db = await database;
    final rows =
        await db.query('questions', where: 'nivel = ?', whereArgs: [level]);
    return _toQuestions(rows)..shuffle();
  }

  Future<int> countQuestions({String? category, int? level}) async {
    final db = await database;
    if (category != null) {
      final r = await db.rawQuery(
          'SELECT COUNT(*) as c FROM questions WHERE categoria = ?',
          [category]);
      return r.first['c'] as int;
    } else if (level != null) {
      final r = await db.rawQuery(
          'SELECT COUNT(*) as c FROM questions WHERE nivel = ?', [level]);
      return r.first['c'] as int;
    }
    final r = await db.rawQuery('SELECT COUNT(*) as c FROM questions');
    return r.first['c'] as int;
  }

  List<Question> _toQuestions(List<Map<String, dynamic>> rows) {
    return rows.map((r) {
      final correta = r['resposta_correta'] as String;
      final a = r['opcao_a'] as String;
      final b = r['opcao_b'] as String;
      final c = r['opcao_c'] as String;
      final d = r['opcao_d'] as String;
      return Question(
        id: r['id'].toString(),
        question: r['pergunta'] as String,
        // Map onde true = opção correta
        options: {
          a: a == correta,
          b: b == correta,
          c: c == correta,
          d: d == correta
        },
        category: r['categoria'] as String,
        level: r['nivel'] as int,
        explanation: r['explicacao'] as String,
      );
    }).toList();
  }

  // ── Seed das 30 perguntas ───────────────────────────────────────────────────

  Future<void> _seedQuestions(Database db) async {
    final batch = db.batch();
    for (final q in _questions()) {
      batch.insert('questions', q);
    }
    await batch.commit(noResult: true);
  }

  List<Map<String, dynamic>> _questions() => [
        {
          'id': 1,
          'pergunta':
              'Qual tag HTML é usada para o título mais importante da página?',
          'categoria': 'HTML & CSS',
          'nivel': 1,
          'opcao_a': 'h1',
          'opcao_b': 'title',
          'opcao_c': 'header',
          'opcao_d': 'p',
          'resposta_correta': 'h1',
          'explicacao': 'A tag <h1> define o título principal de uma página HTML.',
        },
        {
          'id': 2,
          'pergunta': 'Qual propriedade CSS altera a cor do texto?',
          'categoria': 'HTML & CSS',
          'nivel': 1,
          'opcao_a': 'background-color',
          'opcao_b': 'color',
          'opcao_c': 'font-size',
          'opcao_d': 'border',
          'resposta_correta': 'color',
          'explicacao':
              'A propriedade CSS color define a cor do texto de um elemento.',
        },
        {
          'id': 3,
          'pergunta':
              'Qual atributo HTML define o endereço de destino de uma hiperligação?',
          'categoria': 'HTML & CSS',
          'nivel': 1,
          'opcao_a': 'src',
          'opcao_b': 'href',
          'opcao_c': 'link',
          'opcao_d': 'url',
          'resposta_correta': 'href',
          'explicacao':
              'O atributo href na tag <a> define o URL de destino da hiperligação.',
        },
        {
          'id': 4,
          'pergunta':
              'Como se declara uma variável em JavaScript moderno?',
          'categoria': 'JavaScript',
          'nivel': 1,
          'opcao_a': 'car',
          'opcao_b': 'let',
          'opcao_c': 'dim',
          'opcao_d': 'int',
          'resposta_correta': 'let',
          'explicacao':
              'let e const são as formas modernas de declarar variáveis em JavaScript.',
        },
        {
          'id': 5,
          'pergunta':
              'Qual operador é usado para comparar valor E tipo em JavaScript?',
          'categoria': 'JavaScript',
          'nivel': 2,
          'opcao_a': '==',
          'opcao_b': '=',
          'opcao_c': '===',
          'opcao_d': '!=',
          'resposta_correta': '===',
          'explicacao':
              'O operador === compara tanto o valor como o tipo dos operandos.',
        },
        {
          'id': 6,
          'pergunta':
              'Qual widget Flutter é usado para mostrar texto no ecrã?',
          'categoria': 'Dart e Flutter',
          'nivel': 1,
          'opcao_a': 'Container',
          'opcao_b': 'Text',
          'opcao_c': 'Row',
          'opcao_d': 'Icon',
          'resposta_correta': 'Text',
          'explicacao':
              'O widget Text é o widget básico para mostrar texto no Flutter.',
        },
        {
          'id': 7,
          'pergunta': 'Qual é o tipo de dado usado para texto em Dart?',
          'categoria': 'Dart e Flutter',
          'nivel': 1,
          'opcao_a': 'int',
          'opcao_b': 'bool',
          'opcao_c': 'String',
          'opcao_d': 'double',
          'resposta_correta': 'String',
          'explicacao': 'String é o tipo de dados para representar texto em Dart.',
        },
        {
          'id': 8,
          'pergunta': 'O que significa UX?',
          'categoria': 'UX/UI',
          'nivel': 1,
          'opcao_a': 'User eXperience',
          'opcao_b': 'User eXtra',
          'opcao_c': 'Ultra Execution',
          'opcao_d': 'Unit eXchange',
          'resposta_correta': 'User eXperience',
          'explicacao':
              'UX (User Experience) refere-se à experiência do utilizador ao interagir com um produto.',
        },
        {
          'id': 9,
          'pergunta':
              'Qual o objetivo principal de uma boa interface mobile?',
          'categoria': 'UX/UI',
          'nivel': 1,
          'opcao_a': 'Ter muitas cores',
          'opcao_b': 'Ser simples e fácil de usar',
          'opcao_c': 'Ter muitos botões',
          'opcao_d': 'Ocupar todo o ecrã',
          'resposta_correta': 'Ser simples e fácil de usar',
          'explicacao':
              'Uma boa interface deve ser intuitiva e centrada nas necessidades do utilizador.',
        },
        {
          'id': 10,
          'pergunta': 'Qual das seguintes é uma palavra-passe segura?',
          'categoria': 'Segurança digital',
          'nivel': 1,
          'opcao_a': 'abc123',
          'opcao_b': 'joao2000',
          'opcao_c': 'password',
          'opcao_d': 'K9!xP_72mQ',
          'resposta_correta': 'K9!xP_72mQ',
          'explicacao':
              'Uma palavra-passe segura combina letras maiúsculas/minúsculas, números e símbolos.',
        },
        {
          'id': 11,
          'pergunta': 'O que é uma chave primária numa tabela?',
          'categoria': 'Bases de dados',
          'nivel': 1,
          'opcao_a': 'Um campo opcional',
          'opcao_b': 'Um identificador único de cada registo',
          'opcao_c': 'Uma password',
          'opcao_d': 'Um índice duplicado',
          'resposta_correta': 'Um identificador único de cada registo',
          'explicacao':
              'A chave primária garante a unicidade de cada registo numa tabela.',
        },
        {
          'id': 12,
          'pergunta':
              'Qual seletor CSS aplica estilo a todos os elementos com a classe "botao"?',
          'categoria': 'HTML & CSS',
          'nivel': 2,
          'opcao_a': 'id_botao',
          'opcao_b': '.botao',
          'opcao_c': 'at_botao',
          'opcao_d': 'all_botao',
          'resposta_correta': '.botao',
          'explicacao':
              'O seletor de classe em CSS usa o ponto (.) antes do nome da classe.',
        },
        {
          'id': 13,
          'pergunta': 'Qual propriedade CSS torna um elemento flexível?',
          'categoria': 'HTML & CSS',
          'nivel': 2,
          'opcao_a': 'display: block',
          'opcao_b': 'display: flex',
          'opcao_c': 'position: absolute',
          'opcao_d': 'float: left',
          'resposta_correta': 'display: flex',
          'explicacao':
              'display: flex ativa o Flexbox, permitindo layouts flexíveis e responsivos.',
        },
        {
          'id': 14,
          'pergunta': 'Qual é o resultado de typeof 42 em JavaScript?',
          'categoria': 'JavaScript',
          'nivel': 2,
          'opcao_a': 'int',
          'opcao_b': 'number',
          'opcao_c': 'string',
          'opcao_d': 'float',
          'resposta_correta': 'number',
          'explicacao':
              'Em JavaScript, todos os números (inteiros e decimais) são do tipo number.',
        },
        {
          'id': 15,
          'pergunta':
              'O que faz o método array.push(valor) em JavaScript?',
          'categoria': 'JavaScript',
          'nivel': 2,
          'opcao_a': 'Remove o último elemento',
          'opcao_b': 'Adiciona um elemento ao fim',
          'opcao_c': 'Ordena o array',
          'opcao_d': 'Inverte o array',
          'resposta_correta': 'Adiciona um elemento ao fim',
          'explicacao':
              'O método push() adiciona um ou mais elementos ao fim de um array.',
        },
        {
          'id': 16,
          'pergunta': 'O que é um StatefulWidget em Flutter?',
          'categoria': 'Dart e Flutter',
          'nivel': 2,
          'opcao_a': 'Um widget que pode mudar o seu estado',
          'opcao_b': 'Um widget sem estado',
          'opcao_c': 'Um widget usado apenas uma vez',
          'opcao_d': 'Um widget com estado fixo',
          'resposta_correta': 'Um widget que pode mudar o seu estado',
          'explicacao':
              'StatefulWidget pode ser reconstruído quando o seu estado muda com setState().',
        },
        {
          'id': 17,
          'pergunta': 'Qual widget Flutter organiza elementos em coluna?',
          'categoria': 'Dart e Flutter',
          'nivel': 1,
          'opcao_a': 'Container',
          'opcao_b': 'Row',
          'opcao_c': 'Column',
          'opcao_d': 'Stack',
          'resposta_correta': 'Column',
          'explicacao': 'O widget Column organiza os seus filhos verticalmente.',
        },
        {
          'id': 18,
          'pergunta': 'Qual é uma boa prática de contraste em interfaces?',
          'categoria': 'UX/UI',
          'nivel': 2,
          'opcao_a': 'Texto escuro em fundo claro',
          'opcao_b': 'Texto claro em fundo claro',
          'opcao_c': 'Texto e fundo da mesma cor',
          'opcao_d': 'Texto semelhante ao fundo',
          'resposta_correta': 'Texto escuro em fundo claro',
          'explicacao':
              'Alto contraste entre texto e fundo melhora significativamente a legibilidade.',
        },
        {
          'id': 19,
          'pergunta':
              'Qual é o tamanho mínimo recomendado para botões numa app mobile?',
          'categoria': 'UX/UI',
          'nivel': 2,
          'opcao_a': '20x20px',
          'opcao_b': '100x100px',
          'opcao_c': '10x10px',
          'opcao_d': '44x44px',
          'resposta_correta': '44x44px',
          'explicacao':
              'Apple e Google recomendam um mínimo de 44-48px para áreas de toque.',
        },
        {
          'id': 20,
          'pergunta': 'O que é phishing?',
          'categoria': 'Segurança digital',
          'nivel': 1,
          'opcao_a': 'Uma técnica de enganar utilizadores para roubar dados',
          'opcao_b': 'Um tipo de antivírus',
          'opcao_c': 'Uma forma de encriptação',
          'opcao_d': 'Um método de proteção de dados',
          'resposta_correta':
              'Uma técnica de enganar utilizadores para roubar dados',
          'explicacao':
              'Phishing usa emails ou sites falsos para enganar utilizadores e roubar credenciais.',
        },
        {
          'id': 21,
          'pergunta':
              'O que faz a instrução SQL SELECT * FROM utilizadores?',
          'categoria': 'Bases de dados',
          'nivel': 1,
          'opcao_a': 'Atualiza os utilizadores',
          'opcao_b': 'Apaga todos os utilizadores',
          'opcao_c': 'Cria a tabela utilizadores',
          'opcao_d': 'Devolve todos os registos da tabela utilizadores',
          'resposta_correta':
              'Devolve todos os registos da tabela utilizadores',
          'explicacao':
              'SELECT * seleciona todas as colunas e FROM indica a tabela a consultar.',
        },
        {
          'id': 22,
          'pergunta': 'Por que razão <img scr="foto.jpg"> pode falhar?',
          'categoria': 'HTML & CSS',
          'nivel': 3,
          'opcao_a': 'Caminho incorreto da imagem',
          'opcao_b': 'Falta de internet',
          'opcao_c': 'Erro de sintaxe HTML',
          'opcao_d': 'Navegador desatualizado',
          'resposta_correta': 'Caminho incorreto da imagem',
          'explicacao':
              'O atributo correto é src, não scr. Este erro de digitação impede o carregamento.',
        },
        {
          'id': 23,
          'pergunta':
              'Qual o problema de usar apenas cores para comunicar erros num formulário?',
          'categoria': 'UX/UI',
          'nivel': 3,
          'opcao_a': 'Utilizadores daltónicos podem não perceber o erro',
          'opcao_b': 'Não há problema',
          'opcao_c': 'O CSS fica mais complexo',
          'opcao_d': 'As cores carregam mais lentamente',
          'resposta_correta':
              'Utilizadores daltónicos podem não perceber o erro',
          'explicacao':
              'Cores sozinhas excluem utilizadores com daltonismo. Combine com texto ou ícones.',
        },
        {
          'id': 24,
          'pergunta':
              "Qual o erro no código: if (x = 5) { console.log('ok'); }?",
          'categoria': 'JavaScript',
          'nivel': 3,
          'opcao_a': '= é atribuição, não comparação',
          'opcao_b': 'As chavetas estão erradas',
          'opcao_c': 'Falta ponto e vírgula',
          'opcao_d': 'console.log não existe em JS',
          'resposta_correta': '= é atribuição, não comparação',
          'explicacao':
              'Para comparar usa-se == ou ===. O = apenas atribui o valor 5 à variável x.',
        },
        {
          'id': 25,
          'pergunta': 'Por que "5" + 3 devolve "53" em JavaScript?',
          'categoria': 'JavaScript',
          'nivel': 3,
          'opcao_a': '+ não funciona com números',
          'opcao_b': 'É uma divisão',
          'opcao_c': 'JavaScript converte o 3 para string e concatena',
          'opcao_d': 'É um erro de JavaScript',
          'resposta_correta': 'JavaScript converte o 3 para string e concatena',
          'explicacao':
              'Quando um operando do + é string, JS converte o outro para string e concatena.',
        },
        {
          'id': 26,
          'pergunta':
              'Qual o problema em usar setState() dentro do método build() em Flutter?',
          'categoria': 'Dart e Flutter',
          'nivel': 3,
          'opcao_a': 'Não há problema',
          'opcao_b': 'Muda a cor do widget',
          'opcao_c': 'Apaga todos os dados',
          'opcao_d': 'Causa um loop infinito de reconstrução',
          'resposta_correta': 'Causa um loop infinito de reconstrução',
          'explicacao':
              'build() chama setState() que chama build() novamente, criando um loop infinito.',
        },
        {
          'id': 27,
          'pergunta':
              'Porque é importante validar os campos de um formulário antes de guardar?',
          'categoria': 'Bases de dados',
          'nivel': 2,
          'opcao_a': 'Para apagar a base de dados',
          'opcao_b': 'Para evitar guardar dados inválidos ou incompletos',
          'opcao_c': 'Para mudar o tema da app',
          'opcao_d': 'Para mudar a fonte',
          'resposta_correta': 'Para evitar guardar dados inválidos ou incompletos',
          'explicacao':
              'A validação garante a integridade dos dados e evita erros na base de dados.',
        },
        {
          'id': 28,
          'pergunta':
              'Qual o problema de ter demasiadas opções num menu principal de uma app?',
          'categoria': 'UX/UI',
          'nivel': 3,
          'opcao_a': 'Nenhum',
          'opcao_b': 'Sobrecarrega o utilizador e dificulta a navegação',
          'opcao_c': 'Torna a app mais rápida',
          'opcao_d': 'Melhora a acessibilidade',
          'resposta_correta': 'Sobrecarrega o utilizador e dificulta a navegação',
          'explicacao':
              'Pela Lei de Hick, mais opções aumentam o tempo de decisão e podem frustrar o utilizador.',
        },
        {
          'id': 29,
          'pergunta':
              'Porque é mau usar apenas ícones sem texto nos botões de uma app?',
          'categoria': 'UX/UI',
          'nivel': 2,
          'opcao_a':
              'Porque nem todos os utilizadores conseguem interpretar os ícones',
          'opcao_b': 'Porque os ícones são lentos',
          'opcao_c': 'Porque ocupa mais espaço',
          'opcao_d': 'Porque o Flutter não suporta ícones',
          'resposta_correta':
              'Porque nem todos os utilizadores conseguem interpretar os ícones',
          'explicacao':
              'Adicionar texto aos botões melhora a acessibilidade e a compreensão da interface.',
        },
        {
          'id': 30,
          'pergunta':
              'O que acontece se inserirmos dois registos com o mesmo id numa tabela SQLite?',
          'categoria': 'Bases de dados',
          'nivel': 3,
          'opcao_a': 'Insere os dois normalmente',
          'opcao_b': 'Cria uma nova tabela',
          'opcao_c': 'Apaga o primeiro',
          'opcao_d': 'Dá erro, pois a chave primária deve ser única',
          'resposta_correta': 'Dá erro, pois a chave primária deve ser única',
          'explicacao':
              'A chave primária é única. Inserir um id duplicado viola esta restrição.',
        },
      ];
}
