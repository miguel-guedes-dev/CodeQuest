/// Representa um utilizador autenticado. [passwordHash] nunca contém a password em claro.
class User {
  final int id;
  final String nome;
  final String email;
  final String passwordHash;

  const User({
    required this.id,
    required this.nome,
    required this.email,
    required this.passwordHash,
  });
}
