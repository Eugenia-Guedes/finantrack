class EnvConfig {
  EnvConfig._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get isConfigured {
    return supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
  }

  static void validate() {
    if (!isConfigured) {
      throw StateError(
        'As variáveis de ambiente do Supabase '
        'não foram configuradas.',
      );
    }

    final uri = Uri.tryParse(supabaseUrl);

    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw StateError('A URL do Supabase é inválida.');
    }
  }
}
