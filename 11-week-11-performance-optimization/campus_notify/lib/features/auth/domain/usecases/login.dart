import '../../../../core/failures.dart';
import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class Login {
  const Login(this._repository);

  final AuthRepository _repository;

  Future<({AuthSession? session, Failure? failure})> call({
    required String email,
    required String password,
  }) {
    if (!email.contains('@')) {
      return Future.value((
        session: null,
        failure: const AuthFailure('Email tidak valid. Sertakan tanda @.'),
      ));
    }
    if (password.length < 6) {
      return Future.value((
        session: null,
        failure: const AuthFailure('Kata sandi minimal 6 karakter.'),
      ));
    }
    return _repository.login(email: email, password: password);
  }
}
