import 'package:voltaca/commons/repositories/user_repository.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/auth/models/user.dart';

sealed class UserDetailsState extends Equatable {
  const UserDetailsState();

  @override
  List<Object?> get props => [];
}

final class UserDetailsInitial extends UserDetailsState {
  const UserDetailsInitial();
}

final class UserDetailsInProgress extends UserDetailsState {
  const UserDetailsInProgress();
}

final class UserDetailsSuccess extends UserDetailsState {
  const UserDetailsSuccess({
    required this.profileData,
  });
  final UserDetails profileData;

  UserDetailsSuccess copyWith({
    UserDetails? profileData,
  }) {
    return UserDetailsSuccess(
      profileData: profileData ?? this.profileData,
    );
  }

  @override
  List<Object?> get props => [profileData];
}

final class UserDetailsFailure extends UserDetailsState {
  const UserDetailsFailure({required this.message});
  final ApiException message;

  @override
  List<Object?> get props => [message];
}

class UserDetailsCubit extends Cubit<UserDetailsState> {
  UserDetailsCubit() : super(const UserDetailsInitial());

  final userRepository = UserRepository();

  Future<void> getProfile() async {
    emit(const UserDetailsInProgress());

    try {
      if (isClosed) return;

      final profileData = await userRepository.getUserProfile();

      emit(
        UserDetailsSuccess(
          profileData: profileData,
        ),
      );
      // emit(const UserDetailsFailure(message: ApiException(errorMessageKey: 'error')));
    } on Exception catch (e) {
      if (isClosed) return;

      if (e is ApiException) {
        emit(UserDetailsFailure(message: e));
      } else {
        emit(
          UserDetailsFailure(
            message: ApiException(
              errorMessageKey: e.toString(),
            ),
          ),
        );
      }
    }
  }

  void updateProfileLocally(UserDetails updated) {
    final current = state;
    if (current is UserDetailsSuccess) {
      emit(
        current.copyWith(
          profileData: current.profileData.copyWith(
            name: updated.name,
            fullName: updated.fullName,
            email: updated.email,
            countryCode: updated.countryCode,
            mobileNumber: updated.mobileNumber,
            designation: updated.designation,
            address: updated.address,
            countryId: updated.countryId,
            stateId: updated.stateId,
            cityId: updated.cityId,
            pincode: updated.pincode,
          ),
        ),
      );
    } else {
      emit(UserDetailsSuccess(profileData: updated));
    }
  }

  Future<void> updateTotalQuotationCount() async {
    final current = state;
    if (current is UserDetailsSuccess) {
      emit(
        current.copyWith(
          profileData: current.profileData.copyWith(
            totalQuotation: current.profileData.totalQuotation + 1,
          ),
        ),
      );
    }
  }

  Future<void> updateTotalOrderCount() async {
    final current = state;
    if (current is UserDetailsSuccess) {
      emit(
        current.copyWith(
          profileData: current.profileData.copyWith(
            totalOrders: current.profileData.totalOrders + 1,
          ),
        ),
      );
    }
  }
}
