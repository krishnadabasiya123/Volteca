import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:voltaca/features/auth/models/auth_model.dart';
import 'package:voltaca/features/auth/repositories/auth_repository.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

class Authenticated extends AuthState {
  const Authenticated({required this.authModel});

  final AuthModel authModel;

  @override
  List<Object?> get props => [authModel];
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthInitial()) {
    _checkAuthStatus();
  }

  final AuthRepository _repository;

  void _checkAuthStatus() {
    final authDetails = _repository.getLocalAuthDetails();

    if (authDetails['isLogin'] as bool) {
      emit(Authenticated(authModel: AuthModel.fromJson(authDetails)));
    } else {
      emit(const Unauthenticated());
    }
  }

  Future<void> updateAuthDetails({
    String? jwtToken,
    bool? authStatus,
  }) async {
    log('token : $jwtToken');
    final existingToken = jwtToken ?? (_repository.getLocalAuthDetails()['jwtToken'] as String? ?? '');
    await _repository.setLocalAuthDetails(
      jwtToken: existingToken,
      authStatus: authStatus,
    );

    emit(
      Authenticated(
        authModel: AuthModel(
          jwtToken: existingToken,
        ),
      ),
    );
  }

  void signOut() {
    if (state is Authenticated) {
      _repository.signOut();
      emit(const Unauthenticated());
    }
  }
}
