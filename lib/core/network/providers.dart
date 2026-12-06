import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_repository.dart';
import '../auth/current_user_provider.dart';
import '../auth/real_auth_repository.dart';
import '../auth/token_storage.dart';
import '../router/app_router.dart';
import 'api_client.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final apiClientProvider = Provider<ApiClient>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  return ApiClient(
    readAccessToken: tokenStorage.readAccessToken,
    readRefreshToken: tokenStorage.readRefreshToken,
    saveTokens: tokenStorage.saveTokens,
    // Bug fix (SEC-06/07, 2 Dec): see ApiClient's own doc comment on
    // _onSessionRevoked. Same rootNavigatorKey pattern push_service.dart
    // already uses to navigate from outside the widget tree (a 401 can
    // surface from a background call just as easily as a push can).
    onSessionRevoked: () async {
      await tokenStorage.clear();
      ref.read(currentUserProvider.notifier).state = null;
      final context = rootNavigatorKey.currentContext;
      if (context != null && context.mounted) {
        // Design 02b (2 Dec): tell the Login screen this redirect came
        // from a genuine TOKEN_REVOKED, not a plain logout-button tap or
        // Cancel-from-register, so it shows the "You were signed out"
        // notice only for the case the design actually documents.
        GoRouter.of(context).go('/login', extra: true);
      }
    },
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return RealAuthRepository(
    apiClient: ref.watch(apiClientProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
    ref: ref,
  );
});
