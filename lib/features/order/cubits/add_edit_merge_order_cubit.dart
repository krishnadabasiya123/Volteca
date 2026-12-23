import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/models/Cart/order_cart.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/order/repositories/order_repository.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/repositories/update_order_cart_repository.dart';

sealed class AddEditMergeOrderState extends Equatable {
  const AddEditMergeOrderState();

  @override
  List<Object?> get props => [];
}

final class AddEditMergeOrderInitial extends AddEditMergeOrderState {}

final class AddEditMergeOrderLoading extends AddEditMergeOrderState {
  @override
  List<Object?> get props => [];
}

final class AddEditMergeOrderSucess extends AddEditMergeOrderState {
  const AddEditMergeOrderSucess({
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

  AddEditMergeOrderSucess copyWith({
    List<Product>? syncProduts,
    List<Product>? nonSyncProducts,
    bool? isLoading,
    bool? isError,
    ApiException? exception,
  }) {
    return AddEditMergeOrderSucess(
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

final class AddEditMergeOrderFaluire extends AddEditMergeOrderState {
  const AddEditMergeOrderFaluire({required this.exception});
  final ApiException exception;
  @override
  List<Object?> get props => [exception];
}

class AddEditMergeOrderCubit extends Cubit<AddEditMergeOrderState> {
  AddEditMergeOrderCubit() : super(AddEditMergeOrderInitial());

  final OrderRepository _orderRepository = OrderRepository();

  void initAddMode() {
    emit(const AddEditMergeOrderSucess(syncProduts: [], nonSyncProducts: []));
  }

  void updateNonSyncProducts(List<Product> products) {
    if (state is AddEditMergeOrderSucess) {
      final current = state as AddEditMergeOrderSucess;
      emit(
        current.copyWith(
          nonSyncProducts: products,
          isError: false,
        ),
      );
    }
  }

  Future<List<Product>> _mergeWithCart(List<Product> products, OrderCartCustomer? cart) async {
    if (cart == null || products.isEmpty) {
      return products.map((p) => p.copyWith(isSyncWithServer: false)).toList();
    }
    final updated = await updateOrderCartDetailsInProduct(cart: cart, products: products);
    return updated.map((p) => p.copyWith(isSyncWithServer: false)).toList();
  }

  Future<void> getOrderProductById({
    required List<int> productIds,
    required int orderId,
    int quotationId = 0,
    int? customerId,
    OrderCartCustomer? cart,
  }) async {
    final current = state is AddEditMergeOrderSucess ? state as AddEditMergeOrderSucess : null;

    var idsToFetch = productIds;
    var baseNonSync = const <Product>[];

    if (current != null) {
      baseNonSync = current.nonSyncProducts;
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
        emit(const AddEditMergeOrderSucess(syncProduts: [], nonSyncProducts: []));
        return;
      }
      emit(AddEditMergeOrderLoading());
    }

    try {
      // Newly added cart products are not yet saved under [quotaionId] on the server,
      // so fetch them from catalog with `quotaionId: 0` when `current != null`.
      final result = await _orderRepository.getOrderProductsByIds(
        productIds: idsToFetch,
        orderId: current == null ? orderId : 0,
      );
      if (isClosed) return;

      if (current == null) {
        if (quotationId > 0) {
          emit(AddEditMergeOrderSucess(syncProduts: const [], nonSyncProducts: result));
        } else {
          emit(AddEditMergeOrderSucess(syncProduts: result, nonSyncProducts: const []));
        }
      } else {
        final existingNonSyncIds = baseNonSync.map((e) => e.id).toSet();
        final newProducts = await _mergeWithCart(
          result.where((p) => !existingNonSyncIds.contains(p.id)).toList(),
          cart,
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
        current != null ? current.copyWith(nonSyncProducts: baseNonSync, isLoading: false, isError: true, exception: e) : AddEditMergeOrderFaluire(exception: e),
      );
    } on Exception catch (e) {
      if (isClosed) return;
      final apiError = ApiException(errorMessageKey: e.toString());
      emit(
        current != null ? current.copyWith(nonSyncProducts: baseNonSync, isLoading: false, isError: true, exception: apiError) : AddEditMergeOrderFaluire(exception: apiError),
      );
    }
  }

  void updateProductLocally({required OrderCartProduct item}) {
    if (state is! AddEditMergeOrderSucess || isClosed) return;
    final current = state as AddEditMergeOrderSucess;

    List<Product> updateList(List<Product> list) {
      return list.map((p) {
        if (p.id != item.productId) return p;
        return p.copyWith(
          orderCartQty: item.qty,
          sellPrice: item.sellPrice,
          discount: item.discount,
          tax: item.taxPercentage,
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

  /// Syncs `availableStock` from the server's updated [order] into local lists
  /// so reopening the qty sheet shows the latest remaining stock.
  void updateAvailableStockLocally({required OrderModel order}) {
    if (state is! AddEditMergeOrderSucess || isClosed) return;
    final current = state as AddEditMergeOrderSucess;

    final stockByProductId = {
      for (final item in order.items) item.productId: item.product.availableStock,
    };

    List<Product> updateList(List<Product> list) {
      return list.map((p) {
        final nextStock = stockByProductId[p.id];
        if (nextStock == null) return p;
        return p.copyWith(availableStock: nextStock);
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
    if (state is! AddEditMergeOrderSucess || isClosed) return;
    final current = state as AddEditMergeOrderSucess;

    emit(
      current.copyWith(
        syncProduts: current.syncProduts.where((e) => e.id != productId).toList(),
        nonSyncProducts: current.nonSyncProducts.where((e) => e.id != productId).toList(),
        isError: false,
      ),
    );
  }

  void syncNonSyncProducts(Set<int> cartProductIds) {
    if (state is! AddEditMergeOrderSucess || isClosed) return;
    final current = state as AddEditMergeOrderSucess;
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
    if (state is! AddEditMergeOrderSucess) return 0;
    final current = state as AddEditMergeOrderSucess;
    return [...current.syncProduts, ...current.nonSyncProducts].fold(
      0,
      (acc, p) => acc + (p.effectivePrice * p.orderCartQty),
    );
  }

  int getItemCount() {
    if (state is! AddEditMergeOrderSucess) return 0;
    final current = state as AddEditMergeOrderSucess;
    return current.syncProduts.length + current.nonSyncProducts.length;
  }

  double getItemsSubtotal() {
    if (state is! AddEditMergeOrderSucess) return 0;
    final current = state as AddEditMergeOrderSucess;
    return [...current.syncProduts, ...current.nonSyncProducts].fold<double>(
      0,
      (sum, item) => sum + (item.effectivePrice * item.orderCartQty),
    );
  }

  double getOrderTotal() {
    return getItemsSubtotal();
  }
}
