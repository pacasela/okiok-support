import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_providers.dart';

/// Resolves a server path (`/uploads/x.png`) against the API origin.
String resolveMediaUrl(String path, {String baseUrl = kDefaultApiBaseUrl}) {
  if (path.isEmpty) return '';
  if (path.startsWith('http://') ||
      path.startsWith('https://') ||
      path.startsWith('data:')) {
    return path;
  }
  final base = Uri.parse(baseUrl);
  final origin = base.replace(path: '', query: '', fragment: '');
  final normalized = path.startsWith('/') ? path : '/$path';
  return origin.resolve(normalized).toString();
}

final mediaUrlResolverProvider = Provider<String Function(String)>((ref) {
  final base = ref.watch(apiBaseUrlProvider);
  return (path) => resolveMediaUrl(path, baseUrl: base);
});
