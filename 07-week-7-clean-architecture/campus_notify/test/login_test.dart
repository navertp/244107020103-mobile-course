import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/auth/domain/entities/auth_session.dart';
import 'package:campus_notify/features/auth/domain/repositories/auth_repository.dart';
import 'package:campus_notify/features/auth/domain/usecases/login.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.session, this.loginFailure});

  final AuthSession? session;
  final Failure? loginFailure;
  int loginCalls = 0;

  @override
  Future<({AuthSession? session, Failure? failure})> login({
    required String email,
    required String password,
  }) async {
    loginCalls++;
    return (session: session, failure: loginFailure);
  }

  @override
  Future<bool> isLoggedIn() async => session != null;

  @override
  Future<void> logout() async {}

  @override
  Future<String> refresh(String refreshToken) async => 'access-baru';
}

void main() {
  test('Login sukses meneruskan sesi dari repository', () async {
    final repository = FakeAuthRepository(
      session: const AuthSession(access: 'access', refresh: 'refresh'),
    );

    final result = await Login(repository)
        .call(email: 'mahasiswa@example.com', password: 'rahasia');

    expect(result.failure, isNull);
    expect(result.session?.access, 'access');
    expect(repository.loginCalls, 1);
  });

  test('email tanpa @ ditolak sebelum memanggil repository', () async {
    final repository = FakeAuthRepository();

    final result = await Login(repository)
        .call(email: 'mahasiswa.example.com', password: 'rahasia');

    expect(result.failure, isA<AuthFailure>());
    expect(result.session, isNull);
    expect(repository.loginCalls, 0);
  });

  test(
    'kata sandi kurang dari 6 karakter ditolak dengan AuthFailure',
    () async {
      final repository = FakeAuthRepository();

      final result = await Login(repository)
          .call(email: 'mahasiswa@example.com', password: '12345');

      expect(result.failure, isA<AuthFailure>());
      expect(result.session, isNull);
      expect(repository.loginCalls, 0);
    },
  );
}
