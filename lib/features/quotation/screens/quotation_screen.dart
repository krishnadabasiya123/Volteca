import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/quotation/cubits/get_quotation_cubit.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/widgets/delete_quotation_dialogue.dart';
import 'package:voltaca/features/quotation/widgets/quotation_card.dart';
import 'package:voltaca/features/quotation/widgets/quotation_pdf_option_dialogue.dart';
import 'package:voltaca/features/quotation/widgets/quotation_status_sheet.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/extensions/scroll_extensions.dart';
import 'package:voltaca/utils/extensions/search_extensions.dart';

class QuotationScreen extends StatefulWidget {
  const QuotationScreen({
    super.key,
  });

  @override
  State<QuotationScreen> createState() => _QuotationScreenState();
}

class _QuotationScreenState extends State<QuotationScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _seachFocusNode = FocusNode();

  @override
  void initState() {
    _scrollController.addListener(_onScroll);
    _searchController.addDebouncedListener((text) {
      if (!_seachFocusNode.hasFocus) return;
      fetchQuotations(searchText: text);
    });

    super.initState();
  }

  Future<void> fetchQuotations({String? searchText}) async {
    context.read<GetQuotationCubit>().getQuotations(search: searchText ?? '', companyId: '');
  }

  void _onScroll() {
    _scrollController.addEndListener(
      () {
        final cubit = context.read<GetQuotationCubit>();
        if (cubit.hasMoreQuotations()) {
          cubit.fetchMoreQuotations();
        }
      },
    );
  }

  Future<void> refresh() async {
    _seachFocusNode.unfocus();
    _searchController.clear();
    await fetchQuotations();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController
      ..removeDebouncedListener()
      ..dispose();
    _seachFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // SalesFilterBar(
        //   searchController: _searchController,
        //   searchHint: AppLabels.searchQuotationHint.tr,
        //   statuses: QuotationStatus.values.map((e) => e.label).toList(),
        //   selectedStatuses: _selectedStatuses,
        //   activeColor: Colors.orange,
        //   onSearchChanged: (value) => setState(() => _searchQuery = value),
        //   onStatusesChanged: (statuses) => setState(() => _selectedStatuses = statuses),
        // ),
        // 10.rhSizedBox(context),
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
                        _scrollController.animateTo(_scrollController.position.maxScrollExtent + 50, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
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
                          // initiallyExpanded: index == 0,
                          onStatusTap: () => showQuotationStatusSheet(
                            context,
                            quotationId: item.id,
                            currentStatus: item.quotationStatus,
                          ),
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
                              arguments: {'quotation': item},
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
