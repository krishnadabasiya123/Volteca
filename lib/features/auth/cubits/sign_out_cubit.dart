import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:voltaca/features/auth/repositories/auth_repository.dart';

sealed class SignOutState extends Equatable {
  const SignOutState();

  @override
  List<Object?> get props => [];
}

final class SignOutInitial extends SignOutState {
  const SignOutInitial();
}

final class SignOutProgress extends SignOutState {
  const SignOutProgress();
}

final class SignOutSuccess extends SignOutState {
  const SignOutSuccess();
}

final class SignOutFailure extends SignOutState {
  const SignOutFailure({required this.error});
  final String error;

  @override
  List<Object?> get props => [error];
}

class SignOutCubit extends Cubit<SignOutState> {
  SignOutCubit(this._authRepository) : super(const SignOutInitial());

  final AuthRepository _authRepository;

  Future<void> logout() async {
    emit(const SignOutProgress());
    await Future.delayed(const Duration(seconds: 10));
    try {
      await _authRepository.logout();

      emit(const SignOutSuccess());
    } on Exception catch (e) {
      // Repository already swallows API errors and clears local state,
      // so this path is only hit for truly unexpected exceptions.
      emit(SignOutFailure(error: e.toString()));
    }
  }
}
