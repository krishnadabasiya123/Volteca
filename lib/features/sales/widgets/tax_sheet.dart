import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/cubits/fetch_taxes_cubit.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Mutable form row entry for selecting a tax from the API list and editing
/// its percentage rate up to [selectedTax.rate].
class TaxChargeEntry {
  TaxChargeEntry({
    this.selectedTax,
    String initialName = '',
    String initialRate = '',
  }) {
    nameController.text = initialName;
    rateController.text = initialRate;
  }

  TaxChargeModel? selectedTax;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController rateController = TextEditingController();

  double get rate => double.tryParse(rateController.text.trim()) ?? 0.0;

  void dispose() {
    nameController.dispose();
    rateController.dispose();
  }
}

/// Reusable multi-entry Tax section widget where each row selects a tax from
/// [availableTaxes] and allows adjusting its rate up to the tax's base rate.
class TaxChargesSection extends StatelessWidget {
  const TaxChargesSection({
    required this.entriesNotifier,
    required this.availableTaxes,
    required this.onSelectTax,
    required this.onAdd,
    required this.onRemove,
    this.title,
    this.isDisabled = false,
    super.key,
  });

  final ValueListenable<List<TaxChargeEntry>> entriesNotifier;
  final List<TaxChargeModel> availableTaxes;
  final Future<void> Function(BuildContext anchorContext, int index) onSelectTax;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final String? title;
  final bool isDisabled;

  String _formatRate(num rate) {
    return rate == rate.roundToDouble() ? rate.toInt().toString() : rate.toString();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Container(
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.30 : 0.60),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(12.rw(context), 10.rh(context), 10.rw(context), 10.rh(context)),
            child: ValueListenableBuilder<List<TaxChargeEntry>>(
              valueListenable: entriesNotifier,
              builder: (context, entries, _) {
                final canAddMore = !isDisabled && entries.length < availableTaxes.length;

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      title ?? AppLabels.tax.tr,
                      fontSize: 13.5.rf(context),
                      fontWeight: FontWeight.w500,
                      color: context.textPrimary,
                    ),
                    GestureDetector(
                      onTap: canAddMore ? onAdd : null,
                      behavior: HitTestBehavior.opaque,
                      child: Opacity(
                        opacity: canAddMore ? 1.0 : 0.45,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.rw(context), vertical: 5.rh(context)),
                          decoration: BoxDecoration(
                            color: context.primary.withValues(alpha: isDark ? 0.20 : 0.10),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_rounded, size: 14.rh(context), color: context.primary),
                              3.rwSizedBox(context),
                              CustomText(
                                AppLabels.add.tr,
                                fontSize: 11.5.rf(context),
                                fontWeight: FontWeight.w600,
                                color: context.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Divider(
            height: 1,
            color: context.border.withValues(alpha: isDark ? 0.24 : 0.45),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(10.rw(context), 8.rh(context), 10.rw(context), 10.rh(context)),
            child: ValueListenableBuilder<List<TaxChargeEntry>>(
              valueListenable: entriesNotifier,
              builder: (context, entries, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(entries.length, (index) {
                    final entry = entries[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: index == entries.length - 1 ? 0 : 7.rh(context)),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Builder(
                              builder: (anchorContext) => CustomTextField(
                                controller: entry.nameController,
                                readOnly: true,
                                isDropdown: true,
                                enabled: !isDisabled,
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                                height: 41,
                                hintText: AppLabels.selectTax.tr,
                                borderRadius: 10,
                                onTap: isDisabled ? null : () => onSelectTax(anchorContext, index),
                                validator: (_) {
                                  final hasMultiple = entries.length > 1;
                                  final hasRateInput = entry.rateController.text.trim().isNotEmpty;
                                  if ((hasMultiple || hasRateInput) && entry.selectedTax == null) {
                                    return AppLabels.selectTax.tr;
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                          8.rwSizedBox(context),
                          Expanded(
                            flex: 2,
                            child: CustomTextField(
                              controller: entry.rateController,
                              readOnly: isDisabled || entry.selectedTax == null,
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                              height: 41,
                              hintText: AppLabels.taxRate.tr,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              allowOnlySingleDecimalPoint: true,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              borderRadius: 10,
                              suffixIcon: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(right: 10.rw(context)),
                                    child: CustomText(
                                      '%',
                                      fontSize: 13.rf(context),
                                      fontWeight: FontWeight.w600,
                                      color: context.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              onChanged: (val) {
                                final selected = entry.selectedTax;
                                if (selected == null) return;
                                final parsed = double.tryParse(val.trim());
                                if (parsed != null && parsed > selected.rate) {
                                  final clamped = _formatRate(selected.rate);
                                  entry.rateController.value = TextEditingValue(
                                    text: clamped,
                                    selection: TextSelection.collapsed(offset: clamped.length),
                                  );
                                }
                              },
                              validator: (val) {
                                final selected = entry.selectedTax;
                                if (selected == null) return null;
                                final trimmed = val?.trim() ?? '';
                                final parsed = double.tryParse(trimmed);
                                if (trimmed.isEmpty || parsed == null || parsed < 0) {
                                  return AppLabels.invalidTaxValue.tr;
                                }
                                if (parsed > selected.rate) {
                                  return '${AppLabels.maxRatePrefix.tr} ${_formatRate(selected.rate)}%';
                                }
                                return null;
                              },
                            ),
                          ),
                          if (entries.length > 1) ...[
                            10.rwSizedBox(context),
                            Padding(
                              padding: EdgeInsets.only(top: 11.rh(context)),
                              child: GestureDetector(
                                onTap: isDisabled ? null : () => onRemove(index),
                                child: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 17.rh(context),
                                  color: context.error,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens a reusable bottom sheet to select and adjust one or more taxes fetched
/// via [FetchTaxessCubit].
Future<List<TaxChargeModel>?> showTaxBottomSheet(
  BuildContext context, {
  required List<TaxChargeModel> initialTaxes,
  String? title,
  Future<bool> Function(List<TaxChargeModel> taxes)? onSave,
}) {
  HapticFeedback.mediumImpact();
  final isLoadingNotifier = ValueNotifier<bool>(false);
  var isDisposed = false;

  return showCustomBottomSheet<List<TaxChargeModel>>(
    context: context,
    title: title ?? AppLabels.tax.tr,
    maxHeightRatio: 0.85,
    showCloseButton: false,
    loadingListenable: onSave != null ? isLoadingNotifier : null,
    builder: (ctx, _) => _TaxChargesSheet(
      initialTaxes: initialTaxes,
      sectionTitle: title,
      onSave: onSave,
      onLoadingChanged: (loading) {
        if (!isDisposed && isLoadingNotifier.value != loading) {
          isLoadingNotifier.value = loading;
        }
      },
    ),
  ).whenComplete(() {
    isDisposed = true;
    isLoadingNotifier.dispose();
  });
}

class _TaxChargesSheet extends StatefulWidget {
  const _TaxChargesSheet({
    required this.initialTaxes,
    required this.onLoadingChanged,
    this.sectionTitle,
    this.onSave,
  });

  final List<TaxChargeModel> initialTaxes;
  final ValueChanged<bool> onLoadingChanged;
  final String? sectionTitle;
  final Future<bool> Function(List<TaxChargeModel> taxes)? onSave;

  @override
  State<_TaxChargesSheet> createState() => _TaxChargesSheetState();
}

class _TaxChargesSheetState extends State<_TaxChargesSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ValueNotifier<List<TaxChargeEntry>> _entriesNotifier = ValueNotifier<List<TaxChargeEntry>>([]);
  final ValueNotifier<bool> _isSavingNotifier = ValueNotifier<bool>(false);
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    final taxState = context.read<FetchTaxessCubit>().state;
    if (taxState is FetchTaxessInitial) {
      context.read<FetchTaxessCubit>().getTaxes();
    } else if (taxState is FetchTaxessSuccess && taxState.taxes.isNotEmpty) {
      _syncInitialEntries(taxState.taxes);
    }
  }

  @override
  void dispose() {
    for (final entry in _entriesNotifier.value) {
      entry.dispose();
    }
    _entriesNotifier.dispose();
    _isSavingNotifier.dispose();
    super.dispose();
  }

  String _formatRate(num rate) {
    return rate == rate.roundToDouble() ? rate.toInt().toString() : rate.toString();
  }

  void _syncInitialEntries(List<TaxChargeModel> availableTaxes) {
    if (_isInitialized) return;
    _isInitialized = true;

    if (widget.initialTaxes.isEmpty) {
      _entriesNotifier.value = [TaxChargeEntry()];
      return;
    }

    _entriesNotifier.value = widget.initialTaxes.map((savedTax) {
      final matched = availableTaxes.firstWhere(
        (apiTax) => apiTax.id == savedTax.id,
        orElse: () => savedTax,
      );
      return TaxChargeEntry(
        selectedTax: matched,
        initialName: matched.name,
        initialRate: _formatRate(savedTax.rate),
      );
    }).toList();
  }

  void _addEntry(List<TaxChargeModel> availableTaxes) {
    if (_entriesNotifier.value.length >= availableTaxes.length) return;
    HapticFeedback.lightImpact();
    _entriesNotifier.value = [..._entriesNotifier.value, TaxChargeEntry()];
  }

  void _removeEntry(int index) {
    final current = _entriesNotifier.value;
    if (index < 0 || index >= current.length) return;
    final removed = current[index];
    final updated = List<TaxChargeEntry>.from(current)..removeAt(index);
    _entriesNotifier.value = updated;
    removed.dispose();
  }

  Future<void> _selectTaxForRow(
    BuildContext anchorContext,
    int index,
    List<TaxChargeModel> availableTaxes,
  ) async {
    FocusScope.of(context).unfocus();
    final currentEntries = _entriesNotifier.value;
    if (index < 0 || index >= currentEntries.length) return;

    final selectedIdsInOtherRows = <int>{
      for (var i = 0; i < currentEntries.length; i++)
        if (i != index && currentEntries[i].selectedTax != null) currentEntries[i].selectedTax!.id,
    };

    final selectableTaxes = availableTaxes.where((t) => !selectedIdsInOtherRows.contains(t.id)).toList();
    if (selectableTaxes.isEmpty) return;

    final renderBox = anchorContext.findRenderObject() as RenderBox?;
    final overlayBox = Overlay.of(anchorContext).context.findRenderObject() as RenderBox?;
    if (renderBox == null || overlayBox == null) return;

    final topLeft = renderBox.localToGlobal(Offset.zero, ancestor: overlayBox);
    final bottomRight = renderBox.localToGlobal(renderBox.size.bottomRight(Offset.zero), ancestor: overlayBox);
    final position = RelativeRect.fromRect(
      Rect.fromPoints(topLeft, bottomRight),
      Offset.zero & overlayBox.size,
    );

    final picked = await showMenu<TaxChargeModel>(
      context: anchorContext,
      position: position,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: context.card,
      items: selectableTaxes.map((tax) {
        final isCurrent = currentEntries[index].selectedTax?.id == tax.id;
        return PopupMenuItem<TaxChargeModel>(
          value: tax,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: CustomText(
                  tax.name,
                  fontSize: 13.5.rf(context),
                  fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
                  color: isCurrent ? context.primary : context.textPrimary,
                  maxLines: 1,
                ),
              ),
              8.rwSizedBox(context),
              CustomText(
                '${_formatRate(tax.rate)}%',
                fontSize: 12.5.rf(context),
                fontWeight: FontWeight.w600,
                color: context.primary,
              ),
            ],
          ),
        );
      }).toList(),
    );

    if (picked == null || !mounted) return;
    HapticFeedback.selectionClick();
    final entry = currentEntries[index];
    entry.selectedTax = picked;
    entry.nameController.text = picked.name;
    entry.rateController.text = _formatRate(picked.rate);
    _entriesNotifier.value = List<TaxChargeEntry>.from(currentEntries);
    _formKey.currentState?.validate();
  }

  Future<void> _apply() async {
    if (_isSavingNotifier.value) return;
    if (!(_formKey.currentState?.validate() ?? true)) return;

    final updatedTaxes = _entriesNotifier.value
        .where((entry) => entry.selectedTax != null)
        .map(
          (entry) => TaxChargeModel(
            id: entry.selectedTax!.id,
            name: entry.selectedTax!.name,
            rate: entry.rate,
          ),
        )
        .toList();

    HapticFeedback.lightImpact();
    final onSave = widget.onSave;
    if (onSave != null) {
      _isSavingNotifier.value = true;
      widget.onLoadingChanged(true);
      final saved = await onSave(updatedTaxes);
      if (!mounted) return;
      _isSavingNotifier.value = false;
      widget.onLoadingChanged(false);
      if (saved) {
        Get.back<List<TaxChargeModel>>(result: updatedTaxes);
      }
      return;
    }

    Get.back<List<TaxChargeModel>>(result: updatedTaxes);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FetchTaxessCubit, FetchTaxessState>(
      listener: (context, state) {
        if (state is FetchTaxessSuccess && state.taxes.isNotEmpty) {
          _syncInitialEntries(state.taxes);
        }
      },
      builder: (context, state) {
        if (state is FetchTaxessInitial || state is FetchTaxessInProgress) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 36.rh(context)),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        if (state is FetchTaxessFailure) {
          final errorTitle = state.message.errorMessageKey.trim().isNotEmpty ? state.message.errorMessageKey.tr : state.message.type.titleKey.tr;
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 16.rh(context)),
            child: CustomErrorWidget(
              title: errorTitle,
              image: const ErrorImage(widget: SizedBox.shrink()),
              spacing: 12,
              retry: ErrorRetry(
                height: 44.rh(context),
                onRetry: () => context.read<FetchTaxessCubit>().getTaxes(),
              ),
            ),
          );
        }

        final availableTaxes = state is FetchTaxessSuccess ? state.taxes : const <TaxChargeModel>[];
        if (availableTaxes.isEmpty) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 16.rh(context)),
            child: CustomErrorWidget(
              title: CustomErrorType.noDataFound.titleKey.tr,
              image: const ErrorImage(widget: SizedBox.shrink()),
              spacing: 12,
              retry: ErrorRetry(
                height: 44.rh(context),
                onRetry: () => context.read<FetchTaxessCubit>().getTaxes(),
              ),
            ),
          );
        }

        _syncInitialEntries(availableTaxes);

        return ValueListenableBuilder<bool>(
          valueListenable: _isSavingNotifier,
          builder: (context, isSaving, _) => Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TaxChargesSection(
                  entriesNotifier: _entriesNotifier,
                  availableTaxes: availableTaxes,
                  title: widget.sectionTitle ?? AppLabels.tax.tr,
                  isDisabled: isSaving,
                  onSelectTax: (anchorContext, index) => _selectTaxForRow(anchorContext, index, availableTaxes),
                  onAdd: () => _addEntry(availableTaxes),
                  onRemove: _removeEntry,
                ),
                16.rhSizedBox(context),

                Row(
                  children: [
                    Expanded(
                      child: CustomButton.tonal(
                        text: AppLabels.cancel.tr,
                        height: 44,
                        stretch: true,
                        borderRadius: BorderRadius.circular(12),
                        onPressed: isSaving ? null : () => Get.back<void>(),
                      ),
                    ),
                    10.rwSizedBox(context),
                    Expanded(
                      child: CustomButton.filled(
                        isLoading: isSaving,
                        text: widget.onSave != null ? AppLabels.saveChanges.tr : AppLabels.apply.tr,
                        height: 44,
                        stretch: true,
                        borderRadius: BorderRadius.circular(12),
                        onPressed: isSaving ? null : _apply,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
