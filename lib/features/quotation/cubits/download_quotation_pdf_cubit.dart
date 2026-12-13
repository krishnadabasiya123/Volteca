import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/quotation/models/enums/quotation_pdf_type.dart';
import 'package:voltaca/features/quotation/repositories/quotation_repository.dart';

sealed class DownloadQuotationPdfState extends Equatable {
  const DownloadQuotationPdfState();

  @override
  List<Object?> get props => [];
}

final class DownloadQuotationPdfInitial extends DownloadQuotationPdfState {}

final class DownloadQuotationPdfLoading extends DownloadQuotationPdfState {
  const DownloadQuotationPdfLoading({this.percentage = 0.0});

  final double percentage;

  @override
  List<Object?> get props => [percentage];
}

final class DownloadQuotationPdfSucess extends DownloadQuotationPdfState {
  const DownloadQuotationPdfSucess({
    required this.savePath,
    this.isSharing = false,
    this.isDownloadingToPhone = false,
    this.actionMessage,
    this.actionError,
    this.downloadedFilePath,
  });

  final String savePath;
  final bool isSharing;
  final bool isDownloadingToPhone;
  final String? actionMessage;
  final String? actionError;
  final String? downloadedFilePath;

  DownloadQuotationPdfSucess copyWith({
    String? savePath,
    bool? isSharing,
    bool? isDownloadingToPhone,
    String? actionMessage,
    String? actionError,
    String? downloadedFilePath,
    bool clearActionFeedback = false,
  }) {
    return DownloadQuotationPdfSucess(
      savePath: savePath ?? this.savePath,
      isSharing: isSharing ?? this.isSharing,
      isDownloadingToPhone: isDownloadingToPhone ?? this.isDownloadingToPhone,
      actionMessage: clearActionFeedback ? actionMessage : (actionMessage ?? this.actionMessage),
      actionError: clearActionFeedback ? actionError : (actionError ?? this.actionError),
      downloadedFilePath: clearActionFeedback ? downloadedFilePath : (downloadedFilePath ?? this.downloadedFilePath),
    );
  }

  @override
  List<Object?> get props => [
    savePath,
    isSharing,
    isDownloadingToPhone,
    actionMessage,
    actionError,
    downloadedFilePath,
  ];
}

final class DownloadQuotationPdfFailure extends DownloadQuotationPdfState {
  const DownloadQuotationPdfFailure({required this.error});
  final ApiException error;
  @override
  List<Object?> get props => [error];
}

class DownloadQuotationPdfCubit extends Cubit<DownloadQuotationPdfState> {
  DownloadQuotationPdfCubit() : super(DownloadQuotationPdfInitial());

  final _quotationRepository = QuotationRepository();
  CancelToken? _cancelToken;

  Future<void> downloadQuotationPdf({
    required int quotationId,
    required QuotationPdfType type,
  }) async {
    _cancelToken?.cancel();
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    emit(const DownloadQuotationPdfLoading());
    try {
      final savePath = await _quotationRepository.downloadQuotationPdf(
        quotationId: quotationId,
        type: type,
        cancelToken: cancelToken,
        onProgress: (percentage) {
          if (isClosed) return;
          emit(DownloadQuotationPdfLoading(percentage: percentage));
        },
      );
      if (isClosed) return;
      emit(DownloadQuotationPdfSucess(savePath: savePath));
    } catch (e) {
      if (isClosed) return;
      if (e is ApiException) {
        emit(DownloadQuotationPdfFailure(error: e));
      } else {
        emit(
          DownloadQuotationPdfFailure(
            error: ApiException(errorMessageKey: e.toString()),
          ),
        );
      }
    }
  }

  /// Shares the already downloaded quotation PDF via the native share sheet.
  Future<void> sharePdf({Rect? sharePositionOrigin}) async {
    if (state is! DownloadQuotationPdfSucess || isClosed) return;
    final current = state as DownloadQuotationPdfSucess;
    if (current.isSharing) return;

    emit(current.copyWith(isSharing: true, clearActionFeedback: true));
    try {
      final sourceFile = File(current.savePath);
      if (!sourceFile.existsSync()) {
        throw Exception('PDF file not found');
      }

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(current.savePath, mimeType: 'application/pdf')],
          sharePositionOrigin: sharePositionOrigin,
        ),
      );
      if (isClosed) return;
      emit(current.copyWith(isSharing: false, clearActionFeedback: true));
    } catch (e) {
      if (isClosed) return;
      emit(
        current.copyWith(
          isSharing: false,
          clearActionFeedback: true,
          actionError: e.toString(),
        ),
      );
    }
  }

  /// Saves the downloaded quotation PDF into the device Downloads/Documents folder.
  Future<void> downloadPdfToPhone({
    required int quotationId,
    required QuotationPdfType type,
  }) async {
    if (state is! DownloadQuotationPdfSucess || isClosed) return;
    final current = state as DownloadQuotationPdfSucess;
    if (current.isDownloadingToPhone) return;

    emit(current.copyWith(isDownloadingToPhone: true, clearActionFeedback: true));
    try {
      final sourceFile = File(current.savePath);
      if (!sourceFile.existsSync()) {
        throw Exception('PDF file not found');
      }

      final bytes = await sourceFile.readAsBytes();
      final fileName = 'quotation_${quotationId}_${type.key}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final savedFile = await _writeToDeviceStorage(fileName: fileName, bytes: bytes);

      if (isClosed) return;
      emit(
        current.copyWith(
          isDownloadingToPhone: false,
          clearActionFeedback: true,
          actionMessage: 'PDF saved to ${savedFile.path}',
          downloadedFilePath: savedFile.path,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        current.copyWith(
          isDownloadingToPhone: false,
          clearActionFeedback: true,
          actionError: e.toString(),
        ),
      );
    }
  }

  Future<File> _writeToDeviceStorage({
    required String fileName,
    required List<int> bytes,
  }) async {
    if (Platform.isAndroid) {
      final publicDownloads = Directory('/storage/emulated/0/Download');
      if (publicDownloads.existsSync()) {
        try {
          final target = File('${publicDownloads.path}/$fileName');
          return await target.writeAsBytes(bytes, flush: true);
        } catch (_) {
          // Fall back to app-accessible downloads/external dir on scoped storage.
        }
      }
      final fallbackDir = (await getDownloadsDirectory()) ?? (await getExternalStorageDirectory()) ?? await getApplicationDocumentsDirectory();
      final target = File('${fallbackDir.path}/$fileName');
      return target.writeAsBytes(bytes, flush: true);
    }

    final targetDir = Platform.isIOS ? await getApplicationDocumentsDirectory() : ((await getDownloadsDirectory()) ?? await getApplicationDocumentsDirectory());
    final target = File('${targetDir.path}/$fileName');
    return target.writeAsBytes(bytes, flush: true);
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel();
    return super.close();
  }
}
