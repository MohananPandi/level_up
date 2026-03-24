import '../../../../core/error/result.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class SignUp {
  final AuthRepository repository;

  SignUp(this.repository);

  Future<Result<User>> call(String email, String password, String displayName) async {
    return await repository.signUp(email, password, displayName);
  }
}
