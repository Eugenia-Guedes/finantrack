import 'package:flutter_test/flutter_test.dart';
import 'package:finantrack/core/config/env_config.dart';

void main() {
  group('EnvConfig', () {
    test('URL corresponde à variável de ambiente', () {
      const expected = String.fromEnvironment('SUPABASE_URL');

      expect(EnvConfig.supabaseUrl, expected);
    });

    test('Chave corresponde à variável de ambiente', () {
      const expected = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

      expect(EnvConfig.supabasePublishableKey, expected);
    });

    test('Identifica corretamente a configuração', () {
      final expected =
          EnvConfig.supabaseUrl.isNotEmpty &&
          EnvConfig.supabasePublishableKey.isNotEmpty;

      expect(EnvConfig.isConfigured, expected);
    });

    test('Valida a presença das variáveis de ambiente', () {
      if (!EnvConfig.isConfigured) {
        expect(() => EnvConfig.validate(), throwsStateError);
      } else {
        final uri = Uri.tryParse(EnvConfig.supabaseUrl);

        if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
          expect(() => EnvConfig.validate(), throwsStateError);
        } else {
          expect(() => EnvConfig.validate(), returnsNormally);
        }
      }
    });
  });
}
