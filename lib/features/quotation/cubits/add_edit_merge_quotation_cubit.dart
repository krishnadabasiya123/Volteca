import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/quotation/models/cart/quotation_cart.dart';
import 'package:voltaca/features/quotation/repositories/quotation_repository.dart';

sealed class AddEditMergeQuotationState extends Equatable {
  const AddEditMergeQuotationState();

  @override
  List<Object?> get props => [];
}

final class AddEditMergeQuotationInitial extends AddEditMergeQuotationState {}

final class AddEditMergeQuotationLoading extends AddEditMergeQuotationState {
  @override
  List<Object?> get props => [];
}

final class AddEditMergeQuotationSucess extends AddEditMergeQuotationState {
  const AddEditMergeQuotationSucess({required this.syncProduts, required this.nonSyncProducts});
  final List<Product> syncProduts;
  final List<Product> nonSyncProducts;
  @override
  List<Object?> get props => [syncProduts, nonSyncProducts];
}

final class AddEditMergeQuotationFaluire extends AddEditMergeQuotationState {
  const AddEditMergeQuotationFaluire({required this.exception});
  final ApiException exception;
  @override
  List<Object?> get props => [exception];
}

class AddEditMergeQuotationCubit extends Cubit<AddEditMergeQuotationState> {
  AddEditMergeQuotationCubit() : super(AddEditMergeQuotationInitial());

  final QuotationRepository _quotationRepository = QuotationRepository();

  void initAddMode() {
    emit(const AddEditMergeQuotationSucess(syncProduts: [], nonSyncProducts: []));
  }

  void updateNonSyncProducts(List<Product> products) {
    if (state is AddEditMergeQuotationSucess) {
      final current = state as AddEditMergeQuotationSucess;
      emit(
        AddEditMergeQuotationSucess(
          syncProduts: current.syncProduts,
          nonSyncProducts: products,
        ),
      );
    }
  }

  Future<void> getProductById({
    // required List<int> productIds,
    required int quotaionId,
  }) async {
    emit(AddEditMergeQuotationLoading());
    try {
      final result = await _quotationRepository.getProductsByIds(quotationId: quotaionId);

      if (isClosed) return;
      emit(AddEditMergeQuotationSucess(syncProduts: result, nonSyncProducts: const []));
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(AddEditMergeQuotationFaluire(exception: e));
    } on Exception catch (e) {
      if (isClosed) return;
      emit(AddEditMergeQuotationFaluire(exception: ApiException(errorMessageKey: e.toString())));
    }
  }

  void updateProductLocally({required QuotationCartProduct item}) {
    if (state is! AddEditMergeQuotationSucess || isClosed) return;
    final current = state as AddEditMergeQuotationSucess;

    List<Product> updateList(List<Product> list) {
      return list.map((p) {
        if (p.id != item.productId) return p;
        return p.copyWith(
          quotationCartQty: item.qty,
          sellPrice: item.sellPrice,
          discount: item.discount,
        );
      }).toList();
    }

    emit(
      AddEditMergeQuotationSucess(
        syncProduts: updateList(current.syncProduts),
        nonSyncProducts: updateList(current.nonSyncProducts),
      ),
    );
  }

  void removeProductLocally({required int productId}) {
    if (state is! AddEditMergeQuotationSucess || isClosed) return;
    final current = state as AddEditMergeQuotationSucess;

    emit(
      AddEditMergeQuotationSucess(
        syncProduts: current.syncProduts.where((e) => e.id != productId).toList(),
        nonSyncProducts: current.nonSyncProducts.where((e) => e.id != productId).toList(),
      ),
    );
  }

  double getGrandTotal() {
    if (state is! AddEditMergeQuotationSucess) return 0;
    final current = state as AddEditMergeQuotationSucess;
    return [...current.syncProduts, ...current.nonSyncProducts].fold(
      0,
      (acc, p) => acc + (p.effectivePrice * p.quotationCartQty),
    );
  }
}
