import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:voltaca/features/auth/models/user.dart';
import 'package:voltaca/features/auth/repositories/auth_repository.dart';

sealed class SignInState extends Equatable {
  const SignInState();

  @override
  List<Object?> get props => [];
}

class SignInInitial extends SignInState {
  const SignInInitial();
}

class SignInProgress extends SignInState {
  const SignInProgress();
}

final class SignInFailure extends SignInState {
  const SignInFailure({required this.errorMessage});

  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

final class SignInSuccess extends SignInState {
  const SignInSuccess({
    required this.jwtToken,
    required this.message,
    required this.userDetails,
  });

  final String jwtToken;
  final String message;
  final UserDetails userDetails;

  @override
  List<Object?> get props => [jwtToken, message];
}

class SignInCubit extends Cubit<SignInState> {
  SignInCubit(this._repository) : super(const SignInInitial());

  final AuthRepository _repository;

  Future<void> login({
    required String username,
    required String password,
  }) async {
    emit(const SignInProgress());
    try {
      final result = await _repository.login(
        username: username,
        password: password,
      );
      if (!isClosed) {
        emit(
          SignInSuccess(
            jwtToken: result.token,
            message: result.message,
            userDetails: result.userDetails,
          ),
        );
      }
    } on Exception catch (e) {
      if (!isClosed) emit(SignInFailure(errorMessage: e.toString()));
    }
  }
}
