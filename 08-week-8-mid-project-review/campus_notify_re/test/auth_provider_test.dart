import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/auth/domain/entities/auth_session.dart';
import 'package:campus_notify/features/auth/domain/repositories/auth_repository.dart';
import 'package:campus_notify/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class BrokenAuthRepository implements AuthRepository {
  BrokenAuthRepository({this.failure});

  final Failure? failure;
  int loginCalls = 0;

  @override
  Future<({AuthSession? session, Failure? failure})> login({
    required String email,
    required String password,
  }) async {
    loginCalls++;
    if (failure != null) return (session: null, failure: failure);
    throw Exception('secure storage tidak tersedia');
  }

  @override
  Future<String> refresh(String refreshToken) async => 'access-baru';

  @override
  Future<bool> isLoggedIn() async => false;

  @override
  Future<void> logout() async {}
}

void main() {
  test('exception saat login tidak meninggalkan state loading', () async {
    final repository = BrokenAuthRepository();
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(authStateProvider.future);

    final message = await container
        .read(authStateProvider.notifier)
        .login('mahasiswa@example.com', 'rahasia');

    expect(message, 'Login tidak dapat diproses. Coba lagi.');
    expect(repository.loginCalls, 1);
    expect(container.read(authStateProvider).isLoading, isFalse);
    expect(container.read(authStateProvider).value, isFalse);
  });

  test('failure dari repository diteruskan sebagai pesan', () async {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          BrokenAuthRepository(
            failure: const AuthFailure('Email atau kata sandi tidak valid.'),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authStateProvider.future);

    final message = await container
        .read(authStateProvider.notifier)
        .login('mahasiswa@example.com', 'rahasia');

    expect(message, 'Email atau kata sandi tidak valid.');
    expect(container.read(authStateProvider).value, isFalse);
  });
}
