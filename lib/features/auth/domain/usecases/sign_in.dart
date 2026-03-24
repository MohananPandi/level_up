import '../../../../core/error/result.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class SignIn {
  final AuthRepository repository;

  SignIn(this.repository);

  Future<Result<User>> call(String email, String password) async {
    return await repository.signIn(email, password);
  }
}
