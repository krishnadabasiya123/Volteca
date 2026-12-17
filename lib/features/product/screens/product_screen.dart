import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/cubits/user_detail_cubit.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_dialog.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/commons/widgets/filter_icon.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/features/order/cubits/cart/get_order_cart_cubit.dart';
import 'package:voltaca/features/product/cubits/get_brand_cubit.dart';
import 'package:voltaca/features/product/cubits/get_category_cubit.dart';
import 'package:voltaca/features/product/cubits/get_product_cubit.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/widgets/clear_cart_dialogue.dart';
import 'package:voltaca/features/product/widgets/product_card.dart';
import 'package:voltaca/features/product/widgets/product_filter_bottom_sheet.dart';
import 'package:voltaca/features/quotation/cubits/Cart/get_quotation_cart_cubit.dart';
import 'package:voltaca/features/quotation/cubits/Cart/set_quotation_cart_cubit.dart';
import 'package:voltaca/features/quotation/widgets/quotation_cart_bottom_bar.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/extensions/scroll_extensions.dart';
import 'package:voltaca/utils/extensions/search_extensions.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({
    this.customer,
    super.key,
    this.showAddButton = true,
    this.isFromQuotation = false,
    this.isFromOrder = false,
    this.disabledProductIds = const <int>{},
  });

  final bool showAddButton;
  final bool isFromQuotation;
  final bool isFromOrder;
  final CustomerModel? customer;
  final Set<int> disabledProductIds;

  @override
  State<ProductScreen> createState() => _ProductScreenState();

  static Widget route() {
    final args = (Get.arguments as Map<String, dynamic>?) ?? {};
    final isFromQuotation = args['isFromQuotation'] as bool? ?? false;
    final isFromOrder = args['isFromOrder'] as bool? ?? false;
    final customer = args['customer'] as CustomerModel?;
    final disabledProductIds = (args['disabledProductIds'] as Iterable?)?.cast<int>().toSet() ?? <int>{};

    return MultiBlocProvider(
      providers: [
        // BlocProvider<GetProductCubit>(
        //   create: (context) => GetProductCubit(),
        // ),
        BlocProvider<SetQuotationCartCubit>(
          create: (context) => SetQuotationCartCubit(),
        ),
        BlocProvider<GetCategoryCubit>(
          create: (context) => GetCategoryCubit(),
        ),
        BlocProvider<GetBrandCubit>(
          create: (context) => GetBrandCubit(),
        ),
      ],
      child: ProductScreen(
        customer: customer,
        isFromQuotation: isFromQuotation,
        isFromOrder: isFromOrder,
        disabledProductIds: disabledProductIds,
      ),
    );
  }
}

class _ProductScreenState extends State<ProductScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();
  CustomerModel? customer;

  late final bool _showAddButton;
  bool _isFilterApplied = false;
  List<int> selectedCategoryIds = [];
  List<int> selectedBrandIds = [];

  @override
  void initState() {
    if (widget.isFromQuotation) {
      context.read<GetQuotationCartCubit>().getQuotationCart(
        customerId: widget.customer!.id,
      );
    } else if (widget.isFromOrder) {
      context.read<GetOrderCartCubit>().getOrderCart(
        customerId: widget.customer!.id,
      );
    }
    _scrollController.addEndListener(() {
      final cubit = context.read<GetProductCubit>();
      final cartData = getCartData();
      if (cubit.hasMoreProducts() && !cubit.isLoading()) {
        cubit.fetchMoreProducts(cartData: cartData);
      }
    });
    _searchController.addDebouncedListener((text) {
      if (!_searchFocusNode.hasFocus) return;
      fetchProducts();
    });
    fetchProducts();
    if (context.read<UserDetailsCubit>().state is UserDetailsSuccess) {
      context.read<GetCategoryCubit>().getCategories();
      context.read<GetBrandCubit>().getBrand();
    }
    final args = Get.arguments;
    _showAddButton = args is Map && args['showAddButton'] is bool ? args['showAddButton'] as bool : widget.showAddButton;
    super.initState();
  }

  Future<void> refresh() async {
    setState(() {
      _isFilterApplied = false;
      selectedCategoryIds = [];
      selectedBrandIds = [];
    });
    _searchFocusNode.unfocus();
    _searchController.clear();

    await fetchProducts();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.removeDebouncedListener();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Object? getCartData() {
    if (widget.isFromQuotation) {
      final cartState = context.read<GetQuotationCartCubit>().state;
      if (cartState is GetQuotationCartSuccess) {
        return cartState.cart;
      }
    } else if (widget.isFromOrder) {
      final cartState = context.read<GetOrderCartCubit>().state;
      if (cartState is GetOrderCartSuccess) {
        return cartState.cart;
      }
    }
    return null;
  }

  Future<void> fetchProducts() async {
    final state = context.read<UserDetailsCubit>().state;
    final cartData = getCartData();
    if (state is UserDetailsSuccess) {
      try {
        context.read<GetProductCubit>().getProducts(
          categoryId: selectedCategoryIds,
          brandId: selectedBrandIds,
          search: _searchController.text.trim(),
          customerId: widget.customer?.id,
          isFromOrder: widget.isFromOrder,
          isFromQuotation: widget.isFromQuotation,
          cartData: cartData,
        );
      } catch (e) {
        log('error fetchProducts $e');
      }
      // log('getAllQuotationCarts ${HiveUtils.instance.getAllQuotationCarts()}');
    }
  }

  List<int> _currentCartProductIds() {
    final customerId = widget.customer?.id;
    if (customerId == null) return const [];
    if (widget.isFromQuotation) {
      final state = context.read<GetQuotationCartCubit>().state;
      if (state is GetQuotationCartSuccess && state.cart.customerId == customerId) {
        return state.cart.products.map((e) => e.productId).toList();
      }
    } else if (widget.isFromOrder) {
      final state = context.read<GetOrderCartCubit>().state;
      if (state is GetOrderCartSuccess && state.cart.customerId == customerId) {
        return state.cart.products.map((e) => e.productId).toList();
      }
    }
    return const [];
  }

  Future<void> _handleBack() async {
    if (!widget.isFromQuotation && !widget.isFromOrder) {
      Get.back<void>();
      return;
    }

    final cartIds = _currentCartProductIds();
    if (cartIds.isEmpty) {
      Get.back<void>();
      return;
    }

    final shouldAdd = await showConfirmDialog(
      context: context,
      title: AppLabels.addSelectedItems.tr,
      message: AppLabels.addSelectedItemsDesc.tr,
      confirmText: AppLabels.add.tr,
      cancelText: AppLabels.discard.tr,
    );
    if (!mounted || shouldAdd == null) return;

    if (shouldAdd) {
      Get.back<List<int>>(result: cartIds);
    } else {
      Get.back<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: AppScaffold(
        appBar: CustomAppBar(
          title: AppLabels.product.tr,
          onTapBackButton: _handleBack,
          // actions: const [
          //   Center(child: ThemeToggleWidget()),
          // ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 12.rw(context), right: 12.rw(context), top: 10.rh(context)),
              child: Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      height: 48,
                      hintText: AppLabels.searchProductHint.tr,

                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 20.rh(context),
                        color: context.textSecondary,
                      ),
                      borderRadius: 16,
                    ),
                  ),
                  8.rwSizedBox(context),
                  SizedBox(
                    height: 48.rh(context),
                    width: 48.rh(context),
                    child: IconPill(
                      icon: Icons.tune_rounded,
                      label: AppLabels.filters.tr,
                      isActive: _isFilterApplied,
                      onTap: () async {
                        HapticFeedback.lightImpact();

                        final result = await showProductFilterBottomSheet(
                          context,
                          initialBrandIds: selectedBrandIds,
                          initialCategoryIds: selectedCategoryIds,
                        );

                        if (result == null) return;

                        setState(() {
                          selectedCategoryIds = List<int>.from(result['categoryIds'] as List<int>);

                          selectedBrandIds = List<int>.from(result['brandIds'] as List<int>);

                          _isFilterApplied = selectedCategoryIds.isNotEmpty || selectedBrandIds.isNotEmpty;
                        });

                        fetchProducts();
                      },
                    ),
                  ),
                ],
              ),
            ),
            10.rhSizedBox(context),

            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 10.rw(context),
                  right: 10.rw(context),
                ),
                child: _buildProductList(),
              ),
            ),
            if (widget.customer != null && (widget.isFromQuotation || widget.isFromOrder))
              // Builder(
              //   builder: (context) {
              //     final productState = context.watch<GetProductCubit>().state;
              //     if (productState is! GetProductSucess) {
              //       return const SizedBox.shrink();
              //     }
              //     if (widget.isFromQuotation) {
              //       final cartState = context.watch<GetQuotationCartCubit>().state;
              //       if (cartState is! GetQuotationCartSuccess || cartState.cart.customerId != widget.customer!.id) {
              //         return const SizedBox.shrink();
              //       }
              //       final cartProducts = cartState.cart.products;
              //       final productIds = cartProducts.map((e) => e.productId).toList();
              //       return QuotationCartBottomBar(
              //         itemCount: cartProducts.length,
              //         onTapCart: () {},
              //         onDone: () {
              //           Get.back<List<int>>(result: productIds);
              //         },
              //         onDelete: () {},
              //       );
              //     }
              //     if (widget.isFromOrder) {
              //       final orderCartState = context.watch<GetOrderCartCubit>().state;
              //       if (orderCartState is! GetOrderCartSuccess || orderCartState.cart.customerId != widget.customer!.id) {
              //         return const SizedBox.shrink();
              //       }
              //       final orderProducts = orderCartState.cart.products;
              //       final productIds = orderProducts.map((e) => e.productId).toList();
              //       final products = context.read<GetProductCubit>().getProductsForCart(productIds: productIds);
              //       return QuotationCartBottomBar(
              //         itemCount: orderProducts.length,
              //         onTapCart: () {},
              //         onDone: () {
              //           Get.back<List<Product>>(result: products);
              //         },
              //         onDelete: () {},
              //       );
              //     }
              //     return const SizedBox.shrink();
              //   },
              // ),
              Builder(
                builder: (context) {
                  final customerId = widget.customer?.id;
                  if (customerId == null || (!widget.isFromQuotation && !widget.isFromOrder)) {
                    return const SizedBox.shrink();
                  }

                  final isProductLoaded = context.select<GetProductCubit, bool>(
                    (cubit) => cubit.state is GetProductSucess,
                  );
                  if (!isProductLoaded) return const SizedBox.shrink();

                  // 1. Quotation Flow
                  if (widget.isFromQuotation) {
                    final productIds = context.select<GetQuotationCartCubit, List<int>?>(
                      (cubit) {
                        final state = cubit.state;
                        if (state is GetQuotationCartSuccess && state.cart.customerId == customerId) {
                          return state.cart.products.map((e) => e.productId).toList();
                        }
                        return null;
                      },
                    );

                    if (productIds == null) return const SizedBox.shrink();

                    return QuotationCartBottomBar(
                      itemCount: productIds.length,
                      onTapCart: () {},
                      onDone: () => Get.back<List<int>>(result: productIds),
                      onDelete: () {
                        showClearCartDialogue(
                          context,
                          customerId: customerId,
                          isFromQuotation: true,
                          isFromOrder: false,
                        );
                      },
                    );
                  }

                  // 2. Order Flow
                  final orderProductIds = context.select<GetOrderCartCubit, List<int>?>(
                    (cubit) {
                      final state = cubit.state;
                      if (state is GetOrderCartSuccess && state.cart.customerId == customerId) {
                        return state.cart.products.map((e) => e.productId).toList();
                      }
                      return null;
                    },
                  );

                  if (orderProductIds == null) return const SizedBox.shrink();

                  return QuotationCartBottomBar(
                    itemCount: orderProductIds.length,
                    onTapCart: () {},
                    onDone: () {
                      // final products = context.read<GetProductCubit>().getProductsForCart(
                      //   productIds: orderProductIds,
                      // );
                      Get.back<List<int>>(result: orderProductIds);
                    },
                    onDelete: () {
                      showClearCartDialogue(
                        context,
                        customerId: customerId,
                        isFromQuotation: false,
                        isFromOrder: true,
                      );
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductList() {
    final crossAxisCount = ResponsiveHelper.isTablet(context) ? (ResponsiveHelper.isLargeTablet(context) ? 4 : 3) : 2;
    return BlocConsumer<GetProductCubit, GetProductState>(
      listener: (context, state) {
        if (state is GetProductSucess) {
          if (state.isError) {
            context.showSnack(state.exception?.errorMessageKey.tr ?? 'error', type: AppSnackType.error);
          }
          if (state.isLoading) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_scrollController.hasClients) {
                _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
              }
            });
          }
        }
      },
      builder: (context, state) {
        if (state is GetProductInitial || state is GetProductLoading) {
          return _buildProductLoadingSkeletonizer(crossAxisCount);
        }

        if (state is GetProductFailure) {
          return CustomErrorWidget(
            title: state.exception.errorMessageKey.tr,
            errorType: state.exception.type,
            retry: ErrorRetry(
              onRetry: fetchProducts,
            ),
          );
        }

        if (state is GetProductSucess) {
          final products = state.products;
          if (products.isEmpty) {
            return CustomErrorWidget(
              errorType: CustomErrorType.noDataFound,
              title: AppLabels.noProductFound.tr,
              retry: ErrorRetry(onRetry: fetchProducts),
            );
          }
          return RefreshIndicator(
            onRefresh: refresh,
            child: GridView.builder(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              itemCount: products.length + (state.isLoading ? crossAxisCount : 0),
              padding: EdgeInsets.only(
                bottom: 5.rh(context),
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisExtent: 250.rh(context),
                crossAxisSpacing: 8.rw(context),
                mainAxisSpacing: 8.rh(context),
              ),
              itemBuilder: (context, index) {
                if (index >= products.length) {
                  return Skeletonizer(
                    child: ProductCard(
                      product: Product.empty(),
                      index: index,
                      showAddButton: _showAddButton,
                    ),
                  );
                }
                final product = products[index];
                final isAlreadyAdded = widget.disabledProductIds.contains(product.id);
                return ProductCard(
                  product: product,
                  index: index,
                  showAddButton: _showAddButton,
                  customer: widget.customer,
                  isFromQuotation: widget.isFromQuotation,
                  isFromOrder: widget.isFromOrder,
                  disableProduct: isAlreadyAdded,

                  onTap: () {
                    HapticFeedback.lightImpact();
                    Get.toNamed<void>(
                      Routes.productDetailScreen,
                      arguments: {
                        'product': product,
                        'customer': widget.customer,
                        'isFromQuotation': widget.isFromQuotation,
                        'isFromOrder': widget.isFromOrder,
                        'disableProduct': isAlreadyAdded,
                      },
                    );
                  },
                );
              },
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildProductLoadingSkeletonizer(int crossAxisCount) {
    return Skeletonizer(
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          bottom: 100.rh(context),
        ),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisExtent: 250.rh(context),
          crossAxisSpacing: 8.rw(context),
          mainAxisSpacing: 8.rh(context),
        ),
        itemCount: crossAxisCount * 4,
        itemBuilder: (context, index) {
          return ProductCard(
            product: Product.empty(),
            index: index,
            showAddButton: _showAddButton,
          );
        },
      ),
    );
  }
}
