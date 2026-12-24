class LogSanitizer {
  static final RegExp _emailPattern = RegExp(
    r'[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}',
  );
  static final RegExp _bearerPattern = RegExp(
    r'Bearer\s+[A-Za-z0-9\-._~+/]+=*',
    caseSensitive: false,
  );
  static final RegExp _secretFieldPattern = RegExp(
    r'(api[_-]?key|token|password|secret)\s*[:=]\s*[^\s,;]+',
    caseSensitive: false,
  );
  static final RegExp _privateQueryPattern = RegExp(
    r'(https?://[^\s?]+)\?[^\s]+',
    caseSensitive: false,
  );
  static final RegExp _userIdPattern = RegExp(
    r'(uid|user_id|nim)\s*[:=]\s*[^\s,;]+',
    caseSensitive: false,
  );

  static String sanitizeText(String input) {
    var sanitized = input;
    sanitized = sanitized.replaceAll(_emailPattern, '[REDACTED_EMAIL]');
    sanitized = sanitized.replaceAll(_bearerPattern, 'Bearer [REDACTED_TOKEN]');
    sanitized = sanitized.replaceAllMapped(
      _secretFieldPattern,
      (match) => '${match.group(1)}=[REDACTED_SECRET]',
    );
    sanitized = sanitized.replaceAllMapped(
      _privateQueryPattern,
      (match) => '${match.group(1)}?[REDACTED_QUERY]',
    );
    sanitized = sanitized.replaceAllMapped(
      _userIdPattern,
      (match) => '${match.group(1)}=[REDACTED_ID]',
    );
    return sanitized;
  }

  static Map<String, Object> sanitizeAnalyticsParams(
    Map<String, Object> params,
  ) {
    const blockedKeys = <String>{
      'email',
      'token',
      'password',
      'secret',
      'user_id',
      'uid',
      'phone',
      'nim',
    };
    final result = <String, Object>{};
    for (final entry in params.entries) {
      final normalizedKey = entry.key.toLowerCase();
      if (blockedKeys.contains(normalizedKey)) {
        continue;
      }
      final value = entry.value;
      result[entry.key] = value is String ? sanitizeText(value) : value;
    }
    return result;
  }
}
