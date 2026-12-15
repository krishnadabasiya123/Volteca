import 'package:voltaca/commons/repositories/user_repository.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/auth/models/user.dart';

sealed class UpdateProfileState extends Equatable {
  const UpdateProfileState();

  @override
  List<Object?> get props => [];
}

final class UpdateProfileInitial extends UpdateProfileState {
  const UpdateProfileInitial();
}

final class UpdateProfileInProgress extends UpdateProfileState {
  const UpdateProfileInProgress();
}

final class UpdateProfileSuccess extends UpdateProfileState {
  const UpdateProfileSuccess({required this.userDetails, required this.message});

  final UserDetails userDetails;
  final String message;

  @override
  List<Object?> get props => [userDetails];
}

final class UpdateProfileFailure extends UpdateProfileState {
  const UpdateProfileFailure({required this.exception});

  final ApiException exception;

  @override
  List<Object?> get props => [exception];
}

class UpdateProfileCubit extends Cubit<UpdateProfileState> {
  UpdateProfileCubit() : super(const UpdateProfileInitial());

  final _userRepository = UserRepository();

  Future<void> updateProfile({
    required String name,
    required String email,
    required String countryCode,
    required String mobileNumber,
    required String designation,
    required String address,
    required int countryId,
    required int stateId,
    required int cityId,
    required String pincode,
  }) async {
    emit(const UpdateProfileInProgress());
    try {
      final updated = await _userRepository.updateUserProfile(
        name: name,
        email: email,
        countryCode: countryCode,
        mobileNumber: mobileNumber,
        designation: designation,
        address: address,
        countryId: countryId,
        stateId: stateId,
        cityId: cityId,
        pincode: pincode,
      );
      if (isClosed) return;
      emit(UpdateProfileSuccess(userDetails: updated['user'] as UserDetails, message: updated['message'] as String));
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(UpdateProfileFailure(exception: e));
    } on Exception catch (e) {
      if (isClosed) return;
      emit(UpdateProfileFailure(exception: ApiException(errorMessageKey: e.toString())));
    }
  }
}
