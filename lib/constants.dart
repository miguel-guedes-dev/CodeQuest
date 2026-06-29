import 'package:flutter/material.dart';

// Cores do jogo
const Color correct = Color(0xFF4CAF50);
const Color incorrect = Color(0xFFF44336);
const Color neutral = Color(0xFF9E9E9E);
const Color background = Color.fromARGB(255, 10, 20, 151);

// Categorias
const String catHtmlCss = 'HTML & CSS';
const String catJavaScript = 'JavaScript';
const String catFlutter = 'Dart e Flutter';
const String catUxUi = 'UX/UI';
const String catSecurity = 'Segurança digital';
const String catDatabases = 'Bases de dados';

const List<String> categories = [
  catHtmlCss,
  catJavaScript,
  catFlutter,
  catUxUi,
  catSecurity,
  catDatabases,
];

// Cores por categoria
const Map<String, Color> categoryColors = {
  catHtmlCss: Color(0xFFFF6B35),
  catJavaScript: Color(0xFFF7C948),
  catFlutter: Color(0xFF1BAFDD),
  catUxUi: Color(0xFF9B5DE5),
  catSecurity: Color(0xFFE84855),
  catDatabases: Color(0xFF2DC653),
};

// Ícones por categoria
const Map<String, IconData> categoryIcons = {
  catHtmlCss: Icons.code,
  catJavaScript: Icons.javascript,
  catFlutter: Icons.phone_android,
  catUxUi: Icons.design_services,
  catSecurity: Icons.security,
  catDatabases: Icons.storage,
};

// Níveis
const List<String> levelNames = ['', 'Nível 1 — Básico', 'Nível 2 — Intermédio', 'Nível 3 — Avançado'];
const List<String> levelLabels = ['', 'Nível 1', 'Nível 2', 'Nível 3'];
const List<Color> levelColors = [
  Colors.transparent,
  Color(0xFF2DC653),
  Color(0xFFF7C948),
  Color(0xFFE84855),
];

// Pontuação por nível
int scoreForLevel(int level, bool correct) {
  if (correct) return level == 1 ? 10 : level == 2 ? 20 : 30;
  return level == 1 ? -5 : level == 2 ? -10 : -15;
}
