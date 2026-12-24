import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(tokenStoreProvider));
});

final loginProvider = Provider<Login>((ref) {
  return Login(ref.watch(authRepositoryProvider));
});

final authStateProvider = AsyncNotifierProvider<AuthNotifier, bool>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() {
    return ref.watch(authRepositoryProvider).isLoggedIn();
  }

  Future<String?> login(String email, String password) async {
    state = const AsyncLoading();
    try {
      final result = await ref
          .read(loginProvider)
          .call(email: email, password: password);
      final failure = result.failure;
      state = AsyncData(failure == null);
      return failure?.message;
    } on Exception catch (error) {
      // Kegagalan tak terduga (misal secure storage) tidak boleh mengunci UI.
      debugPrint('[Auth] login gagal tak terduga: $error');
      state = const AsyncData(false);
      return 'Login tidak dapat diproses. Coba lagi.';
    }
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    ref.invalidateSelf();
  }
}
