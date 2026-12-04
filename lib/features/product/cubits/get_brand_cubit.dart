import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/product/models/brand.dart';
import 'package:voltaca/features/product/repositories/brand_repository.dart';

sealed class GetBrandState extends Equatable {
  const GetBrandState();

  @override
  List<Object?> get props => [];
}

final class GetBrandInitial extends GetBrandState {
  @override
  List<Object?> get props => [];
}

final class GetBrandLoading extends GetBrandState {
  @override
  List<Object?> get props => [];
}

final class GetBrandSuccess extends GetBrandState {
  const GetBrandSuccess({required this.brands});
  final List<Brand> brands;

  @override
  List<Object?> get props => [brands];
}

final class GetBrandFailure extends GetBrandState {
  const GetBrandFailure({required this.error});

  final ApiException error;

  @override
  List<Object?> get props => [error];
}

class GetBrandCubit extends Cubit<GetBrandState> {
  GetBrandCubit() : super(GetBrandInitial());

  final _brandRepository = BrandRepository();

  Future<void> getBrand() async {
    emit(GetBrandLoading());
    await Future.delayed(const Duration(seconds: 5));
    try {
      final brands = await _brandRepository.getBrands();
      emit(GetBrandSuccess(brands: brands));
    } on Exception catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(GetBrandFailure(error: e));
      } else {
        emit(GetBrandFailure(error: ApiException(errorMessageKey: e.toString())));
      }
    }
  }
}
