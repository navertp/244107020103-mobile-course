import '../../../../core/failures.dart';
import '../../../../shared/storage/token_store.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._tokenStore);

  final TokenStore _tokenStore;

  @override
  Future<({AuthSession? session, Failure? failure})> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (!email.contains('@') || password.length < 6) {
      return (
        session: null,
        failure: const AuthFailure('Email atau kata sandi tidak valid.'),
      );
    }

    final session = AuthSession(
      access: 'mock-access-for-$email',
      refresh: 'mock-refresh-for-$email',
    );
    await _tokenStore.save(access: session.access, refresh: session.refresh);
    return (session: session, failure: null);
  }

  @override
  Future<String> refresh(String refreshToken) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (refreshToken.isEmpty) {
      throw const AuthFailure('Refresh token hilang.');
    }
    return 'mock-access-renewed-${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  Future<bool> isLoggedIn() async {
    final access = await _tokenStore.readAccess();
    return access != null;
  }

  @override
  Future<void> logout() => _tokenStore.clear();
}
