import '../../../../core/error/result.dart';
import '../repositories/auth_repository.dart';

class SignOut {
  final AuthRepository repository;

  SignOut(this.repository);

  Future<Result<void>> call() async {
    return await repository.signOut();
  }
}
