import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/models/Cart/order_cart.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/repositories/product_repository.dart';
import 'package:voltaca/features/quotation/models/cart/quotation_cart.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';

sealed class GetProductState extends Equatable {
  const GetProductState();

  @override
  List<Object?> get props => [];
}

final class GetProductInitial extends GetProductState {
  @override
  List<Object?> get props => [];
}

final class GetProductLoading extends GetProductState {
  @override
  List<Object?> get props => [];
}

class GetProductSucess extends GetProductState {
  GetProductSucess({
    required this.products,
    required this.total,
    required this.searchQuery,
    this.customerId,
    this.categoryId = const [],
    this.brandId = const [],
    this.isError = false,
    this.isLoading = false,
    this.exception,
    this.isFromOrder = false,
    this.isFromQuotation = false,
  });
  final List<Product> products;
  final int total;
  final String searchQuery;
  List<int> categoryId;
  List<int> brandId;
  final bool isLoading;
  final bool isError;
  final ApiException? exception;
  final int? customerId;
  final bool isFromOrder;
  final bool isFromQuotation;

  GetProductSucess copyWith({
    List<Product>? products,
    int? total,
    String? searchQuery,
    List<int>? categoryId,
    List<int>? brandId,
    bool? isLoading,
    bool? isError,
    int? customerId,
    ApiException? Function()? exception,
    bool? isFromQuotation,
    bool? isFromOrder,
  }) {
    return GetProductSucess(
      products: products ?? this.products,
      total: total ?? this.total,
      searchQuery: searchQuery ?? this.searchQuery,
      categoryId: categoryId ?? this.categoryId,
      brandId: brandId ?? this.brandId,
      isLoading: isLoading ?? this.isLoading,
      isError: isError ?? this.isError,
      exception: exception != null ? exception() : this.exception,
      customerId: customerId ?? this.customerId,
      isFromOrder: isFromOrder ?? this.isFromOrder,
      isFromQuotation: isFromQuotation ?? this.isFromQuotation,
    );
  }

  @override
  List<Object?> get props => [
    products,
    categoryId,
    brandId,
    searchQuery,
    total,
    isLoading,
    isError,
    exception,
    customerId,
    isFromOrder,
    isFromQuotation,
  ];
}

class GetProductFailure extends GetProductState {
  const GetProductFailure({required this.exception});
  final ApiException exception;

  @override
  List<Object?> get props => [exception];
}

class GetProductCubit extends Cubit<GetProductState> {
  GetProductCubit() : super(GetProductInitial());

  final _productRepository = ProductRepository();

  List<Product> _mergeCartIntoProducts({
    required List<Product> products,
    required Object? cartData,
    required bool isFromOrder,
    required bool isFromQuotation,
    int? customerId,
  }) {
    if (cartData == null) return products;

    if (isFromQuotation && cartData is QuotationCartCustomer) {
      if (customerId != null && cartData.customerId != customerId) {
        return products;
      }
      final cartMap = {
        for (final item in cartData.products) item.productId: item,
      };
      return products.map((product) {
        final item = cartMap[product.id];
        if (item == null) return product;
        return product.copyWith(
          quotationCartQty: item.qty,
          sellPrice: item.sellPrice,
          discount: item.discount,
          tax: item.taxPercentage,
        );
      }).toList();
    }

    if (isFromOrder && cartData is OrderCartCustomer) {
      if (customerId != null && cartData.customerId != customerId) {
        return products;
      }
      final cartMap = {
        for (final item in cartData.products) item.productId: item,
      };
      return products.map((product) {
        final item = cartMap[product.id];
        if (item == null) return product;
        return product.copyWith(
          orderCartQty: item.qty,
          sellPrice: item.sellPrice,
          discount: item.discount,
          tax: item.taxPercentage,
        );
      }).toList();
    }

    return products;
  }

  Future<void> getProducts({
    required bool isFromOrder,
    required bool isFromQuotation,
    int? customerId,
    List<int> categoryId = const [],
    List<int> brandId = const [],
    String search = '',
    var cartData,
  }) async {
    emit(GetProductLoading());

    try {
      final value = await _productRepository.getProducts(
        limit: apiCallLimit,
        categoryId: categoryId,
        search: search,
        brandId: brandId,
        customerId: customerId,
        isFromOrder: isFromOrder,
        isFromQuotation: isFromQuotation,
      );

      final rawProducts = value['products'] as List<Product>;
      final mergedProducts = _mergeCartIntoProducts(
        products: rawProducts,
        cartData: cartData,
        isFromOrder: isFromOrder,
        isFromQuotation: isFromQuotation,
        customerId: customerId,
      );

      emit(
        GetProductSucess(
          products: mergedProducts,
          total: value['total'] as int,
          searchQuery: search,
          categoryId: categoryId,
          brandId: brandId,
          customerId: customerId,
          isFromOrder: isFromOrder,
          isFromQuotation: isFromQuotation,
        ),
      );
    } catch (e) {
      if (e is ApiException) {
        emit(GetProductFailure(exception: e));
      } else {
        emit(
          GetProductFailure(
            exception: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }

  bool isLoading() {
    if (state is GetProductSucess) {
      final currentState = state as GetProductSucess;
      return currentState.isLoading;
    }
    return false;
  }

  Future<void> fetchMoreProducts({Object? cartData}) async {
    if (state is GetProductSucess) {
      final currentState = state as GetProductSucess;
      if (currentState.isLoading) return;

      emit(
        currentState.copyWith(isLoading: true, isError: false),
      );
      try {
        final value = await _productRepository.getProducts(
          limit: apiCallLimit,
          offset: currentState.products.length,
          categoryId: currentState.categoryId,
          brandId: currentState.brandId,
          search: currentState.searchQuery,
          customerId: currentState.customerId,
          isFromOrder: currentState.isFromOrder,
          isFromQuotation: currentState.isFromQuotation,
        );
        final newProducts = value['products'] as List<Product>;
        final mergedNewProducts = _mergeCartIntoProducts(
          products: newProducts,
          cartData: cartData,
          isFromOrder: currentState.isFromOrder,
          isFromQuotation: currentState.isFromQuotation,
          customerId: currentState.customerId,
        );
        emit(
          currentState.copyWith(
            products: [...currentState.products, ...mergedNewProducts],
            total: value['total'] as int,
            isLoading: false,
            isError: false,
          ),
        );
      } catch (e) {
        if (e is ApiException) {
          emit(
            currentState.copyWith(
              isError: true,
              isLoading: false,
              exception: () => e,
            ),
          );
        } else {
          emit(
            currentState.copyWith(
              isError: true,
              isLoading: false,
              exception: () => ApiException(errorMessageKey: e.toString()),
            ),
          );
        }
      }
    }
  }

  void updateQuotationCartProductQtyLocally({
    required int customerId,
    required QuotationCartProduct item,
  }) {
    if (state is! GetProductSucess || isClosed) return;

    final currentState = state as GetProductSucess;
    if (currentState.customerId != customerId) return;

    final index = currentState.products.indexWhere((e) => e.id == item.productId);
    if (index == -1) return;

    final updatedProducts = List<Product>.from(currentState.products);
    updatedProducts[index] = updatedProducts[index].copyWith(
      quotationCartQty: item.qty <= 0 ? 0 : item.qty,
      sellPrice: item.sellPrice,
      discount: item.discount,
      tax: item.taxPercentage,
    );

    emit(currentState.copyWith(products: updatedProducts));
  }

  void removeProductQuotationQty({
    required int customerId,
    required int productId,
  }) {
    if (state is! GetProductSucess || isClosed) return;

    final currentState = state as GetProductSucess;
    if (currentState.customerId != customerId) return;

    final index = currentState.products.indexWhere((e) => e.id == productId);
    if (index == -1) return;

    final updatedProducts = List<Product>.from(currentState.products);
    updatedProducts[index] = updatedProducts[index].copyWith(quotationCartQty: 0, sellPrice: 0, discount: 0, tax: TaxChargeModel.empty());

    emit(currentState.copyWith(products: updatedProducts));
  }

  bool hasMoreProducts() {
    if (state is GetProductSucess) {
      final s = state as GetProductSucess;
      return s.total > s.products.length;
    }
    return false;
  }

  List<Product> getProductsForCart({required List<int> productIds}) {
    if (state is GetProductSucess) {
      final idSet = productIds.toSet();
      return (state as GetProductSucess).products.where((e) => idSet.contains(e.id)).toList();
    }
    return const [];
  }

  Future<void> clearAllQuotationDetails({required int customerId}) async {
    if (state is! GetProductSucess || isClosed) return;
    final currentState = state as GetProductSucess;
    if (currentState.customerId != customerId) return;
    final updatedProducts = currentState.products.map((e) => e.copyWith(quotationCartQty: 0, sellPrice: 0, discount: 0, tax: TaxChargeModel.empty())).toList();
    emit(currentState.copyWith(products: updatedProducts));
  }

  // for order

  void updateOrderCartProductQtyLocally({
    required int customerId,
    required OrderCartProduct item,
  }) {
    if (state is! GetProductSucess || isClosed) return;

    final currentState = state as GetProductSucess;
    if (currentState.customerId != customerId) return;

    final index = currentState.products.indexWhere((e) => e.id == item.productId);
    if (index == -1) return;

    final updatedProducts = List<Product>.from(currentState.products);
    updatedProducts[index] = updatedProducts[index].copyWith(
      orderCartQty: item.qty <= 0 ? 0 : item.qty,
      sellPrice: item.sellPrice,
      discount: item.discount,
      tax: item.taxPercentage,
    );

    emit(currentState.copyWith(products: updatedProducts));
  }

  void removeProductOrderQty({
    required int customerId,
    required int productId,
  }) {
    if (state is! GetProductSucess || isClosed) return;

    final currentState = state as GetProductSucess;
    if (currentState.customerId != customerId) return;

    final index = currentState.products.indexWhere((e) => e.id == productId);
    if (index == -1) return;

    final updatedProducts = List<Product>.from(currentState.products);
    updatedProducts[index] = updatedProducts[index].copyWith(orderCartQty: 0, sellPrice: 0, discount: 0, tax: TaxChargeModel.empty());

    emit(currentState.copyWith(products: updatedProducts));
  }

  Future<void> clearAllOrderDetails({required int customerId}) async {
    if (state is! GetProductSucess || isClosed) return;
    final currentState = state as GetProductSucess;
    if (currentState.customerId != customerId) return;
    final updatedProducts = currentState.products.map((e) => e.copyWith(orderCartQty: 0, sellPrice: 0, discount: 0, tax: TaxChargeModel.empty())).toList();
    emit(currentState.copyWith(products: updatedProducts));
  }

  void updateAvailableStockLocally({required OrderModel order}) {
    if (state is! GetProductSucess) return;
    final currentState = state as GetProductSucess;

    // Map: productId -> OrderItemModel
    final orderItemsByProductId = {
      for (final item in order.items) item.productId: item,
    };

    var hasChanges = false;
    final updatedProducts = currentState.products.map((product) {
      final orderedItem = orderItemsByProductId[product.id];
      if (orderedItem == null) return product;

      hasChanges = true;
      // Jo server response ma item.product.availableStock already updated aavtu hoy:
      return product.copyWith(
        availableStock: orderedItem.product.availableStock,
      );

      // Athva jo locally minus karvu hoy (server already minus na kartu hoy to):
      // final nextStock = (product.availableStock - orderedItem.qty).clamp(0, double.infinity);
      // return product.copyWith(availableStock: nextStock);
    }).toList();

    if (hasChanges) {
      emit(currentState.copyWith(products: updatedProducts));
    }
  }

  void restoreAvailableStockLocally({required OrderModel order}) {
    if (state is! GetProductSucess) return;
    final currentState = state as GetProductSucess;

    final restoredQtyByProductId = <int, num>{};
    for (final item in order.items) {
      restoredQtyByProductId[item.productId] = (restoredQtyByProductId[item.productId] ?? 0) + item.qty;
    }

    var hasChanges = false;
    final updatedProducts = currentState.products.map((product) {
      final addBackQty = restoredQtyByProductId[product.id];
      if (addBackQty == null) return product;
      hasChanges = true;
      return product.copyWith(
        availableStock: product.availableStock + addBackQty,
      );
    }).toList();

    if (hasChanges) {
      emit(currentState.copyWith(products: updatedProducts));
    }
  }
}
