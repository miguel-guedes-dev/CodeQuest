# CodeQuest

App de quiz gamificada sobre desenvolvimento web e mobile, criada em Flutter com persistência local SQLite.

---

## Pré-requisitos

| Ferramenta | Versão mínima |
|------------|---------------|
| Flutter SDK | 3.19 |
| Dart | 3.3 |
| Windows 10/11 (ou Android/iOS) | — |

---

## Instalação e execução

```bash
# 1. Instalar dependências
flutter pub get

# 2. Executar em Windows (desktop)
flutter run -d windows

# 3. Executar num emulador/dispositivo Android
flutter run -d android
```

Na primeira execução a base de dados SQLite é criada automaticamente e as 30 perguntas são inseridas.

---

## Funcionalidades

- **Autenticação local** — registo e login com palavra-passe em hash SHA-256
- **6 categorias** — HTML & CSS, JavaScript, Dart e Flutter, UX/UI, Segurança digital, Bases de dados
- **3 níveis de dificuldade** — Básico, Intermédio, Avançado
- **Pontuação por nível** — pontos ganhos e perdidos variam com a dificuldade
- **Explicação pós-resposta** — após selecionar uma opção é mostrada a explicação correta
- **Ranking global** — top 5 melhores pontuações de todos os utilizadores
- **Histórico pessoal** — últimas 20 partidas do utilizador autenticado
- **Estatísticas** — percentagem de acertos por categoria com barra de progresso
- **Animações** — transição animada entre perguntas (AnimatedSwitcher)

---

## Sistema de pontuação

| Nível | Resposta certa | Resposta errada |
|-------|----------------|-----------------|
| Nível 1 — Básico | +10 pts | −5 pts |
| Nível 2 — Intermédio | +20 pts | −10 pts |
| Nível 3 — Avançado | +30 pts | −15 pts |

A pontuação nunca desce abaixo de 0.

---

## Estrutura do projeto

```
lib/
├── main.dart                  # Ponto de entrada; inicialização FFI para desktop
├── constants.dart             # Cores, categorias, níveis e função de pontuação
├── models/
│   ├── question_model.dart    # Modelo Question
│   ├── user_model.dart        # Modelo User
│   ├── result_model.dart      # Modelo GameResult (resultado de uma partida)
│   └── local_db.dart          # Singleton SQLite: tabelas, seed e queries
├── screens/
│   ├── welcome_screen.dart    # Ecrã inicial (antes do login)
│   ├── login_screen.dart      # Formulário de login
│   ├── register_screen.dart   # Formulário de registo
│   ├── menu_screen.dart       # Menu principal
│   ├── category_screen.dart   # Seleção de categoria / nível
│   ├── home_screen.dart       # Ecrã de jogo
│   ├── ranking_screen.dart    # Ranking global
│   ├── history_screen.dart    # Histórico pessoal
│   └── stats_screen.dart      # Estatísticas por categoria
└── widgets/
    ├── option_card.dart        # Card de resposta
    ├── question_widget.dart    # Cabeçalho da pergunta com badges
    ├── next_button.dart        # Botão de avançar / ver resultado
    └── result_box.dart         # Diálogo de fim de jogo
```

---

## Base de dados SQLite

### Tabelas

**users** — utilizadores registados  
**questions** — 30 perguntas inseridas automaticamente no primeiro arranque  
**results** — resultados de cada partida (pontuação, acertos, categoria, data)

### Migração

A base de dados é versionada. A versão 2 adicionou as colunas `acertos` e `total` à tabela `results` para suportar estatísticas detalhadas.

---

## Dependências principais

| Pacote | Uso |
|--------|-----|
| `sqflite` | Base de dados SQLite |
| `sqflite_common_ffi` | Suporte FFI em desktop (Windows/Linux/macOS) |
| `path` | Caminho para o ficheiro da base de dados |
| `crypto` | Hash SHA-256 das palavras-passe |
