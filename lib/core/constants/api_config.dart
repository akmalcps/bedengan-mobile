import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  static const String _defaultAndroidBaseUrl = 'http://10.0.2.2:5000/api';
  static const String _envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: _defaultAndroidBaseUrl,
  );
  static const bool _hasCustomEnvUrl = bool.hasEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_hasCustomEnvUrl && _envBaseUrl.trim().isNotEmpty) {
      final cleaned = _envBaseUrl.trim();
      return cleaned.endsWith('/')
          ? cleaned.substring(0, cleaned.length - 1)
          : cleaned;
    }
    if (kIsWeb) return 'http://localhost:5000/api';
    if (Platform.isAndroid) return _defaultAndroidBaseUrl;
    return 'http://localhost:5000/api';
  }

  static String get baseImageUrl {
    final url = baseUrl;
    if (url.endsWith('/api')) {
      return url.substring(0, url.length - 4);
    }
    return url;
  }

  static String get homeEndpoint => '$baseUrl/home';
  static String get guidesEndpoint => '$baseUrl/guides';
  static String get groundsEndpoint => '$baseUrl/grounds';
  static String get catalogsEndpoint => '$baseUrl/catalogs';
  static String get catalogApplyEndpoint => '$baseUrl/catalogs/apply';
  static String get chatEndpoint => '$baseUrl/chat';

  static String chatHistoryEndpoint(String sessionId) =>
      '$baseUrl/chat/history/${Uri.encodeComponent(sessionId)}';

  static String resolveImageUrl(String? path) {
    if (path == null) return '';
    final trimmed = path.trim();
    if (trimmed.isEmpty) return '';

    final lower = trimmed.toLowerCase();
    if (lower == 'null' || lower == 'undefined') return '';

    if (trimmed.startsWith('//')) {
      return 'https:$trimmed';
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      final uri = Uri.tryParse(trimmed);
      if (uri == null || uri.host.isEmpty) return '';
      return trimmed;
    }

    if (trimmed.startsWith('/')) {
      return '$baseImageUrl$trimmed';
    }
    return '$baseImageUrl/$trimmed';
  }
}
