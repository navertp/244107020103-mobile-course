const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://staging.example.ac.id',
);

const String appEnvironment = String.fromEnvironment(
  'APP_ENV',
  defaultValue: 'staging',
);

Uri enforceHttpsUri(String rawUrl) {
  final uri = Uri.tryParse(rawUrl.trim());
  if (uri == null || uri.scheme.toLowerCase() != 'https' || uri.host.isEmpty) {
    throw ArgumentError('Hanya endpoint HTTPS yang diizinkan: $rawUrl');
  }
  return uri;
}
