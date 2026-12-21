import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

/// API base URL. Override at build time:
///   flutter build apk --dart-define=API_BASE_URL=https://your-cms.example/api
const String kDefaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://your-cms.example/api',
);

final apiBaseUrlProvider = Provider<String>((ref) => kDefaultApiBaseUrl);

/// Holds the current bearer token in memory so the Dio interceptor can read
/// it synchronously. The durable copy lives in secure storage.
class AuthTokenHolder {
  String? token;
}

final authTokenHolderProvider = Provider<AuthTokenHolder>((ref) => AuthTokenHolder());

final apiClientProvider = Provider<ApiClient>((ref) {
  final holder = ref.watch(authTokenHolderProvider);
  return ApiClient(
    baseUrl: ref.watch(apiBaseUrlProvider),
    token: () => holder.token,
  );
});
