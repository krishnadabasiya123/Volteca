import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_dialog.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

// ═══════════════════════ wa_config.dart ═══════════════════════

/// All WhatsApp-share settings in ONE place. Change values here only.
abstract final class WaConfig {
  /// Country code added to 10-digit numbers.
  static const defaultCountryCode = '91';

  /// A "Hello -> PDF" share older than this is forgotten.
  static const pendingExpiry = Duration(minutes: 30);

  /// Temp PDFs older than this are deleted. MUST be longer than [pendingExpiry].
  static const pdfCleanupAge = Duration(hours: 1);

  /// Wait after "Yes" so WhatsApp has saved the new chat.
  static const chatReadyDelay = Duration(milliseconds: 600);

  /// Folder for shared PDFs (must match android/.../xml/file_paths.xml).
  static const pdfFolder = 'wa_share_pdfs';

  /// Android method channel (must match MainActivity.kt).
  static const channel = 'wa_direct_share';
}

// ═══════════════════════ wa_app.dart ═══════════════════════

/// Normal WhatsApp or WhatsApp Business.
enum WaApp {
  normal(androidPackage: 'com.whatsapp', iosScheme: 'whatsapp', labelKey: AppLabels.whatsup),
  business(androidPackage: 'com.whatsapp.w4b', iosScheme: 'whatsapp-business', labelKey: AppLabels.waBusiness);

  const WaApp({required this.androidPackage, required this.iosScheme, required this.labelKey});

  final String androidPackage;
  final String iosScheme; // must be in Info.plist LSApplicationQueriesSchemes
  final String labelKey; // translation key

  static WaApp? fromName(String? name) {
    for (final app in values) {
      if (app.name == name) return app;
    }
    return null;
  }
}

/// "98765 43210", "+91-98765-43210", "098765 43210" -> "919876543210".
/// Numbers from other countries must start with + or 00.
/// Returns null if the number is not valid.
String? normalizePhone(String raw, {required String countryCode}) {
  final trimmed = raw.trim();
  final hasPlus = trimmed.startsWith('+');
  var digits = trimmed.replaceAll(RegExp(r'\D'), '');

  if (digits.startsWith('00')) {
    digits = digits.substring(2);
  } else if (!hasPlus) {
    if (digits.length == 11 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    if (digits.length == 10) digits = '$countryCode$digits';
  }

  if (digits.length < 11 || digits.length > 15) return null;
  return digits;
}

// ═══════════════════════ wa_service.dart ═══════════════════════

/// The ONLY class that talks to WhatsApp.
///   Android -> MainActivity.kt (method channel)
///   iOS     -> URL schemes + share sheet
class WhatsAppService {
  static const _channel = MethodChannel(WaConfig.channel);

  Future<bool> isInstalled(WaApp app) async {
    try {
      if (Platform.isIOS) {
        return await canLaunchUrl(Uri.parse('${app.iosScheme}://'));
      }
      final ok = await _channel.invokeMethod<bool>('isInstalled', {'package': app.androidPackage});
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Opens the chat of ANY number (saved or not) with [text] typed in.
  Future<void> openChat({required String phone, required String text, required WaApp app}) async {
    if (Platform.isIOS) return _openIosChat(phone, text, app);

    await _channel.invokeMethod('openChat', {'phone': phone, 'text': text, 'package': app.androidPackage});
  }

  /// Opens WhatsApp with the PDF.
  ///   Android -> straight into the chat (or WhatsApp's picker).
  ///   iOS     -> share sheet.
  /// Returns false when the user cancelled / nothing was opened (iOS).
  /// true = the share UI opened with the PDF, NOT "delivered".
  Future<bool> sharePdf({required String phone, required String pdfPath, required WaApp app, required Rect origin}) async {
    if (Platform.isIOS) return _shareSheet(pdfPath, origin);

    await _channel.invokeMethod('share', {
      'phone': phone,
      'filePaths': [pdfPath],
      'text': '',
      'package': app.androidPackage,
    });
    return true; // Android can't tell us if the user tapped Send.
  }

  // ───────── helpers ─────────

  Future<void> _openIosChat(String phone, String text, WaApp app) async {
    final encoded = Uri.encodeComponent(text);
    final direct = Uri.parse('${app.iosScheme}://send?phone=$phone&text=$encoded');

    if (await canLaunchUrl(direct) && await launchUrl(direct, mode: LaunchMode.externalApplication)) {
      return;
    }
    await _openWaMe(phone, text); // fallback
  }

  Future<void> _openWaMe(String phone, String text) async {
    final uri = Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(text)}');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) throw PlatformException(code: 'NOT_INSTALLED');
  }

  /// true only when the user picked an app in the share sheet.
  /// Dismissed or unavailable -> false.
  Future<bool> _shareSheet(String pdfPath, Rect origin) async {
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(pdfPath, mimeType: 'application/pdf')],
        sharePositionOrigin: origin, // needed on iPad
      ),
    );
    return result.status == ShareResultStatus.success;
  }
}

// ═══════════════════════ wa_storage.dart ═══════════════════════

/// A "Hello" was opened; waiting to send the PDF.
/// Saved in Hive so it survives Android killing the app.
class PendingWaShare {
  const PendingWaShare({
    required this.phone,
    required this.pdfPath,
    required this.app,
    required this.helloText,
    required this.openedAt,
  });

  final String phone;
  final String pdfPath;
  final WaApp app;
  final String helloText;
  final DateTime openedAt;

  /// Too old, or in the future (phone clock changed) -> expired.
  bool get isExpired {
    final age = DateTime.now().difference(openedAt);
    return age.isNegative || age > WaConfig.pendingExpiry;
  }

  /// Same share, "Hello" opened again now.
  PendingWaShare reopened() => PendingWaShare(
    phone: phone,
    pdfPath: pdfPath,
    app: app,
    helloText: helloText,
    openedAt: DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'phone': phone,
    'pdfPath': pdfPath,
    'app': app.name,
    'helloText': helloText,
    'openedAtMs': openedAt.millisecondsSinceEpoch,
  };

  /// Returns null for missing, old or corrupted data (never throws).
  static PendingWaShare? fromMap(Object? raw) {
    try {
      if (raw is! Map) return null;
      final app = WaApp.fromName(raw['app'] as String?);
      final phone = raw['phone'] as String?;
      final pdfPath = raw['pdfPath'] as String?;
      if (app == null || phone == null || phone.isEmpty || pdfPath == null || pdfPath.isEmpty || raw['openedAtMs'] is! int) {
        return null;
      }
      return PendingWaShare(
        phone: phone,
        pdfPath: pdfPath,
        app: app,
        helloText: raw['helloText'] as String? ?? '',
        openedAt: DateTime.fromMillisecondsSinceEpoch(raw['openedAtMs'] as int),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Everything saved on the phone (delegates to [HiveUtils]).
class WaStorage {
  WaStorage._();

  static final WaStorage _instance = WaStorage._();

  static Future<WaStorage> init() async => _instance;

  HiveUtils get _hive => HiveUtils.instance;

  // ── Known numbers ──
  String _key(String phone, WaApp app) => '${app.name}_$phone';

  bool isKnown(String phone, WaApp app) => _hive.isWaNumberKnown(_key(phone, app));

  Future<void> addKnown(String phone, WaApp app) => _hive.addWaKnownNumber(_key(phone, app));

  // ── Chosen WhatsApp app ──
  WaApp? get savedApp => WaApp.fromName(_hive.getWaSelectedApp());

  Future<void> saveApp(WaApp app) => _hive.saveWaSelectedApp(app.name);

  // ── Pending share ──
  PendingWaShare? get pending => PendingWaShare.fromMap(_hive.getWaPendingShare());

  Future<void> savePending(PendingWaShare p) => _hive.saveWaPendingShare(p.toMap());

  Future<void> clearPending() => _hive.clearWaPendingShare();
}

// ═══════════════════════ wa_share_cubit.dart ═══════════════════════

sealed class WaShareState {}

final class WaShareInitial extends WaShareState {}

final class WaShareInProgress extends WaShareState {}

final class WaShareSuccess extends WaShareState {
  WaShareSuccess(this.step);
  final WaShareStep step;
}

final class WaShareFailure extends WaShareState {
  WaShareFailure(this.messageKey);
  final String messageKey;
}

enum WaShareStep { helloOpened, pdfShared }

/// Flow:
///   share() -> known number?  yes -> PDF
///                             no  -> "Hello" (saved as pending)
///   sendPdfAfterHello() -> PDF for the pending share
class WaShareCubit extends Cubit<WaShareState> {
  WaShareCubit(this.service, this.storage) : super(WaShareInitial());

  final WhatsAppService service;
  final WaStorage storage;

  bool _busy = false;

  Future<String?> checkCanShare(String rawPhone, {String countryCode = WaConfig.defaultCountryCode}) async {
    if (_busy) return AppLabels.waBusy;
    return _problemFor(rawPhone, countryCode: countryCode);
  }

  Future<String?> _problemFor(String rawPhone, {String countryCode = WaConfig.defaultCountryCode}) async {
    final existing = storage.pending;
    if (existing != null && existing.isExpired) {
      await storage.clearPending();
    } else if (existing != null) {
      return AppLabels.waPendingExists;
    }
    final phone = normalizePhone(rawPhone, countryCode: countryCode);
    return phone == null ? AppLabels.waInvalidPhone : null;
  }

  Future<void> _locked(Future<void> Function() action) async {
    if (_busy) return;
    _busy = true;
    try {
      await action();
    } finally {
      _busy = false;
    }
  }

  Future<void> share({
    required String rawPhone,
    required String pdfPath,
    required String helloText,
    required WaApp app,
    required Rect origin,
    String countryCode = WaConfig.defaultCountryCode,
  }) => _locked(() => _share(rawPhone, pdfPath, helloText, app, origin, countryCode));

  Future<void> _share(
    String rawPhone,
    String pdfPath,
    String helloText,
    WaApp app,
    Rect origin,
    String countryCode,
  ) async {
    final problem = await _problemFor(rawPhone, countryCode: countryCode);
    if (problem != null) return _fail(problem);
    final phone = normalizePhone(rawPhone, countryCode: countryCode)!;

    _emit(WaShareInProgress());
    try {
      if (storage.isKnown(phone, app)) {
        final result = await _sendPdf(phone, pdfPath, app, origin);
        _emitResult(result);
        return;
      }

      await storage.savePending(
        PendingWaShare(
          phone: phone,
          pdfPath: pdfPath,
          app: app,
          helloText: helloText,
          openedAt: DateTime.now(),
        ),
      );
      await service.openChat(phone: phone, text: helloText, app: app);
      _emit(WaShareSuccess(WaShareStep.helloOpened));
    } catch (e) {
      await storage.clearPending();
      _fail(_errorKey(e));
    }
  }

  Future<void> sendPdfAfterHello({required Rect origin}) => _locked(() => _sendPdfAfterHello(origin));

  Future<void> _sendPdfAfterHello(Rect origin) async {
    final p = storage.pending;
    if (p == null) return;

    _emit(WaShareInProgress());
    try {
      await storage.addKnown(p.phone, p.app);

      await Future<void>.delayed(WaConfig.chatReadyDelay);
      final result = await _sendPdf(p.phone, p.pdfPath, p.app, origin);

      if (result != _SendResult.cancelled) await storage.clearPending();
      _emitResult(result);
    } catch (e) {
      _fail(_errorKey(e));
    }
  }

  Future<void> openHelloAgain() => _locked(_openHelloAgain);

  Future<void> _openHelloAgain() async {
    final p = storage.pending;
    if (p == null) return;

    _emit(WaShareInProgress());
    try {
      await storage.savePending(p.reopened());
      await service.openChat(phone: p.phone, text: p.helloText, app: p.app);
      _emit(WaShareSuccess(WaShareStep.helloOpened));
    } catch (e) {
      _fail(_errorKey(e));
    }
  }

  Future<void> cancelPending() => _locked(() async {
    await storage.clearPending();
    _emit(WaShareInitial());
  });

  Future<_SendResult> _sendPdf(String phone, String pdfPath, WaApp app, Rect origin) async {
    final file = File(pdfPath);
    if (!await file.exists() || await file.length() == 0) {
      return _SendResult.fileMissing;
    }

    final opened = await service.sharePdf(phone: phone, pdfPath: pdfPath, app: app, origin: origin);
    return opened ? _SendResult.opened : _SendResult.cancelled;
  }

  void _emitResult(_SendResult result) {
    switch (result) {
      case _SendResult.opened:
        _emit(WaShareSuccess(WaShareStep.pdfShared));
      case _SendResult.cancelled:
        _fail(AppLabels.waShareCancelled);
      case _SendResult.fileMissing:
        _fail(AppLabels.waFileMissing);
    }
  }

  String _errorKey(Object e) {
    if (kDebugMode) debugPrint('WA error: $e');
    if (e is PlatformException && e.code == 'NOT_INSTALLED') {
      return AppLabels.waNotInstalled;
    }
    return AppLabels.waLaunchFailed;
  }

  void _fail(String messageKey) => _emit(WaShareFailure(messageKey));

  void _emit(WaShareState state) {
    if (!isClosed) emit(state);
  }
}

enum _SendResult { opened, cancelled, fileMissing }

// ═══════════════════════ wa_pdf.dart ═══════════════════════

/// The folder every shared PDF must be in (FileProvider only shares this).
Future<Directory> waPdfFolder() async {
  final root = await getTemporaryDirectory();
  final dir = Directory('${root.path}/${WaConfig.pdfFolder}');
  if (!await dir.exists()) await dir.create(recursive: true);
  await _deleteOldPdfs(dir);
  return dir;
}

/// Copies an existing PDF into the `wa_share_pdfs` folder for FileProvider.
Future<String> copyPdfToWaFolder(String sourcePath, {String? fileName}) async {
  final dir = await waPdfFolder();
  final name = fileName ?? sourcePath.split(Platform.pathSeparator).last;
  final dest = File('${dir.path}/$name');
  await File(sourcePath).copy(dest.path);
  return dest.path;
}

Future<void> _deleteOldPdfs(Directory dir) async {
  try {
    final cutoff = DateTime.now().subtract(WaConfig.pdfCleanupAge);
    await for (final f in dir.list()) {
      if (f is File && (await f.stat()).modified.isBefore(cutoff)) {
        await f.delete();
      }
    }
  } catch (_) {
    // Cleanup is best-effort.
  }
}

// ═══════════════════════ wa_widgets.dart ═══════════════════════

/// The 3 answers to "Did you send the Hello message?" (dialog and banner).
enum HelloAnswer { yes, again, cancel }

Future<HelloAnswer?> showHelloSentDialog(
  BuildContext context, {
  required bool isIOS,
  String? phone,
}) {
  return showCustomDialog<HelloAnswer>(
    context: context,
    barrierDismissible: false,

    builder: (dialogContext) {
      final isDark = dialogContext.isDark;

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 56.rw(dialogContext),
              height: 56.rw(dialogContext),
              decoration: BoxDecoration(
                color: dialogContext.success.withValues(alpha: isDark ? 0.22 : 0.12),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: CustomImage(
                AppImage.watsup,
                width: 28.rw(dialogContext),
                height: 28.rw(dialogContext),
                color: dialogContext.success,
              ),
            ),
          ),
          14.rhSizedBox(dialogContext),
          CustomText(
            AppLabels.waHelloSentTitle.tr,
            fontSize: 17.rf(dialogContext),
            fontWeight: FontWeight.w600,
            color: dialogContext.textPrimary,
            textAlign: TextAlign.center,
          ),
          if (phone != null && phone.isNotEmpty) ...[
            8.rhSizedBox(dialogContext),
            Center(
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.rw(dialogContext),
                  vertical: 4.rh(dialogContext),
                ),
                decoration: BoxDecoration(
                  color: dialogContext.primary.withValues(alpha: isDark ? 0.18 : 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: CustomText(
                  '+$phone',
                  fontSize: 12.5.rf(dialogContext),
                  fontWeight: FontWeight.w600,
                  color: dialogContext.primary,
                  maxLines: 1,
                ),
              ),
            ),
          ],
          10.rhSizedBox(dialogContext),
          CustomText(
            (isIOS ? AppLabels.waHelloSentBodyIos : AppLabels.waHelloSentBody).tr,
            fontSize: 13.5.rf(dialogContext),
            fontWeight: FontWeight.w400,
            color: dialogContext.textSecondary,
            textAlign: TextAlign.center,
            height: 1.4,
          ),
          20.rhSizedBox(dialogContext),
          CustomButton.filled(
            text: AppLabels.waYesSendPdf.tr,
            height: 46,
            borderRadius: BorderRadius.circular(12),
            onPressed: () => Navigator.pop(dialogContext, HelloAnswer.yes),
          ),
          10.rhSizedBox(dialogContext),
          Row(
            children: [
              Expanded(
                child: CustomButton.tonal(
                  text: AppLabels.cancel.tr,
                  height: 44,
                  borderRadius: BorderRadius.circular(12),
                  onPressed: () => Navigator.pop(dialogContext, HelloAnswer.cancel),
                ),
              ),
              10.rwSizedBox(dialogContext),
              Expanded(
                child: CustomButton.tonal(
                  text: AppLabels.waSendAgain.tr,
                  height: 44,
                  borderRadius: BorderRadius.circular(12),
                  onPressed: () => Navigator.pop(dialogContext, HelloAnswer.again),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}

class PendingHelloBanner extends StatelessWidget {
  const PendingHelloBanner({
    required this.phone,
    required this.busy,
    required this.onAnswer,
    super.key,
  });

  final String phone;
  final bool busy;
  final ValueChanged<HelloAnswer> onAnswer;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textStyle = Theme.of(context).textTheme.titleSmall?.copyWith(color: scheme.onSecondaryContainer);

    return Card(
      margin: EdgeInsets.zero,
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.mark_chat_unread_outlined, color: scheme.onSecondaryContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppLabels.waPendingBannerTitle.trParams({'phone': '+$phone'}),
                    style: textStyle,
                  ),
                ),
                IconButton(
                  onPressed: busy ? null : () => onAnswer(HelloAnswer.cancel),
                  icon: const Icon(Icons.close),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: busy ? null : () => onAnswer(HelloAnswer.yes),
                  child: Text(AppLabels.waYesSendPdf.tr),
                ),
                OutlinedButton(
                  onPressed: busy ? null : () => onAnswer(HelloAnswer.again),
                  child: Text(AppLabels.waSendAgain.tr),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<WaApp?> showWaAppPicker(
  BuildContext context, {
  required List<WaApp> installed,
  WaApp? current,
}) {
  return showCustomBottomSheet<WaApp>(
    context: context,
    title: AppLabels.waChooseApp.tr,
    builder: (ctx, _) => _WaAppPicker(installed: installed, current: current),
  );
}

class _WaAppPicker extends StatelessWidget {
  const _WaAppPicker({required this.installed, this.current});

  final List<WaApp> installed;
  final WaApp? current;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < WaApp.values.length; i++) ...[
          _WaAppOptionTile(
            app: WaApp.values[i],
            isInstalled: installed.contains(WaApp.values[i]),
            isCurrent: WaApp.values[i] == current,
            onTap: () {
              HapticFeedback.selectionClick();
              Navigator.pop(context, WaApp.values[i]);
            },
          ),
          if (i < WaApp.values.length - 1) 10.rhSizedBox(context),
        ],
      ],
    );
  }
}

class _WaAppOptionTile extends StatelessWidget {
  const _WaAppOptionTile({
    required this.app,
    required this.isInstalled,
    required this.isCurrent,
    required this.onTap,
  });

  final WaApp app;
  final bool isInstalled;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final isBusiness = app == WaApp.business;
    final accentColor = isBusiness ? context.primary : context.success;
    final effectiveAccent = isInstalled ? accentColor : context.textSecondary;

    final bgColor = !isInstalled
        ? (isDark ? Colors.white.withValues(alpha: 0.03) : const Color(0xFFF8FAFC))
        : isCurrent
        ? accentColor.withValues(alpha: isDark ? 0.16 : 0.08)
        : (isDark ? Colors.white.withValues(alpha: 0.04) : context.card);

    final borderColor = isCurrent && isInstalled ? accentColor : context.border.withValues(alpha: isDark ? 0.25 : 0.55);

    return Opacity(
      opacity: isInstalled ? 1.0 : 0.55,
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: isInstalled ? onTap : null,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 14.rw(context),
              vertical: 12.rh(context),
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: borderColor,
                width: isCurrent && isInstalled ? 1.3 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44.rw(context),
                  height: 44.rw(context),
                  decoration: BoxDecoration(
                    color: effectiveAccent.withValues(alpha: isDark ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: isBusiness
                      ? Icon(
                          Icons.storefront_rounded,
                          size: 22.rh(context),
                          color: effectiveAccent,
                        )
                      : CustomImage(
                          AppImage.watsup,
                          width: 22.rw(context),
                          height: 22.rw(context),
                          color: effectiveAccent,
                        ),
                ),
                12.rwSizedBox(context),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        app.labelKey.tr,
                        fontSize: 14.rf(context),
                        fontWeight: isCurrent && isInstalled ? FontWeight.w600 : FontWeight.w500,
                        color: context.textPrimary,
                        maxLines: 1,
                      ),
                      if (!isInstalled) ...[
                        2.rhSizedBox(context),
                        CustomText(
                          AppLabels.waNotOnPhone.tr,
                          fontSize: 11.5.rf(context),
                          fontWeight: FontWeight.w400,
                          color: context.textSecondary,
                          maxLines: 1,
                        ),
                      ],
                    ],
                  ),
                ),
                8.rwSizedBox(context),
                if (isCurrent && isInstalled)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 21.rh(context),
                    color: accentColor,
                  )
                else if (isInstalled)
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 21.rh(context),
                    color: context.textSecondary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
