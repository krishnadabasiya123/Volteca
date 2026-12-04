import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/cubits/user_detail_cubit.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/commons/widgets/filter_icon.dart';
import 'package:voltaca/commons/widgets/theme_toggle_widget.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/product/cubits/get_product_cubit.dart';
import 'package:voltaca/features/product/widgets/product_card.dart';
import 'package:voltaca/features/product/widgets/product_filter_bottom_sheet.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/extensions/scroll_extensions.dart';
import 'package:voltaca/utils/extensions/search_extensions.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({
    super.key,
    this.showAddButton = true,
  });

  final bool showAddButton;

  @override
  State<ProductScreen> createState() => _ProductScreenState();

  static Widget route() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<GetProductCubit>(
          create: (context) => GetProductCubit(),
        ),
      ],
      child: const ProductScreen(),
    );
  }
}

class _ProductScreenState extends State<ProductScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();

  late final bool _showAddButton;
  bool _isFilterApplied = false;
  List<int> selectedCategoryIds = [];
  List<int> selectedBrandIds = [];

  @override
  void initState() {
    super.initState();
    fetchProducts();

    _scrollController.addListener(_onScroll);
    _searchController.addDebouncedListener((text) {
      if (!_searchFocusNode.hasFocus) return;
      fetchProducts();
    });
    final args = Get.arguments;
    _showAddButton = args is Map && args['showAddButton'] is bool ? args['showAddButton'] as bool : widget.showAddButton;
  }

  Future<void> refresh({int? branchId}) async {
    if (branchId != null) {
      setState(() {
        _isFilterApplied = false;
        selectedCategoryIds = [];
        selectedBrandIds = [];
      });
      _searchFocusNode.unfocus();
      _searchController.clear();

      await fetchProducts();
    }
  }

  void _onScroll() {
    _scrollController.addEndListener(() {
      final cubit = context.read<GetProductCubit>();
      if (cubit.hasMoreProducts()) {
        cubit.fetchMoreProducts();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.removeDebouncedListener();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> fetchProducts() async {
    final state = context.read<UserDetailsCubit>().state;
    if (state is UserDetailsSuccess) {
      try {
        context.read<GetProductCubit>().getProducts(
          categoryId: selectedCategoryIds,
          brandId: selectedBrandIds,
          search: _searchController.text.trim(),
        );
      } catch (e) {
        log('error fetchProducts $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const CustomAppBar(
        title: AppLabels.product,
        actions: [
          Center(child: ThemeToggleWidget()),
        ],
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
        ],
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
          return GridView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: products.length,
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
              final product = products[index];
              return ProductCard(
                product: product,
                index: index,
                showAddButton: _showAddButton,
                onTap: () {
                  HapticFeedback.lightImpact();
                  Get.toNamed<void>(
                    Routes.productDetailScreen,
                    arguments: {
                      'product': product,
                    },
                  );
                },
              );
            },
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
        itemCount: crossAxisCount * 3,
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
          return Container(
            decoration: BoxDecoration(
              color: context.scheme.surface,
              borderRadius: BorderRadius.circular(12.rh(context)),
              border: Border.all(
                color: context.scheme.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // IMAGE Section — matches ProductCard inset rounded container
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(6.rw(context), 6.rh(context), 6.rw(context), 0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10.rh(context)),
                      child: Skeleton.leaf(
                        child: Container(
                          width: double.infinity,
                          height: double.infinity,
                          color: context.scheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                  ),
                ),

                // CONTENT Section — Name, Category, Price (+ Unit), Add button
                Padding(
                  padding: EdgeInsets.fromLTRB(9.rw(context), 7.rh(context), 9.rw(context), 8.rh(context)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Sample Product Name',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.25,
                        ),
                        maxLines: 2,
                      ),
                      2.rhSizedBox(context),
                      const Text(
                        'Electronics',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                        ),
                        maxLines: 1,
                      ),
                      5.rhSizedBox(context),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '₹1,500',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                          ),
                          Skeleton.leaf(
                            child: Container(
                              width: 36.rw(context),
                              height: 17.rh(context),
                              decoration: BoxDecoration(
                                color: context.scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(6.rh(context)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_showAddButton) ...[
                        6.rhSizedBox(context),
                        Skeleton.leaf(
                          child: Container(
                            width: double.infinity,
                            height: 30,
                            decoration: BoxDecoration(
                              color: context.scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(10.rh(context)),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
