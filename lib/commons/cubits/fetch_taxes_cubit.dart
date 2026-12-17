import 'package:voltaca/commons/repositories/user_repository.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';

sealed class FetchTaxessState extends Equatable {
  const FetchTaxessState();

  @override
  List<Object?> get props => [];
}

final class FetchTaxessInitial extends FetchTaxessState {
  const FetchTaxessInitial();
}

final class FetchTaxessInProgress extends FetchTaxessState {
  const FetchTaxessInProgress();
}

final class FetchTaxessSuccess extends FetchTaxessState {
  const FetchTaxessSuccess({
    required this.taxes,
  });
  final List<TaxChargeModel> taxes;

  FetchTaxessSuccess copyWith({
    List<TaxChargeModel>? taxes,
  }) {
    return FetchTaxessSuccess(
      taxes: taxes ?? this.taxes,
    );
  }

  @override
  List<Object?> get props => [taxes];
}

final class FetchTaxessFailure extends FetchTaxessState {
  const FetchTaxessFailure({required this.message});
  final ApiException message;

  @override
  List<Object?> get props => [message];
}

class FetchTaxessCubit extends Cubit<FetchTaxessState> {
  FetchTaxessCubit() : super(const FetchTaxessInitial());

  final userRepository = UserRepository();

  Future<void> getTaxes() async {
    emit(const FetchTaxessInProgress());

    try {
      if (isClosed) return;

      final taxes = await userRepository.getTaxes();

      emit(
        FetchTaxessSuccess(
          taxes: taxes,
        ),
      );
    } on Exception catch (e) {
      if (isClosed) return;

      if (e is ApiException) {
        emit(FetchTaxessFailure(message: e));
      } else {
        emit(
          FetchTaxessFailure(
            message: ApiException(
              errorMessageKey: e.toString(),
            ),
          ),
        );
      }
    }
  }
}
