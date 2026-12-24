/// Rute fallback bila payload notifikasi tidak membawa rute.
const kDefaultRoute = '/';

/// Ekstrak rute navigasi dari payload FCM `data`.
String routeFromMessage(Map<String, dynamic> data) {
  final raw = data['route'] as String?;
  if (raw == null || raw.isEmpty) return kDefaultRoute;
  return raw.startsWith('/') ? raw : '/$raw';
}

/// Ambil 12 karakter pertama token agar aman ditampilkan di UI.
String shortToken(String? token) {
  if (token == null || token.isEmpty) return '-';
  return token.length <= 12 ? token : '${token.substring(0, 12)}…';
}
