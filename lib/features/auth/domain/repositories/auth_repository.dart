import '../../../../core/error/result.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Result<User>> signIn(String email, String password);
  Future<Result<User>> signUp(String email, String password, String displayName);
  Future<Result<void>> signOut();
  Future<Result<User?>> getCurrentUser();
  Stream<User?> get authStateChanges;
}
