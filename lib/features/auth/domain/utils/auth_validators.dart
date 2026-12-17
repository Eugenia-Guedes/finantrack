class AuthValidators {
  AuthValidators._();

  static String? fullName(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Informe seu nome completo.';
    }

    if (name.length < 3) {
      return 'O nome deve ter pelo menos 3 caracteres.';
    }

    if (name.length > 100) {
      return 'O nome deve ter até 100 caracteres.';
    }

    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Informe seu e-mail.';
    }

    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

    if (!emailRegex.hasMatch(email)) {
      return 'Informe um e-mail válido.';
    }

    return null;
  }

  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Informe sua senha.';
    }

    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Informe uma senha.';
    }

    if (value.length < 8) {
      return 'A senha deve ter pelo menos 8 caracteres.';
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Inclua pelo menos uma letra maiúscula.';
    }

    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Inclua pelo menos uma letra minúscula.';
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Inclua pelo menos um número.';
    }

    if (!RegExp(r'[^A-Za-z0-9\s]').hasMatch(value)) {
      return 'Inclua pelo menos um caractere especial.';
    }

    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Confirme sua senha.';
    }

    if (value != password) {
      return 'As senhas não coincidem.';
    }

    return null;
  }
}
