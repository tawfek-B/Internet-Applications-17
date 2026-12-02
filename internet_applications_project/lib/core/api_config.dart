class ApiConfig {
  // Android emulator -> 10.0.2.2 | iOS simulator -> localhost | real device -> PC LAN IP
  static const String baseUrl = 'http://10.230.243.213:8000/api/v1';
  static const Duration timeout = Duration(seconds: 90);

  static String fixUrl(String url) {
    if (url.isEmpty) return url;
    try {
      final base = Uri.parse(baseUrl);
      final origin =
          '${base.scheme}://${base.host}${base.hasPort ? ':${base.port}' : ''}';
      if (url.startsWith('/')) return '$origin$url';
      final uri = Uri.parse(url);
      if (!uri.hasScheme) return '$origin/$url';
      if (uri.host == 'localhost' || uri.host == '127.0.0.1') {
        return Uri(
          scheme: uri.scheme,
          host: base.host,
          port: base.hasPort ? base.port : null,
          path: uri.path,
          query: uri.hasQuery ? uri.query : null,
        ).toString();
      }
      return url;
    } catch (_) {
      return url;
    }
  }
}
