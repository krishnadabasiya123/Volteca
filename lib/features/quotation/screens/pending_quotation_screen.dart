import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/quotation/cubits/get_quotation_cubit.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/models/enums/quotation_status.dart';
import 'package:voltaca/features/quotation/widgets/quotation_card.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/extensions/scroll_extensions.dart';

class PendingQuotationScreen extends StatefulWidget {
  const PendingQuotationScreen({super.key});

  static Widget route() {
    return BlocProvider<GetQuotationCubit>(
      create: (_) => GetQuotationCubit(),
      child: const PendingQuotationScreen(),
    );
  }

  @override
  State<PendingQuotationScreen> createState() => _PendingQuotationScreenState();
}

class _PendingQuotationScreenState extends State<PendingQuotationScreen> {
  final ScrollController _scrollController = ScrollController();

  static final List<String> _pendingStatuses = [
    QuotationStatus.inprogress.key,
    QuotationStatus.hold.key,
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addEndListener(() {
      final cubit = context.read<GetQuotationCubit>();
      if (cubit.hasMoreQuotations() && !cubit.isLoading()) {
        cubit.fetchMoreQuotations();
      }
    });
    fetchPendingQuotations();
  }

  Future<void> fetchPendingQuotations() async {
    context.read<GetQuotationCubit>().getQuotations(
      companyId: '',
      quotationStatuses: _pendingStatuses,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const CustomAppBar(
        title: AppLabels.pendingQutoation,
      ),
      body: RefreshIndicator(
        onRefresh: fetchPendingQuotations,
        child: BlocConsumer<GetQuotationCubit, GetQuotationState>(
          listener: (context, state) {
            if (state is GetQuotationSuccess) {
              if (state.isError) {
                context.showSnack(
                  state.exception?.errorMessageKey.tr ?? 'error',
                  type: AppSnackType.error,
                );
              }
              if (state.isLoading) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_scrollController.hasClients) {
                    _scrollController.animateTo(
                      _scrollController.position.maxScrollExtent,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                });
              }
            }
          },
          builder: (context, state) {
            if (state is GetQuotationInitial || state is GetQuotationLoading) {
              return Skeletonizer(
                child: _buildLoadingSkeletonizer(
                  count: 6,
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.rw(context),
                    vertical: 10.rh(context),
                  ),
                ),
              );
            }

            if (state is GetQuotationError) {
              return Center(
                child: CustomErrorWidget(
                  title: state.error.errorMessageKey.tr,
                  errorType: state.error.type,
                  retry: ErrorRetry(onRetry: fetchPendingQuotations),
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
                    retry: ErrorRetry(onRetry: fetchPendingQuotations),
                  ),
                );
              }

              return ListView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(
                  12.rw(context),
                  10.rh(context),
                  12.rw(context),
                  30.rh(context),
                ),
                itemCount: quotations.length + (state.isLoading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index >= quotations.length) {
                    return Skeletonizer(
                      child: _buildLoadingSkeletonizer(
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
                      onView: () {
                        Get.toNamed<void>(
                          Routes.quotationDetailScreen,
                          arguments: {'quotation': item},
                        );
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
    );
  }

  Widget _buildLoadingSkeletonizer({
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
        itemBuilder: (_, _) {
          return QuotationCard(quotation: Quotation.empty());
        },
      ),
    );
  }
}
