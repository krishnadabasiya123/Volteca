import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/product/models/category.dart';
import 'package:voltaca/features/product/repositories/category_repository.dart';

sealed class GetCategoryState extends Equatable {
  const GetCategoryState();

  @override
  List<Object?> get props => [];
}

final class GetCategoryInitial extends GetCategoryState {
  @override
  List<Object?> get props => [];
}

final class GetCategoryLoading extends GetCategoryState {
  @override
  List<Object?> get props => [];
}

final class GetCategorySuccess extends GetCategoryState {
  const GetCategorySuccess({required this.categories});
  final List<Category> categories;

  @override
  List<Object?> get props => [categories];
}

final class GetCategoryFailure extends GetCategoryState {
  const GetCategoryFailure({required this.error});

  final ApiException error;

  @override
  List<Object?> get props => [error];
}

class GetCategoryCubit extends Cubit<GetCategoryState> {
  GetCategoryCubit() : super(GetCategoryInitial());

  final _categoryRepository = CategoryRepository();

  Future<void> getCategories() async {
    emit(GetCategoryLoading());
    await Future.delayed(const Duration(seconds: 5));

    try {
      final categories = await _categoryRepository.getCategories();
      emit(GetCategorySuccess(categories: categories));
    } on Exception catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(GetCategoryFailure(error: e));
      } else {
        emit(GetCategoryFailure(error: ApiException(errorMessageKey: e.toString())));
      }
    }
  }
}
