import 'package:equatable/equatable.dart';

import '../../../../core/models/user_model.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  const AuthLoginRequested({required this.email, required this.password});
  @override List<Object> get props => [email, password];
}

class AuthSignUpRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String confirmPassword;
  const AuthSignUpRequested({
    required this.name,
    required this.email,
    required this.password,
    required this.confirmPassword,
  });
  @override List<Object> get props => [name, email, password, confirmPassword];
}

class AuthLogoutRequested extends AuthEvent {}

class AuthUserUpdated extends AuthEvent {
  final UserModel user;
  const AuthUserUpdated({required this.user});
  @override List<Object> get props => [user];
}