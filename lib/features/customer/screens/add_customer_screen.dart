import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/validator.dart';

class AddCustomerScreen extends StatefulWidget {
  const AddCustomerScreen({super.key});

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _districtController;
  late final TextEditingController _pincodeController;

  // Focus Nodes
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _addressFocus = FocusNode();
  final FocusNode _cityFocus = FocusNode();
  final FocusNode _districtFocus = FocusNode();
  final FocusNode _pincodeFocus = FocusNode();

  final String _selectedCountryCode = '+91';
  final String _selectedIsoCode = 'UG';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _addressController = TextEditingController();
    _cityController = TextEditingController();
    _districtController = TextEditingController();
    _pincodeController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  Widget _buildCardContainer({
    required BuildContext context,
    required List<Widget> children,
  }) {
    return Container(
      padding: EdgeInsets.all(16.rw(context)),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.border.withValues(
            alpha: context.isDark ? 0.35 : 0.65,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: context.isDark ? 0.25 : 0.04,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: CustomAppBar(
        title: AppLabels.addCustomer.tr,
        onTapBackButton: () => Get.back<void>(),
      ),
      bottomNavigation: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 16.rw(context),
          vertical: 12.rh(context),
        ),
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(24),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: context.isDark ? 0.25 : 0.05,
              ),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: CustomButton.filled(
          text: AppLabels.saveCustomer.tr,

          stretch: true,
          height: 48.rh(context),
          borderRadius: BorderRadius.circular(14),
          onPressed: () {
            HapticFeedback.lightImpact();
            Get.back<void>();
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: 12.rw(context),
          vertical: 10.rh(context),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Section 1: Basic Information Title (Outside Container)
              Padding(
                padding: EdgeInsets.only(left: 4.rw(context)),
                child: CustomText(
                  AppLabels.basicInfo.tr,
                  fontSize: 16.rf(context),
                  fontWeight: FontWeight.w500,
                  color: context.textPrimary,
                ),
              ),
              10.rhSizedBox(context),

              // Section 1 Container
              _buildCardContainer(
                context: context,
                children: [
                  // Customer / Business Name
                  CustomTextField(
                    controller: _nameController,
                    focusNode: _nameFocus,
                    nextFocus: _phoneFocus,
                    isRequired: true,
                    hintText: AppLabels.customerNameHint.tr,
                    textInputAction: TextInputAction.next,
                    borderRadius: 14,
                    fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                  ),
                  14.rhSizedBox(context),

                  // Phone Number
                  CustomTextField(
                    controller: _phoneController,
                    focusNode: _phoneFocus,
                    nextFocus: _emailFocus,
                    hintText: AppLabels.phoneNumberLbl.tr,
                    isRequired: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    validator: (value) {
                      return Validator.isValidPhone(value, _selectedIsoCode);
                    },
                    fillColor: context.scheme.surface,
                    prefixIcon: CountryCodePicker(
                      onChanged: (countryCode) {
                        // setState(() {
                        //   if (countryCode.dialCode != null) {
                        //     _selectedCountryCode = countryCode.dialCode;
                        //   }
                        //   if (countryCode.code != null) {
                        //     _selectedIsoCode = countryCode.code; // "IN", "UG", etc.
                        //   }
                        // });
                        if (_phoneController.text.isNotEmpty) {
                          _formKey.currentState?.validate();
                        }
                      },
                      // initialSelection: '+256',
                      initialSelection: 'UG',
                      flagWidth: 24,
                      textStyle: TextStyle(
                        fontSize: 14,
                        color: context.scheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                      dialogBackgroundColor: context.scheme.surface,
                      dialogTextStyle: TextStyle(
                        color: context.scheme.onSurface,
                      ),
                      searchStyle: TextStyle(
                        color: context.scheme.onSurface,
                      ),
                      searchDecoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.search,
                          color: context.scheme.onSurface,
                        ),
                        hintStyle: TextStyle(
                          color: context.scheme.onSurface.withValues(
                            alpha: 0.5,
                          ),
                        ),

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      closeIcon: Icon(
                        Icons.close,
                        color: context.scheme.onSurface,
                      ),
                    ),
                  ),
                  14.rhSizedBox(context),

                  // Email Address
                  CustomTextField(
                    controller: _emailController,
                    focusNode: _emailFocus,
                    nextFocus: _addressFocus,
                    hintText: AppLabels.emailHint.tr,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    borderRadius: 14,
                    fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                  ),
                ],
              ),

              10.rhSizedBox(context),

              // Section 2: Address & Location Title (Outside Container)
              Padding(
                padding: EdgeInsets.only(left: 4.rw(context)),
                child: CustomText(
                  AppLabels.addressInfo.tr,
                  fontSize: 16.rf(context),
                  fontWeight: FontWeight.w500,
                  color: context.textPrimary,
                ),
              ),
              10.rhSizedBox(context),

              // Section 2 Container
              _buildCardContainer(
                context: context,
                children: [
                  // Address Field (Multi-line)
                  CustomTextField(
                    controller: _addressController,

                    focusNode: _addressFocus,
                    nextFocus: _cityFocus,
                    isRequired: true,

                    hintText: AppLabels.addressHint.tr,
                    maxLines: 3,
                    keyboardType: TextInputType.streetAddress,
                    borderRadius: 14,
                    fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                  ),
                  14.rhSizedBox(context),

                  // City & District Side by Side
                  CustomTextField(
                    controller: _cityController,
                    focusNode: _cityFocus,
                    nextFocus: _districtFocus,

                    isRequired: true,
                    hintText: AppLabels.cityHint.tr,
                    textInputAction: TextInputAction.next,
                    borderRadius: 14,
                    fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                  ),
                  14.rhSizedBox(context),

                  // District
                  CustomTextField(
                    controller: _districtController,
                    focusNode: _districtFocus,
                    nextFocus: _pincodeFocus,

                    hintText: AppLabels.districtHint.tr,
                    textInputAction: TextInputAction.next,
                    borderRadius: 14,
                    fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                  ),
                  14.rhSizedBox(context),

                  // Pincode
                  CustomTextField(
                    controller: _pincodeController,
                    focusNode: _pincodeFocus,

                    isRequired: true,
                    hintText: AppLabels.pincodeHint.tr,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    maxLength: 6,
                    borderRadius: 14,
                    fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                  ),
                ],
              ),

              24.rhSizedBox(context),
            ],
          ),
        ),
      ),
    );
  }
}
