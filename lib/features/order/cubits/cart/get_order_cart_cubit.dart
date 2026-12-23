import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/models/Cart/order_cart.dart';
import 'package:voltaca/features/order/repositories/order_cart_repository.dart';

sealed class GetOrderCartState extends Equatable {
  const GetOrderCartState();

  @override
  List<Object?> get props => [];
}

final class GetOrderCartInitial extends GetOrderCartState {
  @override
  List<Object?> get props => [];
}

final class GetOrderCartLoading extends GetOrderCartState {
  @override
  List<Object?> get props => [];
}

final class GetOrderCartSuccess extends GetOrderCartState {
  const GetOrderCartSuccess({required this.cart});

  final OrderCartCustomer cart;

  @override
  List<Object?> get props => [cart];
}

final class GetOrderCartFailure extends GetOrderCartState {
  const GetOrderCartFailure({required this.exception});

  final ApiException exception;

  @override
  List<Object?> get props => [exception];
}

class GetOrderCartCubit extends Cubit<GetOrderCartState> {
  GetOrderCartCubit() : super(GetOrderCartInitial());

  final OrderCartRepository _orderCartRepository = OrderCartRepository();

  Future<void> getOrderCart({required int customerId}) async {
    emit(GetOrderCartLoading());
    try {
      final result = await _orderCartRepository.getOrderCartByCustomer(
        customerId: customerId,
      );
      if (isClosed) return;
      emit(
        GetOrderCartSuccess(
          cart: result,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(GetOrderCartFailure(exception: e));
    } on Exception catch (e) {
      if (isClosed) return;
      emit(
        GetOrderCartFailure(
          exception: ApiException(errorMessageKey: e.toString()),
        ),
      );
    }
  }

  void updateQuantity({
    required int customerId,
    required OrderCartProduct item,
  }) {
    if (state is! GetOrderCartSuccess || isClosed) return;

    final currentCart = (state as GetOrderCartSuccess).cart;

    if (currentCart.customerId != customerId) return;

    final updatedProducts = List<OrderCartProduct>.from(currentCart.products);
    final index = updatedProducts.indexWhere((e) => e.productId == item.productId);
    final quantity = item.qty;
    final sellPrice = item.sellPrice;

    if (index != -1) {
      if (quantity <= 0) {
        updatedProducts.removeAt(index);
      } else {
        updatedProducts[index] = updatedProducts[index].copyWith(qty: quantity, sellPrice: sellPrice, discount: item.discount, taxPercentage: item.taxPercentage);
      }
    } else if (quantity > 0) {
      updatedProducts.add(
        OrderCartProduct(productId: item.productId, qty: quantity, sellPrice: sellPrice, discount: item.discount, taxPercentage: item.taxPercentage),
      );
    }

    emit(
      GetOrderCartSuccess(
        cart: currentCart.copyWith(products: updatedProducts),
      ),
    );
  }

  void removeProductLocally({
    required int customerId,
    required int productId,
  }) {
    if (state is! GetOrderCartSuccess || isClosed) return;
    final currentCart = (state as GetOrderCartSuccess).cart;

    final updatedProducts = currentCart.products.where((p) => p.productId != productId).toList();
    emit(
      GetOrderCartSuccess(
        cart: currentCart.copyWith(products: updatedProducts),
      ),
    );
  }

  void clearCartLocally({required int customerId}) {
    if (state is! GetOrderCartSuccess || isClosed) return;
    final currentCart = (state as GetOrderCartSuccess).cart;
    if (currentCart.customerId != customerId) return;

    emit(
      GetOrderCartSuccess(
        cart: currentCart.copyWith(products: const []),
      ),
    );
  }
}
