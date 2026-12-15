import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env_config.dart';

class SupabaseService {
  SupabaseService._();

  static Future<void> initialize() async {
    EnvConfig.validate();

    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      publishableKey: EnvConfig.supabasePublishableKey,
    );
  }

  static SupabaseClient get client {
    return Supabase.instance.client;
  }

  static GoTrueClient get auth {
    return client.auth;
  }

  static User? get currentUser {
    return auth.currentUser;
  }

  static Session? get currentSession {
    return auth.currentSession;
  }

  static bool get isAuthenticated {
    return currentSession != null;
  }
}
