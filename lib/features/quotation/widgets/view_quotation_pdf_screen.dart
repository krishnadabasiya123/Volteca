import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/quotation/cubits/download_quotation_pdf_cubit.dart';
import 'package:voltaca/features/quotation/models/enums/quotation_pdf_type.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class ViewQuotationPdfScreen extends StatefulWidget {
  const ViewQuotationPdfScreen({
    required this.quotationId,
    super.key,
    this.pdfType,
  });

  final QuotationPdfType? pdfType;
  final int quotationId;

  @override
  State<ViewQuotationPdfScreen> createState() => _ViewQuotationPdfScreenState();

  static Widget route() {
    final args = (Get.arguments as Map<String, dynamic>?) ?? {};
    final pdfType = args['pdfType'] as QuotationPdfType?;
    final quotationId = (args['quotationId'] as int?) ?? 0;
    return BlocProvider(
      create: (context) => DownloadQuotationPdfCubit(),
      child: ViewQuotationPdfScreen(
        pdfType: pdfType,
        quotationId: quotationId,
      ),
    );
  }
}

class _ViewQuotationPdfScreenState extends State<ViewQuotationPdfScreen> {
  final ValueNotifier<String?> _pdfRenderError = ValueNotifier<String?>(null);

  QuotationPdfType get _effectiveType => widget.pdfType ?? QuotationPdfType.withDiscount;

  @override
  void initState() {
    super.initState();
    _fetchPdf();
  }

  @override
  void dispose() {
    _pdfRenderError.dispose();
    super.dispose();
  }

  void _fetchPdf() {
    _pdfRenderError.value = null;
    context.read<DownloadQuotationPdfCubit>().downloadQuotationPdf(
      quotationId: widget.quotationId,
      type: _effectiveType,
    );
  }

  void _onTapShare(BuildContext buttonContext) {
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box != null ? box.localToGlobal(Offset.zero) & box.size : null;
    context.read<DownloadQuotationPdfCubit>().sharePdf(sharePositionOrigin: origin);
  }

  void _onTapDownload() {
    context.read<DownloadQuotationPdfCubit>().downloadPdfToPhone(
      quotationId: widget.quotationId,
      type: _effectiveType,
    );
  }

  Widget _buildAppBarActionLoader(BuildContext context) {
    return SizedBox(
      width: 18.rw(context),
      height: 18.rw(context),
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: context.onPrimary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;

    return BlocConsumer<DownloadQuotationPdfCubit, DownloadQuotationPdfState>(
      listenWhen: (previous, current) {
        if (current is! DownloadQuotationPdfSucess) return false;
        if (previous is! DownloadQuotationPdfSucess) {
          return current.actionMessage != null || current.actionError != null;
        }
        return current.actionMessage != previous.actionMessage || current.actionError != previous.actionError;
      },
      listener: (context, state) {
        if (state is DownloadQuotationPdfSucess) {
          if (state.actionMessage != null) {
            final filePath = state.downloadedFilePath;
            context.showSnack(
              state.actionMessage!,
              type: AppSnackType.success,
              duration: const Duration(seconds: 5),
              actionLabel: filePath != null ? 'Open' : null,
              onAction: filePath != null ? () => OpenFilex.open(filePath) : null,
            );
          } else if (state.actionError != null) {
            context.showSnack(state.actionError!, type: AppSnackType.error);
          }
        }
      },
      builder: (context, state) {
        final isReady = state is DownloadQuotationPdfSucess;

        return AppScaffold(
          appBar: CustomAppBar(
            title: AppLabels.viewPdf.tr,
            actions: isReady
                ? [
                    IconButton(
                      onPressed: state.isDownloadingToPhone ? null : _onTapDownload,
                      icon: state.isDownloadingToPhone ? _buildAppBarActionLoader(context) : const Icon(Icons.download_rounded),
                    ),
                    Builder(
                      builder: (btnCtx) => IconButton(
                        onPressed: state.isSharing ? null : () => _onTapShare(btnCtx),
                        icon: state.isSharing ? _buildAppBarActionLoader(context) : const Icon(Icons.share_rounded),
                      ),
                    ),
                  ]
                : null,
          ),
          body: _buildBody(context, scheme, state),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    ColorScheme scheme,
    DownloadQuotationPdfState state,
  ) {
    if (state is DownloadQuotationPdfInitial || state is DownloadQuotationPdfLoading) {
      final percentage = state is DownloadQuotationPdfLoading ? state.percentage : 0.0;
      final progress = (percentage / 100.0).clamp(0.0, 1.0);

      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 40.rw(context)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomText(
                AppLabels.preparingFile.tr,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: scheme.onSurface,
              ),
              20.rhSizedBox(context),
              LinearProgressIndicator(
                value: progress > 0 ? progress : null,
                backgroundColor: scheme.primary.withValues(alpha: 0.2),
                color: scheme.primary,
                borderRadius: BorderRadius.circular(4.rh(context)),
              ),
              10.rhSizedBox(context),
              CustomText(
                '${(progress * 100).toStringAsFixed(0)}%',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      );
    }

    if (state is DownloadQuotationPdfFailure) {
      return CustomErrorWidget(
        errorType: state.error.type,
        title: state.error.errorMessageKey.tr,
        retry: ErrorRetry(
          height: 45.rh(context),
          onRetry: _fetchPdf,
        ),
      );
    }

    if (state is DownloadQuotationPdfSucess) {
      return ValueListenableBuilder<String?>(
        valueListenable: _pdfRenderError,
        builder: (context, renderError, _) {
          if (renderError != null) {
            return CustomErrorWidget(
              errorType: CustomErrorType.generalError,
              title: renderError,
              retry: ErrorRetry(
                height: 45.rh(context),
                onRetry: _fetchPdf,
              ),
            );
          }

          return PDFView(
            key: ValueKey(state.savePath),
            filePath: state.savePath,
            onError: (error) {
              debugPrint('PDFView Error: $error');
              _pdfRenderError.value = error.toString();
            },
            onPageError: (page, error) {
              debugPrint('PDFView Page $page Error: $error');
            },
          );
        },
      );
    }

    return const SizedBox.shrink();
  }
}
