import 'package:supabase_flutter/supabase_flutter.dart';

/// Configuración de Supabase leída en tiempo de compilación vía `--dart-define`.
class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}

Future<void> initializeSupabase() async {
  if (!SupabaseConfig.isConfigured) {
    throw StateError(
      'Faltan SUPABASE_URL y/o SUPABASE_ANON_KEY. '
      'Ejecuta la aplicación pasando --dart-define=SUPABASE_URL=... '
      'y --dart-define=SUPABASE_ANON_KEY=...',
    );
  }

  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );
}
