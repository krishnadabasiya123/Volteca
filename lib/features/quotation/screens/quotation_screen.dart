import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/cubits/user_detail_cubit.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/quotation/cubits/get_quotation_cubit.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/models/enums/quotation_status.dart';
import 'package:voltaca/features/quotation/widgets/convert_to_order_sheet.dart';
import 'package:voltaca/features/quotation/widgets/delete_quotation_dialogue.dart';
import 'package:voltaca/features/quotation/widgets/quotation_card.dart';
import 'package:voltaca/features/quotation/widgets/quotation_pdf_option_dialogue.dart';
import 'package:voltaca/features/quotation/widgets/quotation_status_sheet.dart';
import 'package:voltaca/features/sales/widgets/sales_filter_bar.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/extensions/scroll_extensions.dart';
import 'package:voltaca/utils/extensions/search_extensions.dart';

class QuotationScreen extends StatefulWidget {
  const QuotationScreen({
    this.onConvertToOrderSuccess,
    super.key,
  });

  final VoidCallback? onConvertToOrderSuccess;

  @override
  State<QuotationScreen> createState() => _QuotationScreenState();
}

class _QuotationScreenState extends State<QuotationScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _seachFocusNode = FocusNode();
  late final ValueNotifier<Set<String>> _selectedStatuses;

  Set<String> _defaultStatuses() => {
    QuotationStatus.inprogress.label,
  };

  @override
  void initState() {
    _selectedStatuses = ValueNotifier<Set<String>>(_defaultStatuses());
    _scrollController.addEndListener(
      () {
        final cubit = context.read<GetQuotationCubit>();
        if (cubit.hasMoreQuotations() && !cubit.isLoading()) {
          cubit.fetchMoreQuotations();
        }
      },
    );
    _searchController.addDebouncedListener((text) {
      if (!_seachFocusNode.hasFocus) return;
      fetchQuotations(searchText: text);
    });

    super.initState();
  }

  List<String> _selectedStatusKeys() {
    final selected = _selectedStatuses.value;
    return QuotationStatus.values.where((s) => selected.contains(s.label)).map((s) => s.key).toList();
  }

  Future<void> fetchQuotations({String? searchText}) async {
    context.read<GetQuotationCubit>().getQuotations(
      search: searchText ?? _searchController.text,
      companyId: '',
      quotationStatuses: _selectedStatusKeys(),
    );
  }

  Future<void> refresh() async {
    _seachFocusNode.unfocus();
    _searchController.clear();
    _selectedStatuses.value = _defaultStatuses();
    await fetchQuotations();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController
      ..removeDebouncedListener()
      ..dispose();
    _seachFocusNode.dispose();
    _selectedStatuses.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserDetailsCubit, UserDetailsState>(
      builder: (context, userState) {
        final isLoading = userState is UserDetailsInProgress;
        return Skeletonizer(
          enabled: isLoading,
          child: Column(
            children: [
              ValueListenableBuilder<Set<String>>(
                valueListenable: _selectedStatuses,
                builder: (context, selectedStatuses, _) {
                  return SalesFilterBar(
                    searchController: _searchController,
                    focusNode: _seachFocusNode,
                    searchHint: AppLabels.searchQuotationHint.tr,
                    statuses: QuotationStatus.values.map((e) => e.label).toList(),
                    selectedStatuses: selectedStatuses,
                    defaultStatuses: _defaultStatuses(),
                    activeColor: context.primary,
                    onSearchChanged: (_) {},
                    onStatusesChanged: (statuses) {
                      final isUnchanged = statuses.length == selectedStatuses.length && statuses.containsAll(selectedStatuses);
                      if (isUnchanged) return;

                      _selectedStatuses.value = statuses;
                      fetchQuotations();
                    },
                  );
                },
              ),
              4.rhSizedBox(context),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: refresh,
                  child: BlocConsumer<GetQuotationCubit, GetQuotationState>(
                    listener: (context, state) {
                      if (state is GetQuotationSuccess) {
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
                      if (state is GetQuotationInitial || state is GetQuotationLoading) {
                        return Skeletonizer(
                          child: _buildQuotationLoadingSkeletonizer(
                            count: 6,
                            padding: EdgeInsets.symmetric(horizontal: 12.rw(context)),
                          ),
                        );
                      }

                      if (state is GetQuotationError) {
                        return Center(
                          child: CustomErrorWidget(
                            title: state.error.errorMessageKey.tr,
                            errorType: state.error.type,
                            retry: ErrorRetry(
                              onRetry: fetchQuotations,
                            ),
                          ),
                        );
                      }

                      if (state is GetQuotationSuccess) {
                        final quotations = state.quotations;

                        if (quotations.isEmpty) {
                          return Center(
                            child: CustomErrorWidget(
                              errorType: CustomErrorType.noDataFound,
                              title: AppLabels.noQuotationFound.tr,
                              retry: ErrorRetry(onRetry: fetchQuotations),
                            ),
                          );
                        }
                        return ListView.builder(
                          controller: _scrollController,
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            12.rw(context),
                            2.rh(context),
                            12.rw(context),
                            100.rh(context),
                          ),
                          itemCount: quotations.length + (state.isLoading ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= quotations.length) {
                              return Skeletonizer(
                                child: _buildQuotationLoadingSkeletonizer(
                                  count: 2,
                                  padding: EdgeInsets.zero,
                                ),
                              );
                            }

                            final item = quotations[index];

                            return Padding(
                              padding: EdgeInsets.only(bottom: 10.rh(context)),
                              child: QuotationCard(
                                quotation: item,
                                actionShow: true,
                                // initiallyExpanded: index == 0,
                                onStatusTap: item.quotationStatus == QuotationStatus.done
                                    ? null
                                    : () => showQuotationStatusSheet(
                                        context,
                                        quotationId: item.id,
                                        currentStatus: item.quotationStatus,
                                      ),
                                onConvertToOrder: () async {
                                  final selectedProducts = await showConvertToOrderSheet(
                                    context,
                                    quotation: item,
                                  );
                                  if (selectedProducts == null || selectedProducts.isEmpty) return;
                                  final created = await Get.toNamed<dynamic>(
                                    Routes.addOrderScreen,
                                    arguments: {
                                      'isFromConvertOrder': true,
                                      //'customer': item.customerModel,
                                      'quotation': item,
                                      'products': selectedProducts,
                                    },
                                  );
                                  if (created == true && mounted) {
                                    widget.onConvertToOrderSuccess?.call();
                                  }
                                },
                                onViewPdf: () async {
                                  final pdfType = await showQuotationPdfOptionDialogue(context);
                                  if (pdfType == null) return;
                                  Get.toNamed<void>(
                                    Routes.viewQuotationPdfScreen,
                                    arguments: {'pdfType': pdfType, 'quotationId': item.id},
                                  );
                                },
                                onView: () {
                                  Get.toNamed<void>(
                                    Routes.quotationDetailScreen,
                                    arguments: {'quotation': item, 'isShowAction': true},
                                  );
                                },
                                onEdit: item.isEditQuotation
                                    ? () {
                                        Get.toNamed<void>(
                                          Routes.addQuotationScreen,
                                          arguments: {'quotation': item, 'isEdit': true},
                                        );
                                      }
                                    : null,
                                onDelete: () {
                                  showQutationDeleteDialogue(context, quotationId: item.id);
                                },
                              ),
                            );
                          },
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuotationLoadingSkeletonizer({
    required int count,
    required EdgeInsets padding,
  }) {
    return Padding(
      padding: padding,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: count,
        separatorBuilder: (_, _) => 10.rhSizedBox(context),
        itemBuilder: (_, index) {
          return QuotationCard(
            quotation: Quotation.empty(),
          );
        },
      ),
    );
  }
}
