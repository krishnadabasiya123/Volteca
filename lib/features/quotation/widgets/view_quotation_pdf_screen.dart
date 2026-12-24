import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/watsup_integration_code.dart';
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
    this.customerName = '',
    this.customerPhone = '',
    this.countryCode = WaConfig.defaultCountryCode,
  });

  final QuotationPdfType? pdfType;
  final int quotationId;
  final String customerName;
  final String customerPhone;
  final String countryCode;

  @override
  State<ViewQuotationPdfScreen> createState() => _ViewQuotationPdfScreenState();

  static Widget route() {
    final args = (Get.arguments as Map<String, dynamic>?) ?? {};
    final pdfType = args['pdfType'] as QuotationPdfType?;
    final quotationId = (args['quotationId'] as int?) ?? 0;
    final customerName = args['customerName']?.toString() ?? '';
    final customerPhone = args['customerPhone']?.toString() ?? '';
    final rawCountryCode = args['countryCode']?.toString() ?? '';
    final cleanedCountryCode = rawCountryCode.replaceAll(RegExp(r'\D'), '');
    return BlocProvider(
      create: (context) => DownloadQuotationPdfCubit(),
      child: ViewQuotationPdfScreen(
        pdfType: pdfType,
        quotationId: quotationId,
        customerName: customerName,
        customerPhone: customerPhone,
        countryCode: cleanedCountryCode.isNotEmpty ? cleanedCountryCode : WaConfig.defaultCountryCode,
      ),
    );
  }
}

class _ViewQuotationPdfScreenState extends State<ViewQuotationPdfScreen> with WidgetsBindingObserver {
  final ValueNotifier<String?> _pdfRenderError = ValueNotifier<String?>(null);
  final GlobalKey _waButtonKey = GlobalKey();

  WaShareCubit? _waCubit;
  StreamSubscription<WaShareState>? _waSub;
  bool _waBusy = false;
  bool _waStarting = false;
  bool _leftApp = false;
  bool _dialogOpen = false;
  DateTime? _askedFor;

  QuotationPdfType get _effectiveType => widget.pdfType ?? QuotationPdfType.withDiscount;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _fetchPdf();
    _initWaShare();
  }

  Future<void> _initWaShare() async {
    final storage = await WaStorage.init();
    if (!mounted) return;
    final cubit = WaShareCubit(WhatsAppService(), storage);
    _waCubit = cubit;
    _waSub = cubit.stream.listen(_onWaStateChanged);
    await cubit.cancelPending();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _waSub?.cancel();
    _waCubit?.close();
    _pdfRenderError.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) {
      _leftApp = true;
    }
    if (state == AppLifecycleState.resumed && _leftApp) {
      _leftApp = false;
      _askIfPending();
    }
  }

  void _onWaStateChanged(WaShareState state) {
    if (!mounted) return;
    final busy = state is WaShareInProgress;
    if (_waBusy != busy) {
      setState(() => _waBusy = busy);
    }

    switch (state) {
      // case WaShareSuccess(step: WaShareStep.pdfShared):
      //   if (Platform.isIOS) {
      //     context.showSnack(
      //       AppLabels.waStatusDoneIos.tr,
      //       type: AppSnackType.success,
      //     );
      //   }
      case WaShareFailure(:final messageKey):
        context.showSnack(
          messageKey.tr,
          type: AppSnackType.error,
        );
      default:
        break;
    }
  }

  Future<void> _askIfPending() async {
    final cubit = _waCubit;
    if (!mounted || cubit == null || _dialogOpen) return;
    final pending = cubit.storage.pending;
    if (pending == null) return;

    if (pending.isExpired) {
      await cubit.cancelPending();
      if (mounted) setState(() {});
      return;
    }
    if (!await File(pending.pdfPath).exists()) {
      await cubit.cancelPending();
      if (mounted) {
        context.showSnack(AppLabels.waFileMissing.tr, type: AppSnackType.error);
        setState(() {});
      }
      return;
    }
    if (!mounted || _askedFor == pending.openedAt) return;
    _askedFor = pending.openedAt;

    HelloAnswer? answer;
    _dialogOpen = true;
    try {
      answer = await showHelloSentDialog(
        context,
        isIOS: Platform.isIOS,
        phone: pending.phone,
      );
    } finally {
      _dialogOpen = false;
    }

    if (answer != null) {
      await _onWaAnswer(answer);
    }
  }

  Future<void> _onWaAnswer(HelloAnswer answer) async {
    final cubit = _waCubit;
    if (cubit == null) return;
    switch (answer) {
      case HelloAnswer.yes:
        await cubit.sendPdfAfterHello(origin: _waShareOrigin());
      case HelloAnswer.again:
        await cubit.openHelloAgain();
      case HelloAnswer.cancel:
        await cubit.cancelPending();
    }
    if (mounted) setState(() {});
  }

  Future<void> _onTapWhatsApp(String sourcePdfPath) async {
    final cubit = _waCubit;
    if (cubit == null || _waStarting || _waBusy) return;
    setState(() => _waStarting = true);
    try {
      final problem = await cubit.checkCanShare(
        widget.customerPhone,
        countryCode: widget.countryCode,
      );
      if (problem != null) {
        if (mounted) {
          context.showSnack(problem.tr, type: AppSnackType.error);
        }
        return;
      }

      final app = await _chooseWaApp(cubit);
      if (app == null) return;

      final String waPdfPath;
      try {
        waPdfPath = await copyPdfToWaFolder(
          sourcePdfPath,
          fileName: 'quotation_${widget.quotationId}_${_effectiveType.key}.pdf',
        );
      } catch (e) {
        if (kDebugMode) debugPrint('WA pdf error: $e');
        if (mounted) {
          context.showSnack(AppLabels.waPdfFailed.tr, type: AppSnackType.error);
        }
        return;
      }

      final name = widget.customerName.trim();
      final helloText = name.isNotEmpty ? AppLabels.waHelloText.trParams({'name': name}) : AppLabels.waHelloText.tr.replaceAll(' @name', '');

      await cubit.share(
        rawPhone: widget.customerPhone,
        pdfPath: waPdfPath,
        helloText: helloText,
        app: app,
        origin: _waShareOrigin(),
        countryCode: widget.countryCode,
      );
    } finally {
      if (mounted) setState(() => _waStarting = false);
    }
  }

  Future<WaApp?> _chooseWaApp(WaShareCubit cubit, {bool ask = false}) async {
    final installed = <WaApp>[
      for (final app in WaApp.values)
        if (await cubit.service.isInstalled(app)) app,
    ];
    if (installed.isEmpty) {
      if (mounted) {
        context.showSnack(AppLabels.waNotInstalled.tr, type: AppSnackType.error);
      }
      return null;
    }

    final saved = cubit.storage.savedApp;
    if (!ask && saved != null && installed.contains(saved)) return saved;
    if (!ask && installed.length == 1) {
      await cubit.storage.saveApp(installed.first);
      return installed.first;
    }

    if (!mounted) return null;
    final picked = await showWaAppPicker(context, installed: installed, current: saved);
    if (picked != null) await cubit.storage.saveApp(picked);
    return picked;
  }

  Rect _waShareOrigin() {
    final box = _waButtonKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize && box.attached) {
      return box.localToGlobal(Offset.zero) & box.size;
    }
    final size = MediaQuery.sizeOf(context);
    return Rect.fromCenter(center: size.center(Offset.zero), width: 1, height: 1);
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

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final waLoading = _waBusy || _waStarting;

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
          ),
          bottomNavigation: isReady ? _buildBottomActions(context, state, waLoading) : null,
          body: _buildBody(context, scheme, state),
        );
      },
    );
  }

  Widget _buildBottomActions(
    BuildContext context,
    DownloadQuotationPdfSucess state,
    bool waLoading,
  ) {
    final isDark = context.isDark;

    return Container(
      padding: EdgeInsets.fromLTRB(
        12.rw(context),
        10.rh(context),
        12.rw(context),
        12.rh(context),
      ),
      decoration: BoxDecoration(
        color: context.card,
        border: Border(
          top: BorderSide(
            color: context.border.withValues(alpha: isDark ? 0.30 : 0.60),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: CustomButton.filled(
                key: _waButtonKey,
                text: AppLabels.whatsup.tr,
                isLoading: waLoading,
                height: 44,
                borderRadius: BorderRadius.circular(12),
                padding: EdgeInsets.symmetric(horizontal: 8.rw(context)),
                fontSize: 13.rf(context),
                fontWeight: FontWeight.w500,
                onPressed: (waLoading || _waCubit == null) ? null : () => _onTapWhatsApp(state.savePath),
              ),
            ),
            8.rwSizedBox(context),
            Expanded(
              child: CustomButton.tonal(
                text: AppLabels.download.tr,
                isLoading: state.isDownloadingToPhone,
                height: 44,
                borderRadius: BorderRadius.circular(12),
                padding: EdgeInsets.symmetric(horizontal: 8.rw(context)),
                fontSize: 13.rf(context),
                fontWeight: FontWeight.w500,
                onPressed: state.isDownloadingToPhone ? null : _onTapDownload,
              ),
            ),
            8.rwSizedBox(context),
            Expanded(
              child: Builder(
                builder: (btnCtx) => CustomButton.tonal(
                  text: AppLabels.share.tr,
                  isLoading: state.isSharing,
                  height: 44,
                  borderRadius: BorderRadius.circular(12),
                  padding: EdgeInsets.symmetric(horizontal: 8.rw(context)),
                  fontSize: 13.rf(context),
                  fontWeight: FontWeight.w500,
                  onPressed: state.isSharing ? null : () => _onTapShare(btnCtx),
                ),
              ),
            ),
          ],
        ),
      ),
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
