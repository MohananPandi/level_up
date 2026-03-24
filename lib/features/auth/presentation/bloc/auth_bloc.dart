import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:level_up/features/auth/presentation/bloc/auth_state.dart';
import '../../../../core/sevices/firebase_service.dart';
import 'auth_event.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FirebaseService _firebaseService;
  FirebaseService get firebaseService => _firebaseService;


  AuthBloc({required FirebaseService firebaseService})
      : _firebaseService = firebaseService,
        super(AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthSignUpRequested>(_onSignUpRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthUserUpdated>(_onUserUpdated);
  }

  Future<void> _onCheckRequested(
      AuthCheckRequested event, Emitter<AuthState> emit) async {

    final firebaseUser = _firebaseService.currentUser;

    if (firebaseUser != null) {
      final user = await _firebaseService.getUser(firebaseUser.uid);
      emit(AuthAuthenticated(user: user));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLoginRequested(
      AuthLoginRequested event,
      Emitter<AuthState> emit,
      ) async {

    final errors = _validateLogin(event.email, event.password);
    if (errors.isNotEmpty) {
      emit(AuthValidationError(errors: errors));
      return;
    }

    emit(AuthLoading());

    try {
      final user = await _firebaseService.login(
        email: event.email.trim(),
        password: event.password,
      );

      emit(AuthAuthenticated(user: user));

      add(AuthCheckRequested());

    } on FirebaseAuthException catch (e) {
      emit(AuthError(message: _mapFirebaseError(e.code)));
    } catch (e) {
      emit(AuthError(message: 'Login failed. Please try again.'));
    }
  }
  Future<void> _onSignUpRequested(
      AuthSignUpRequested event,
      Emitter<AuthState> emit,
      ) async {

    final errors = _validateSignUp(
      event.name,
      event.email,
      event.password,
      event.confirmPassword,
    );

    if (errors.isNotEmpty) {
      emit(AuthValidationError(errors: errors));
      return;
    }

    emit(AuthLoading());

    try {
      final user = await _firebaseService.signUp(
        name: event.name.trim(),
        email: event.email.trim(),
        password: event.password,
      );

      emit(AuthAuthenticated(user: user));

      add(AuthCheckRequested());

    } on FirebaseAuthException catch (e) {
      emit(AuthError(message: _mapFirebaseError(e.code)));
    } catch (e) {
      emit(AuthError(message: 'Sign up failed. Please try again.'));
    }
  }
  Future<void> _onLogoutRequested(
      AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await _firebaseService.logout();
    emit(AuthUnauthenticated());
  }

  void _onUserUpdated(AuthUserUpdated event, Emitter<AuthState> emit) {
    emit(AuthAuthenticated(user: event.user));
  }

  // ─── Validation ────────────────────────────────────────────────
  Map<String, String> _validateLogin(String email, String password) {
    final errors = <String, String>{};

    if (email.trim().isEmpty) {
      errors['email'] = 'Email is required';
    } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email.trim())) {
      errors['email'] = 'Enter a valid email address';
    }

    if (password.isEmpty) {
      errors['password'] = 'Password is required';
    } else if (password.length < 6) {
      errors['password'] = 'Password must be at least 6 characters';
    }

    return errors;
  }

  Map<String, String> _validateSignUp(
      String name, String email, String password, String confirmPassword) {
    final errors = <String, String>{};

    if (name.trim().isEmpty) {
      errors['name'] = 'Name is required';
    } else if (name.trim().length < 2) {
      errors['name'] = 'Name must be at least 2 characters';
    }

    if (email.trim().isEmpty) {
      errors['email'] = 'Email is required';
    } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email.trim())) {
      errors['email'] = 'Enter a valid email address';
    }

    if (password.isEmpty) {
      errors['password'] = 'Password is required';
    } else if (password.length < 6) {
      errors['password'] = 'Password must be at least 6 characters';
    } else if (!RegExp(r'[A-Z]').hasMatch(password)) {
      errors['password'] = 'Include at least one uppercase letter';
    } else if (!RegExp(r'[0-9]').hasMatch(password)) {
      errors['password'] = 'Include at least one number';
    }

    if (confirmPassword.isEmpty) {
      errors['confirm'] = 'Please confirm your password';
    } else if (password != confirmPassword) {
      errors['confirm'] = 'Passwords do not match';
    }

    return errors;
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email';
      case 'wrong-password':
        return 'Incorrect password. Please try again';
      case 'email-already-in-use':
        return 'An account already exists with this email';
      case 'invalid-email':
        return 'Invalid email address';
      case 'weak-password':
        return 'Password is too weak';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      case 'network-request-failed':
        return 'No internet connection';
      default:
        return 'Authentication failed. Please try again';
    }
  }
}
