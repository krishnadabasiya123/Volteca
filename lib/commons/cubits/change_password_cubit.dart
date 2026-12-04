import 'package:voltaca/commons/repositories/user_repository.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';

sealed class ChangePasswordState extends Equatable {
  const ChangePasswordState();

  @override
  List<Object?> get props => [];
}

final class ChangePasswordInitial extends ChangePasswordState {
  @override
  List<Object?> get props => [];
}

final class ChangePasswordLoading extends ChangePasswordState {
  @override
  List<Object?> get props => [];
}

final class ChangePasswordSuccess extends ChangePasswordState {
  const ChangePasswordSuccess({required this.message});
  final String message;
  @override
  List<Object?> get props => [message];
}

final class ChangePasswordFailure extends ChangePasswordState {
  const ChangePasswordFailure({required this.error});
  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit() : super(ChangePasswordInitial());

  final _repository = UserRepository();

  Future<void> changePassword({required String currentPassword, required String confirmPassword, required String newPassword}) async {
    emit(ChangePasswordLoading());
    await Future.delayed(const Duration(seconds: 5));
    try {
      final message = await _repository.changePassword(currentPassword: currentPassword, confirmPassword: confirmPassword, newPassword: newPassword);

      emit(ChangePasswordSuccess(message: message));
    } on Exception catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(ChangePasswordFailure(error: e));
      } else {
        emit(ChangePasswordFailure(error: ApiException(errorMessageKey: e.toString())));
      }
    }
  }
}
