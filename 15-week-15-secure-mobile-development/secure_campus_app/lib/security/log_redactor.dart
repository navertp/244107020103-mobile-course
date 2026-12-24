import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

class LogRedactor {
  static final RegExp _jwtPattern = RegExp(
    r'eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+',
  );
  static final RegExp _bearerPattern = RegExp(
    r'Bearer\s+[A-Za-z0-9\-._~+/]+=*',
    caseSensitive: false,
  );
  static final RegExp _emailPattern = RegExp(
    r'[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}',
  );
  static final RegExp _secretPattern = RegExp(
    r'(api[_-]?key|secret|password|token)\s*[:=]\s*[^\s,;]+',
    caseSensitive: false,
  );
  static final RegExp _queryPattern = RegExp(r'(https?://[^\s?]+)\?[^\s]+');

  static String redact(String message) {
    var result = message;
    result = result.replaceAll(_jwtPattern, '[REDACTED_JWT]');
    result = result.replaceAll(_bearerPattern, 'Bearer [REDACTED_TOKEN]');
    result = result.replaceAll(_emailPattern, '[REDACTED_EMAIL]');
    result = result.replaceAllMapped(
      _secretPattern,
      (match) => '${match.group(1)}=[REDACTED_SECRET]',
    );
    result = result.replaceAllMapped(
      _queryPattern,
      (match) => '${match.group(1)}?[REDACTED_QUERY]',
    );
    return result;
  }

  static String maskTokenPreview(String? token) {
    if (token == null || token.isEmpty) {
      return 'Tidak ada sesi aktif';
    }
    if (token.length <= 8) {
      return '****';
    }
    return '${token.substring(0, 4)}***${token.substring(token.length - 4)}';
  }
}

void safeLogEvent(String event) {
  if (kDebugMode) {
    developer.log(LogRedactor.redact(event), name: 'secure_campus.debug');
  }
}
