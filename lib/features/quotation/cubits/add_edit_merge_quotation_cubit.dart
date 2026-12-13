import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/repositories/update_quotation_cart_repository.dart';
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
  const AddEditMergeQuotationSucess({
    required this.syncProduts,
    required this.nonSyncProducts,
    this.isLoading = false,
    this.isError = false,
    this.exception,
  });

  final List<Product> syncProduts;
  final List<Product> nonSyncProducts;
  final bool isLoading;
  final bool isError;
  final ApiException? exception;

  AddEditMergeQuotationSucess copyWith({
    List<Product>? syncProduts,
    List<Product>? nonSyncProducts,
    bool? isLoading,
    bool? isError,
    ApiException? exception,
  }) {
    return AddEditMergeQuotationSucess(
      syncProduts: syncProduts ?? this.syncProduts,
      nonSyncProducts: nonSyncProducts ?? this.nonSyncProducts,
      isLoading: isLoading ?? this.isLoading,
      isError: isError ?? this.isError,
      exception: exception,
    );
  }

  @override
  List<Object?> get props => [syncProduts, nonSyncProducts, isLoading, isError, exception];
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
        current.copyWith(
          nonSyncProducts: products,
          isError: false,
        ),
      );
    }
  }

  Future<List<Product>> _mergeWithHiveCart(List<Product> products, int? customerId) async {
    if (customerId == null || products.isEmpty) {
      return products.map((p) => p.copyWith(isSyncWithServer: false)).toList();
    }
    final cart = HiveUtils.instance.getQuotationCart(customerId: customerId);
    final updated = await updateQuotationCartDetailsInProduct(cart: cart, products: products);
    return updated.map((p) => p.copyWith(isSyncWithServer: false)).toList();
  }

  Future<void> getProductById({
    required List<int> productIds,
    required int quotaionId,
    int? customerId,
  }) async {
    final current = state is AddEditMergeQuotationSucess ? state as AddEditMergeQuotationSucess : null;

    var idsToFetch = productIds;
    var baseNonSync = const <Product>[];

    if (current != null) {
      final selectedSet = productIds.toSet();
      baseNonSync = await _mergeWithHiveCart(
        current.nonSyncProducts.where((p) => selectedSet.contains(p.id)).toList(),
        customerId,
      );
      final existingIds = {
        ...current.syncProduts.map((e) => e.id),
        ...baseNonSync.map((e) => e.id),
      };
      idsToFetch = productIds.where((id) => !existingIds.contains(id)).toSet().toList();

      if (idsToFetch.isEmpty) {
        emit(current.copyWith(nonSyncProducts: baseNonSync, isLoading: false, isError: false));
        return;
      }

      emit(current.copyWith(nonSyncProducts: baseNonSync, isLoading: true, isError: false));
    } else {
      if (productIds.isEmpty) {
        emit(const AddEditMergeQuotationSucess(syncProduts: [], nonSyncProducts: []));
        return;
      }
      emit(AddEditMergeQuotationLoading());
    }

    try {
      // Newly added cart products are not yet saved under [quotaionId] on the server,
      // so fetch them from catalog with `quotaionId: 0` when `current != null`.
      final result = await _quotationRepository.getProductsByIds(
        productIds: idsToFetch,
        quotaionId: current == null ? quotaionId : 0,
      );
      if (isClosed) return;

      if (current == null) {
        emit(AddEditMergeQuotationSucess(syncProduts: result, nonSyncProducts: const []));
      } else {
        final existingNonSyncIds = baseNonSync.map((e) => e.id).toSet();
        final newProducts = await _mergeWithHiveCart(
          result.where((p) => !existingNonSyncIds.contains(p.id)).toList(),
          customerId,
        );
        if (isClosed) return;

        emit(
          current.copyWith(
            nonSyncProducts: [...baseNonSync, ...newProducts],
            isLoading: false,
            isError: false,
          ),
        );
      }
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(
        current != null ? current.copyWith(nonSyncProducts: baseNonSync, isLoading: false, isError: true, exception: e) : AddEditMergeQuotationFaluire(exception: e),
      );
    } on Exception catch (e) {
      if (isClosed) return;
      final apiError = ApiException(errorMessageKey: e.toString());
      emit(
        current != null ? current.copyWith(nonSyncProducts: baseNonSync, isLoading: false, isError: true, exception: apiError) : AddEditMergeQuotationFaluire(exception: apiError),
      );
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
      current.copyWith(
        syncProduts: updateList(current.syncProduts),
        nonSyncProducts: updateList(current.nonSyncProducts),
        isError: false,
      ),
    );
  }

  void removeProductLocally({required int productId}) {
    if (state is! AddEditMergeQuotationSucess || isClosed) return;
    final current = state as AddEditMergeQuotationSucess;

    emit(
      current.copyWith(
        syncProduts: current.syncProduts.where((e) => e.id != productId).toList(),
        nonSyncProducts: current.nonSyncProducts.where((e) => e.id != productId).toList(),
        isError: false,
      ),
    );
  }

  void syncNonSyncProducts(Set<int> cartProductIds) {
    if (state is! AddEditMergeQuotationSucess || isClosed) return;
    final current = state as AddEditMergeQuotationSucess;
    final updated = current.nonSyncProducts.where((p) => cartProductIds.contains(p.id)).toList();
    if (updated.length == current.nonSyncProducts.length) return;

    emit(
      current.copyWith(
        nonSyncProducts: updated,
        isError: false,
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
