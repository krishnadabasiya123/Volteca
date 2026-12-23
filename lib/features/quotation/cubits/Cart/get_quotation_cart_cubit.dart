import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/quotation/models/cart/quotation_cart.dart';
import 'package:voltaca/features/quotation/repositories/Cart/quotation_cart_repository.dart';

sealed class GetQuotationCartState extends Equatable {
  const GetQuotationCartState();

  @override
  List<Object?> get props => [];
}

final class GetQuotationCartInitial extends GetQuotationCartState {
  @override
  List<Object?> get props => [];
}

final class GetQuotationCartLoading extends GetQuotationCartState {
  @override
  List<Object?> get props => [];
}

final class GetQuotationCartSuccess extends GetQuotationCartState {
  const GetQuotationCartSuccess({required this.cart});

  final QuotationCartCustomer cart;

  @override
  List<Object?> get props => [cart];
}

final class GetQuotationCartFailure extends GetQuotationCartState {
  const GetQuotationCartFailure({required this.exception});

  final ApiException exception;

  @override
  List<Object?> get props => [exception];
}

class GetQuotationCartCubit extends Cubit<GetQuotationCartState> {
  GetQuotationCartCubit() : super(GetQuotationCartInitial());

  final QuotationCartRepository _quotationCartRepository = QuotationCartRepository();

  Future<void> getQuotationCart({required int customerId}) async {
    emit(GetQuotationCartLoading());
    try {
      final result = await _quotationCartRepository.getQuotationCartByCustomer(
        customerId: customerId,
      );
      if (isClosed) return;
      emit(
        GetQuotationCartSuccess(
          cart: result,
        ),
      );
    } on ApiException catch (e) {
      if (isClosed) return;
      emit(GetQuotationCartFailure(exception: e));
    } on Exception catch (e) {
      if (isClosed) return;
      emit(
        GetQuotationCartFailure(
          exception: ApiException(errorMessageKey: e.toString()),
        ),
      );
    }
  }

  void updateQuantity({
    required int customerId,
    required QuotationCartProduct item,
  }) {
    if (state is! GetQuotationCartSuccess || isClosed) return;

    final currentCart = (state as GetQuotationCartSuccess).cart;

    if (currentCart.customerId != customerId) return;

    final updatedProducts = List<QuotationCartProduct>.from(currentCart.products);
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
        QuotationCartProduct(productId: item.productId, qty: quantity, sellPrice: sellPrice, discount: item.discount, taxPercentage: item.taxPercentage),
      );
    }

    emit(
      GetQuotationCartSuccess(
        cart: currentCart.copyWith(products: updatedProducts),
      ),
    );
  }

  void removeProductLocally({
    required int customerId,
    required int productId,
  }) {
    if (state is! GetQuotationCartSuccess || isClosed) return;
    final currentCart = (state as GetQuotationCartSuccess).cart;

    final updatedProducts = currentCart.products.where((p) => p.productId != productId).toList();
    emit(
      GetQuotationCartSuccess(
        cart: currentCart.copyWith(products: updatedProducts),
      ),
    );
  }

  void clearCartLocally({required int customerId}) {
    if (state is! GetQuotationCartSuccess || isClosed) return;
    final currentCart = (state as GetQuotationCartSuccess).cart;
    if (currentCart.customerId != customerId) return;

    emit(
      GetQuotationCartSuccess(
        cart: currentCart.copyWith(products: const []),
      ),
    );
  }
}
