import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'network/api_client.dart';
import 'storage/token_store.dart';

final tokenStoreProvider = Provider<TokenStore>((ref) => const TokenStore());

/// Jembatan refresh token diisi dari composition root lewat override.
final tokenRefresherProvider = Provider<TokenRefresher>((ref) {
  throw StateError('tokenRefresherProvider belum di-wire di main().');
});

final dioProvider = Provider<Dio>((ref) {
  return buildApiClient(
    store: ref.watch(tokenStoreProvider),
    refreshToken: ref.watch(tokenRefresherProvider),
  );
});
