/// Config de ambiente em compile-time.
/// Angular paralelo: environment.ts substituído no build.
class Env {
  static const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );
}
