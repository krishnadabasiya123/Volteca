import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/commons/widgets/theme_toggle_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/widgets/empty_products_card.dart';
import 'package:voltaca/features/quotation/widgets/quotation_product_card.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class AddOrderScreen extends StatefulWidget {
  const AddOrderScreen({super.key, this.isEdit = false});

  final bool isEdit;

  @override
  State<AddOrderScreen> createState() => _AddOrderScreenState();

  static Widget route() {
    final args = Get.arguments as Map<String, dynamic>?;
    final isEdit = args?['isEdit'] as bool? ?? false;
    return AddOrderScreen(isEdit: isEdit);
  }
}

class _AddOrderScreenState extends State<AddOrderScreen> {
  int _step = 0; // 0 = Make Sales Order, 1 = Review & Place Order
  final TextEditingController _extraChargesController = TextEditingController();
  final List<Product> _dummyItems = [];

  CustomerModel? customerModel;

  @override
  void dispose() {
    _extraChargesController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (_step == 1) {
      setState(() => _step = 0);
    } else {
      Get.back<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step == 1) {
          setState(() => _step = 0);
        }
      },
      child: AppScaffold(
        appBar: CustomAppBar(
          title: _step == 0 ? AppLabels.makeSalesOrder.tr : AppLabels.reviewAndPlaceOrder.tr,
          onTapBackButton: _handleBack,
          actions: const [
            Center(child: ThemeToggleWidget()),
          ],
        ),
        bottomNavigation: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.rw(context), 8.rh(context), 14.rw(context), 12.rh(context)),
            child: CustomButton.filled(
              text: _step == 0 ? AppLabels.continueText.tr : AppLabels.generateOrder.tr,
              icon: _step == 0 ? Icon(Icons.arrow_forward_rounded, size: 18.rh(context), color: Colors.white) : null,
              iconPosition: AppButtonIconPosition.trailing,
              stretch: true,
              height: 48,
              borderRadius: BorderRadius.circular(14),
              onPressed: () {
                HapticFeedback.lightImpact();
                if (_step == 0) {
                  setState(() => _step = 1);
                }
              },
            ),
          ),
        ),
        body: Column(
          children: [
            // Stepper Progress Bar (Step 1 of 2 / Step 2 of 2)
            _buildStepIndicator(isDark),

            // Step Body
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                layoutBuilder: (currentChild, previousChildren) {
                  return Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      ...previousChildren,
                      ?currentChild,
                    ],
                  );
                },
                child: _step == 0 ? _buildStepOne(isDark) : _buildStepTwo(isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator(bool isDark) {
    return Padding(
      padding: EdgeInsets.fromLTRB(14.rw(context), 8.rh(context), 14.rw(context), 6.rh(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 4.rh(context),
                  decoration: BoxDecoration(
                    color: context.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              8.rwSizedBox(context),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 4.rh(context),
                  decoration: BoxDecoration(
                    color: _step == 1 ? context.primary : (isDark ? Colors.white.withValues(alpha: 0.14) : const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
          6.rhSizedBox(context),
          CustomText(
            '${AppLabels.step.tr} ${_step + 1} ${AppLabels.ofText.tr} 2',
            fontSize: 11.5.rf(context),
            fontWeight: FontWeight.w500,
            color: context.textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildStepOne(bool isDark) {
    return SizedBox.expand(
      key: const ValueKey('step_1'),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(14.rw(context), 6.rh(context), 14.rw(context), 20.rh(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Customer Selector Card
            GestureDetector(
              onTap: widget.isEdit
                  ? null
                  : () async {
                      final value = await Get.toNamed<dynamic>(Routes.customerScreen, arguments: {'isFromOrderScreen': true}, preventDuplicates: false);
                      if (value is CustomerModel) {
                        setState(() {
                          customerModel = value;
                        });
                      }
                    },
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: EdgeInsets.all(14.rw(context)),
                decoration: BoxDecoration(
                  color: context.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: context.primary.withValues(alpha: isDark ? 0.35 : 0.25),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (customerModel == null || customerModel!.name.isEmpty) ...[
                            CustomText(
                              AppLabels.selectCustomer.tr,
                              fontSize: 14.5.rf(context),
                              fontWeight: FontWeight.w500,
                              color: context.textPrimary,
                              maxLines: 1,
                            ),
                          ] else ...[
                            CustomText(
                              customerModel!.name,
                              fontSize: 14.5.rf(context),
                              fontWeight: FontWeight.w500,
                              color: context.textPrimary,
                              maxLines: 1,
                            ),
                            3.rhSizedBox(context),
                            CustomText(
                              '${customerModel!.countryCode} ${customerModel!.phone}',
                              fontSize: 12.rf(context),
                              fontWeight: FontWeight.w400,
                              color: context.textSecondary,
                              maxLines: 1,
                            ),
                          ],

                          // CustomText(
                          //   'Kutch Engineering Works',
                          //   fontSize: 14.5.rf(context),
                          //   fontWeight: FontWeight.w500,
                          //   color: context.textPrimary,
                          //   maxLines: 1,
                          // ),
                          // 3.rhSizedBox(context),
                          // CustomText(
                          //   '+91 98251 22334  •  Bhuj, Gujarat',
                          //   fontSize: 12.rf(context),
                          //   fontWeight: FontWeight.w400,
                          //   color: context.textSecondary,
                          //   maxLines: 1,
                          // ),
                        ],
                      ),
                    ),
                    if (!widget.isEdit) ...[
                      8.rwSizedBox(context),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.rw(context),
                          vertical: 5.rh(context),
                        ),
                        decoration: BoxDecoration(
                          color: context.primary.withValues(alpha: isDark ? 0.20 : 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: CustomText(
                          AppLabels.change.tr,
                          fontSize: 11.5.rf(context),
                          fontWeight: FontWeight.w600,
                          color: context.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            16.rhSizedBox(context),

            // Selected Items Header + Add Product Navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  '${AppLabels.selectedItems.tr} (${_dummyItems.length})',
                  fontSize: 14.rf(context),
                  fontWeight: FontWeight.w500,
                  color: context.textPrimary,
                ),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    if (customerModel == null) {
                      context.showSnack(AppLabels.pleaseSelectCustomer.tr);
                      return;
                    }
                    Get.toNamed<dynamic>(
                      Routes.productScreen,
                      arguments: {
                        'isFromOrder': true,
                        'customer': customerModel,
                      },
                    );
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.rw(context), vertical: 5.rh(context)),
                    decoration: BoxDecoration(
                      color: context.primary.withValues(alpha: isDark ? 0.20 : 0.10),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_rounded, size: 15.rh(context), color: context.primary),
                        4.rwSizedBox(context),
                        CustomText(
                          AppLabels.addProduct.tr,
                          fontSize: 12.rf(context),
                          fontWeight: FontWeight.w500,
                          color: context.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            10.rhSizedBox(context),

            // Empty State vs Selected Products List
            if (_dummyItems.isEmpty)
              EmptyProductsCard(
                description: AppLabels.noOrderProductsSelectedDesc.tr,
                // onAddTap: () {
                //   HapticFeedback.lightImpact();
                //   Get.toNamed<void>(Routes.productScreen);
                // },
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: context.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: context.border.withValues(alpha: isDark ? 0.30 : 0.60),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _dummyItems.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    indent: 12.rw(context),
                    endIndent: 12.rw(context),
                    color: context.border.withValues(alpha: isDark ? 0.25 : 0.45),
                  ),
                  itemBuilder: (context, index) {
                    final product = _dummyItems[index];
                    final unitName = product.unit;
                    const displayQty = 2;

                    return QuotationProductCard(
                      name: product.name,
                      image: product.image,
                      unitName: unitName,
                      unitPrice: '₹${product.sellPrice.toInt()}',
                      totalQty: displayQty,
                      totalPrice: '₹${(product.sellPrice * displayQty).toInt()}',
                      accentColor: context.primary,
                      isGrouped: true,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepTwo(bool isDark) {
    return SizedBox.expand(
      key: const ValueKey('step_2'),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(14.rw(context), 6.rh(context), 14.rw(context), 20.rh(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Customer Review

            // Additional Charges
            CustomText(
              AppLabels.additionalCharges.tr,
              fontSize: 14.rf(context),
              fontWeight: FontWeight.w500,
              color: context.textPrimary,
            ),
            8.rhSizedBox(context),
            _cardBox(
              isDark,
              child: CustomTextField(
                controller: _extraChargesController,
                labelText: AppLabels.extraCharges.tr,
                fontWeight: FontWeight.w500,
                labelFontWeight: FontWeight.w500,
                height: 46,
                hintText: '0',
                keyboardType: TextInputType.number,
                borderRadius: 12,
              ),
            ),

            16.rhSizedBox(context),

            // Order Summary
            CustomText(
              AppLabels.orderSummary.tr,
              fontSize: 14.rf(context),
              fontWeight: FontWeight.w500,
              color: context.textPrimary,
            ),
            8.rhSizedBox(context),
            _cardBox(
              isDark,
              child: Column(
                children: [
                  _summaryRow('${AppLabels.itemsSubtotal.tr} (${_dummyItems.length} ${AppLabels.items.tr})', '₹10,96,800'),
                  8.rhSizedBox(context),
                  _summaryRow('${AppLabels.gstLabel.tr} (18%)', '₹1,97,424'),
                  8.rhSizedBox(context),
                  _summaryRow(AppLabels.extraChargesLabel.tr, '+₹0'),
                  10.rhSizedBox(context),
                  Divider(height: 1, color: context.border.withValues(alpha: isDark ? 0.30 : 0.55)),
                  10.rhSizedBox(context),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                        AppLabels.totalAmount.tr.toUpperCase(),
                        fontSize: 13.rf(context),
                        fontWeight: FontWeight.w500,
                        color: context.textPrimary,
                      ),
                      CustomText(
                        '₹12,94,224',
                        fontSize: 18.rf(context),
                        fontWeight: FontWeight.w500,
                        color: context.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardBox(bool isDark, {required Widget child}) {
    return Container(
      padding: EdgeInsets.all(14.rw(context)),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.border.withValues(alpha: isDark ? 0.30 : 0.60),
        ),
      ),
      child: child,
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomText(
          label.tr,
          fontSize: 13.rf(context),
          fontWeight: FontWeight.w400,
          color: context.textSecondary,
        ),
        CustomText(
          value.tr,
          fontSize: 13.rf(context),
          fontWeight: FontWeight.w500,
          color: context.textPrimary,
        ),
      ],
    );
  }
}
