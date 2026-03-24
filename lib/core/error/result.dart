import 'package:dartz/dartz.dart';
import 'package:level_up/core/error/failures.dart';


typedef Result<T> = Either<Failure, T>;

extension ResultExtension<T> on Result<T> {
  bool get isSuccess => isRight();
  bool get isFailure => isLeft();

  T? get data => fold((_) => null, (data) => data);
  Failure? get failure => fold((failure) => failure, (_) => null);
}
