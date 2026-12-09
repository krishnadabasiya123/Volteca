import 'dart:developer';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/customer/cubits/add_customer_cubit.dart';
import 'package:voltaca/features/customer/cubits/get_city_cubit.dart';
import 'package:voltaca/features/customer/cubits/get_country_cubit.dart';
import 'package:voltaca/features/customer/cubits/get_state_cubit.dart';
import 'package:voltaca/features/customer/cubits/update_customer_cubit.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/features/customer/widgets/city_picker_dialogur.dart';
import 'package:voltaca/features/customer/widgets/country_picker_dialogue.dart';
import 'package:voltaca/features/customer/widgets/state_picker_dialogue.dart';
import 'package:voltaca/utils/extensions/context_extensions.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/validator.dart';

class AddCustomerScreen extends StatefulWidget {
  const AddCustomerScreen({this.customer, this.isEdit = false, super.key});

  final bool isEdit;
  final CustomerModel? customer;

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();

  static Widget route() {
    final args = (Get.arguments as Map<String, dynamic>?) ?? {};
    final isEdit = args['isEdit'] as bool? ?? false;
    final customer = args['customer'] as CustomerModel?;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => GetCountryCubit(),
        ),
        BlocProvider(
          create: (context) => GetStateCubit(),
        ),
        BlocProvider(
          create: (context) => GetCityCubit(),
        ),
        BlocProvider(
          create: (context) => AddCustomerCubit(),
        ),

        BlocProvider(
          create: (context) => UpdateCustomerCubit(),
        ),
      ],
      child: AddCustomerScreen(
        isEdit: isEdit,
        customer: customer,
      ),
    );
  }
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();

  ValueNotifier<int> selectedCountryId = ValueNotifier<int>(-1);
  ValueNotifier<int> selectedStateId = ValueNotifier<int>(-1);
  ValueNotifier<int> selectedCityId = ValueNotifier<int>(-1);

  // Focus Nodes
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _addressFocus = FocusNode();
  final FocusNode _countryFocus = FocusNode();
  final FocusNode _stateFocus = FocusNode();
  final FocusNode _cityFocus = FocusNode();
  final FocusNode _pincodeFocus = FocusNode();

  String _selectedCountryCode = '+91';
  String _selectedIsoCode = 'IN';

  @override
  void initState() {
    super.initState();
    context.read<GetCountryCubit>().getCountry();
    log('widget.isEdit ${widget.isEdit}');
    if (widget.isEdit && widget.customer != null) {
      final c = widget.customer!;
      _nameController.text = c.name;
      _phoneController.text = c.phone;
      _emailController.text = c.email;
      _addressController.text = c.address;
      _pincodeController.text = c.pincode;
      _selectedCountryCode = c.countryCode.isNotEmpty ? c.countryCode : '+91';

      selectedCountryId.value = c.countryId > 0 ? c.countryId : -1;
      selectedStateId.value = c.stateId > 0 ? c.stateId : -1;
      selectedCityId.value = c.cityId > 0 ? c.cityId : -1;

      if (selectedCountryId.value != -1) {
        final data = context.read<GetCountryCubit>().getCountryById(selectedCountryId.value);
        _countryController.text = data?.name ?? '';
      }
      if (selectedStateId.value != -1) {
        final data = context.read<GetStateCubit>().getStateById(selectedStateId.value);
        _stateController.text = data?.name ?? '';
      }
      if (selectedCityId.value != -1) {
        final data = context.read<GetCityCubit>().getCityById(selectedCityId.value);
        _cityController.text = data?.name ?? '';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    selectedCountryId.dispose();
    selectedStateId.dispose();
    selectedCityId.dispose();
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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          return;
        }
        if (context.read<AddCustomerCubit>().state is! AddCustomerLoading && context.read<UpdateCustomerCubit>().state is! UpdateCustomerLoading) {
          Get.back();
        }
      },
      child: AppScaffold(
        appBar: CustomAppBar(
          title: widget.isEdit ? AppLabels.editCustomer.tr : AppLabels.addCustomer.tr,
          onTapBackButton: () {
            if (context.read<AddCustomerCubit>().state is! AddCustomerLoading && context.read<UpdateCustomerCubit>().state is! UpdateCustomerLoading) {
              Get.back();
            }
          },
        ),
        bottomNavigation: BlocBuilder<GetCountryCubit, GetCountryState>(
          builder: (context, countryState) {
            return BlocBuilder<GetStateCubit, GetStateState>(
              builder: (context, stateState) {
                return BlocBuilder<GetCityCubit, GetCityState>(
                  builder: (context, cityState) {
                    return BlocConsumer<UpdateCustomerCubit, UpdateCustomerState>(
                      listener: (context, updateState) {
                        if (updateState is UpdateCustomerSucess) {
                          context.snackbar(updateState.message);
                          Get.back(result: updateState.customer);
                        }

                        if (updateState is UpdateCustomerFailure) {
                          context.snackbar(updateState.error.errorMessageKey, type: AppSnackType.error);
                        }
                      },
                      builder: (context, updateState) {
                        return BlocConsumer<AddCustomerCubit, AddCustomerState>(
                          listener: (context, addState) {
                            if (addState is AddCustomerSucess) {
                              context.snackbar(addState.message);
                              Get.back(result: addState.customer);
                            }

                            if (addState is AddCustomerFailure) {
                              context.snackbar(addState.error.errorMessageKey, type: AppSnackType.error);
                            }
                          },
                          builder: (context, addState) {
                            final disable = countryState is GetCountryLoading || stateState is GetStateLoading || cityState is GetCityLoading;
                            final isAddLoading = addState is AddCustomerLoading;
                            final isUpdateLoading = updateState is UpdateCustomerLoading;

                            return Container(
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
                                isLoading: widget.isEdit ? isUpdateLoading : isAddLoading,
                                text: widget.isEdit ? AppLabels.updateCustomer.tr : AppLabels.saveCustomer.tr,

                                stretch: true,
                                height: 48.rh(context),
                                borderRadius: BorderRadius.circular(14),
                                onPressed: disable
                                    ? null
                                    : () {
                                        HapticFeedback.lightImpact();
                                        if (_formKey.currentState!.validate()) {
                                          if (widget.isEdit) {
                                            context.read<UpdateCustomerCubit>().updateCustomer(
                                              customerId: widget.customer!.id,
                                              customerName: _nameController.text.trim(),
                                              phoneNumber: _phoneController.text.trim(),
                                              email: _emailController.text.trim(),
                                              address: _addressController.text.trim(),
                                              countryId: selectedCountryId.value,
                                              stateId: selectedStateId.value,
                                              cityId: selectedCityId.value,
                                              pincode: _pincodeController.text.trim(),
                                              countryCode: _selectedCountryCode,
                                            );
                                          } else {
                                            context.read<AddCustomerCubit>().addCustomer(
                                              customerName: _nameController.text.trim(),
                                              phoneNumber: _phoneController.text.trim(),
                                              email: _emailController.text.trim(),
                                              address: _addressController.text.trim(),
                                              countryId: selectedCountryId.value,
                                              stateId: selectedStateId.value,
                                              cityId: selectedCityId.value,
                                              pincode: _pincodeController.text.trim(),
                                              countryCode: _selectedCountryCode,
                                            );
                                          }
                                        }
                                      },
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            );
          },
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
                          setState(() {
                            if (countryCode.dialCode != null) {
                              _selectedCountryCode = countryCode.dialCode!;
                            }
                            if (countryCode.code != null) {
                              _selectedIsoCode = countryCode.code!; // "IN", "UG", etc.
                            }
                          });
                          if (_phoneController.text.isNotEmpty) {
                            _formKey.currentState?.validate();
                          }
                        },
                        // initialSelection: '+256',
                        initialSelection: 'IN',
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

                      hintText: AppLabels.addressHint.tr,
                      maxLines: 3,
                      keyboardType: TextInputType.streetAddress,
                      borderRadius: 14,
                      fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                    ),
                    14.rhSizedBox(context),

                    // City & District Side by Side
                    // CustomTextField(
                    //   controller: _countryController,
                    //   focusNode: _countryFocus,
                    //   nextFocus: _stateFocus,

                    //   isRequired: true,
                    //   hintText: AppLabels.countryHint.tr,
                    //   textInputAction: TextInputAction.next,
                    //   borderRadius: 14,
                    //   fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                    // ),
                    _buildCountryField(),
                    14.rhSizedBox(context),
                    _buildStateField(),

                    // District
                    // CustomTextField(
                    //   controller: _stateController,
                    //   focusNode: _stateFocus,
                    //   nextFocus: _cityFocus,

                    //   hintText: AppLabels.stateHint.tr,
                    //   textInputAction: TextInputAction.next,
                    //   borderRadius: 14,
                    //   fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                    // ),
                    14.rhSizedBox(context),
                    _buildCityField(),
                    // CustomTextField(
                    //   controller: _cityController,
                    //   focusNode: _cityFocus,
                    //   nextFocus: _pincodeFocus,
                    //   hintText: AppLabels.cityHint.tr,
                    //   textInputAction: TextInputAction.next,
                    //   borderRadius: 14,
                    //   fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                    // ),
                    14.rhSizedBox(context),

                    // Pincode
                    CustomTextField(
                      controller: _pincodeController,
                      focusNode: _pincodeFocus,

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
      ),
    );
  }

  Widget _buildCountryField() {
    return BlocConsumer<GetCountryCubit, GetCountryState>(
      listener: (context, state) async {
        // if (state is GetCountrySuccess) {
        //   final countries = state.countries;
        //   if (countries.isNotEmpty && selectedCountryId.value == -1) {
        //     _countryController.text = countries.first.name;
        //     selectedCountryId.value = countries.first.id;
        //     context.read<GetStateCubit>().getState(countryId: countries.first.id);
        //   }
        // }
      },
      builder: (context, state) {
        final isLoading = state is GetCountryLoading;
        final isFailure = state is GetCountryFailure;

        return Column(
          children: [
            CustomTextField(
              controller: _countryController,
              focusNode: _countryFocus,
              nextFocus: _stateFocus,

              hintText: isLoading
                  ? AppLabels.pleaseWait.tr
                  : isFailure
                  ? AppLabels.errorOccured.tr
                  : AppLabels.countryHint.tr,
              fillColor: context.scheme.surface,
              readOnly: true,

              onTap: () {
                final cubit = context.read<GetCountryCubit>();

                if (!isLoading && !isFailure) {
                  showDialog<void>(
                    barrierDismissible: cubit.state is! GetCountryLoading,
                    context: context,
                    builder: (_) => BlocProvider.value(
                      value: cubit,
                      child: CountryPickerDialog(
                        onSelected: (item) {
                          _countryController.text = item.label;
                          selectedCountryId.value = int.parse(item.value);
                          _stateController.clear();
                          _cityController.clear();
                          selectedStateId.value = -1;
                          selectedCityId.value = -1;
                          context.read<GetStateCubit>().getState(
                            countryId: selectedCountryId.value,
                          );
                        },
                      ),
                    ),
                  ).then((value) {
                    cubit.clearSearch();
                  });
                }
              },
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: state is GetCountryFailure
                  ? Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: CustomText(
                                state.exception.errorMessageKey.tr,
                                color: context.color.error,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                context.read<GetCountryCubit>().getCountry();
                              },
                              child: CustomText(
                                AppLabels.retryLbl.tr,
                                color: context.color.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStateField() {
    return BlocConsumer<GetStateCubit, GetStateState>(
      listener: (context, state) {
        if (state is GetStateLoaded) {
          // final states = state.states;
          // if (states.isNotEmpty && selectedStateId.value == -1) {
          //   _stateController.text = states.first.name;
          //   selectedStateId.value = states.first.id;
          //   context.read<GetCityCubit>().getCity(stateId: states.first.id);
          // }
          context.read<GetCityCubit>().getCity(stateId: selectedStateId.value);
        }
      },
      builder: (context, state) {
        final isLoading = state is GetStateLoading;
        final isError = state is GetStateError;
        return Column(
          children: [
            CustomTextField(
              controller: _stateController,
              focusNode: _stateFocus,
              nextFocus: _cityFocus,
              hintText: isLoading
                  ? AppLabels.pleaseWait.tr
                  : isError
                  ? AppLabels.errorOccured.tr
                  : AppLabels.stateHint.tr,
              fillColor: context.scheme.surface,
              readOnly: true,
              onTap: () {
                final cubit = context.read<GetStateCubit>();

                if (selectedCountryId.value == -1) {
                  context.showSnack(AppLabels.pleaseSelectDistrictFirst.tr);
                  return;
                }
                if (!isError && !isLoading) {
                  showDialog<void>(
                    barrierDismissible: cubit.state is! GetStateCubit,
                    context: context,
                    builder: (_) => BlocProvider.value(
                      value: cubit,
                      child: StatePickerDialog(
                        selectedCountryId: selectedCountryId,
                        onSelected: (item) {
                          _stateController.text = item.label;
                          selectedStateId.value = int.parse(item.value);
                          _cityController.clear();
                          selectedCityId.value = -1;
                          context.read<GetCityCubit>().getCity(
                            stateId: selectedStateId.value,
                          );
                        },
                      ),
                    ),
                  ).then((value) {
                    cubit.clearSearch();
                  });
                }
              },
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: state is GetStateError
                  ? Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: CustomText(
                                state.exception.errorMessageKey.tr,
                                color: context.color.error,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                context.read<GetStateCubit>().getState(countryId: selectedCountryId.value);
                              },
                              child: CustomText(
                                AppLabels.retryLbl.tr,
                                color: context.color.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCityField() {
    return BlocConsumer<GetCityCubit, GetCityState>(
      listener: (context, state) {
        // if (state is GetCityLoaded) {
        //   final cities = state.cities;
        //   if (cities.isNotEmpty && selectedCityId.value == -1) {
        //     _cityController.text = cities.first.name;
        //     selectedCityId.value = cities.first.id;
        //   }
        // }
      },
      builder: (context, state) {
        final isLoading = state is GetCityLoading;
        final isError = state is GetCityError;
        return Column(
          children: [
            CustomTextField(
              controller: _cityController,
              focusNode: _cityFocus,

              hintText: isLoading
                  ? AppLabels.pleaseWait.tr
                  : isError
                  ? AppLabels.errorOccured.tr
                  : AppLabels.cityHint.tr,
              fillColor: context.scheme.surface,
              readOnly: true,
              onTap: () {
                final cubit = context.read<GetCityCubit>();

                if (selectedStateId.value == -1) {
                  context.showSnack(AppLabels.pleaseSelectStateFirst.tr);
                  return;
                }
                if (!isError && !isLoading) {
                  showDialog<void>(
                    barrierDismissible: cubit.state is! GetCityLoading,
                    context: context,
                    builder: (context) => BlocProvider.value(
                      value: cubit,
                      child: CityPickerDialogue(
                        selectedStateId: selectedStateId,
                        onSelected: (item) {
                          _cityController.text = item.label;
                          selectedCityId.value = int.parse(item.value);
                        },
                      ),
                    ),
                  ).then((value) {
                    cubit.clearSearch();
                  });
                }
              },
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: state is GetCityError
                  ? Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: CustomText(
                                state.exception.errorMessageKey.tr,
                                color: context.color.error,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                context.read<GetCityCubit>().getCity(stateId: selectedStateId.value);
                              },
                              child: CustomText(
                                AppLabels.retryLbl.tr,
                                color: context.color.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }
}
