import 'dart:io';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:voltaca/commons/cubits/user_detail_cubit.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/customer/cubits/get_city_cubit.dart';
import 'package:voltaca/features/customer/cubits/get_country_cubit.dart';
import 'package:voltaca/features/customer/cubits/get_state_cubit.dart';
import 'package:voltaca/features/customer/widgets/city_picker_dialogur.dart';
import 'package:voltaca/features/customer/widgets/country_picker_dialogue.dart';
import 'package:voltaca/features/customer/widgets/state_picker_dialogue.dart';
import 'package:voltaca/features/profile/cubits/update_profile_cubit.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/validator.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  static Widget route() {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => GetCountryCubit()),
        BlocProvider(create: (_) => GetStateCubit()),
        BlocProvider(create: (_) => GetCityCubit()),
        BlocProvider(create: (_) => UpdateProfileCubit()),
      ],
      child: const EditProfileScreen(),
    );
  }

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _designationController;
  late final TextEditingController _addressController;
  late final TextEditingController _countryController;
  late final TextEditingController _stateController;
  late final TextEditingController _cityController;
  late final TextEditingController _pincodeController;

  String _selectedCountryCode = '+91';
  String _selectedIsoCode = 'IN';

  final ValueNotifier<File?> _selectedImage = ValueNotifier<File?>(null);
  final ValueNotifier<int> _selectedCountryId = ValueNotifier<int>(-1);
  final ValueNotifier<int> _selectedStateId = ValueNotifier<int>(-1);
  final ValueNotifier<int> _selectedCityId = ValueNotifier<int>(-1);

  @override
  void initState() {
    super.initState();
    final userState = context.read<UserDetailsCubit>().state;
    final user = userState is UserDetailsSuccess ? userState.profileData : null;

    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.mobileNumber ?? '');
    _designationController = TextEditingController(text: user?.designation ?? '');
    _addressController = TextEditingController(text: user?.address ?? '');
    _countryController = TextEditingController();
    _stateController = TextEditingController();
    _cityController = TextEditingController();
    _pincodeController = TextEditingController(text: user?.pincode ?? '');

    if (user != null) {
      if (user.countryCode.isNotEmpty) {
        _selectedCountryCode = user.countryCode;
      }
      if (user.countryId > 0) _selectedCountryId.value = user.countryId;
      if (user.stateId > 0) _selectedStateId.value = user.stateId;
      if (user.cityId > 0) _selectedCityId.value = user.cityId;
    }

    context.read<GetCountryCubit>().getCountry();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _designationController.dispose();
    _addressController.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    _selectedImage.dispose();
    _selectedCountryId.dispose();
    _selectedStateId.dispose();
    _selectedCityId.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  void _onSubmit() {
    HapticFeedback.lightImpact();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_selectedCountryId.value <= 0) {
      context.showSnack(AppLabels.countryHint.tr, type: AppSnackType.error);
      return;
    }
    if (_selectedStateId.value <= 0) {
      context.showSnack(AppLabels.stateHint.tr, type: AppSnackType.error);
      return;
    }
    if (_selectedCityId.value <= 0) {
      context.showSnack(AppLabels.cityHint.tr, type: AppSnackType.error);
      return;
    }

    context.read<UpdateProfileCubit>().updateProfile(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      countryCode: _selectedCountryCode,
      mobileNumber: _phoneController.text.trim(),
      designation: _designationController.text.trim(),
      address: _addressController.text.trim(),
      countryId: _selectedCountryId.value,
      stateId: _selectedStateId.value,
      cityId: _selectedCityId.value,
      pincode: _pincodeController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UpdateProfileCubit, UpdateProfileState>(
      listener: (context, state) {
        if (state is UpdateProfileSuccess) {
          context.read<UserDetailsCubit>().updateProfileLocally(state.userDetails);
          context.showSnack(
            state.message,
            type: AppSnackType.success,
          );
          Get.back<void>();
        }
        if (state is UpdateProfileFailure) {
          context.showSnack(
            state.exception.errorMessageKey.tr,
            type: AppSnackType.error,
          );
        }
      },
      builder: (context, updateState) {
        final isUpdating = updateState is UpdateProfileInProgress;

        return AppScaffold(
          appBar: CustomAppBar(
            title: AppLabels.editProfile.tr,
            onTapBackButton: () {
              if (!isUpdating) Get.back<void>();
            },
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
                  color: Colors.black.withValues(alpha: context.isDark ? 0.25 : 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: CustomButton.filled(
              text: AppLabels.update.tr,
              stretch: true,
              isLoading: isUpdating,
              height: 48.rh(context),
              borderRadius: BorderRadius.circular(14),
              onPressed: isUpdating ? null : _onSubmit,
            ),
          ),
          body: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: 12.rw(context),
                vertical: 16.rh(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSectionTitle(context, AppLabels.basicInfo.tr),
                  5.rhSizedBox(context),

                  _buildCardContainer(
                    context: context,
                    children: [
                      CustomTextField(
                        controller: _nameController,
                        hintText: AppLabels.nameHint.tr,
                        isRequired: true,
                        borderRadius: 14,
                        fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        validator: (value) => _requiredValidator(value, AppLabels.nameHint.tr),
                      ),
                      10.rhSizedBox(context),
                      CustomTextField(
                        controller: _emailController,
                        hintText: AppLabels.emailHint.tr,
                        isRequired: true,
                        borderRadius: 14,
                        fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: (value) => _requiredValidator(value, AppLabels.emailHint.tr) ?? Validator.isValidEmail(value),
                      ),
                      10.rhSizedBox(context),
                      CustomTextField(
                        controller: _phoneController,
                        hintText: AppLabels.phoneHint.tr,
                        isRequired: true,
                        borderRadius: 14,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (value) => Validator.isValidPhone(value, _selectedIsoCode),
                        fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                        prefixIcon: CountryCodePicker(
                          onInit: (countryCode) {
                            if (countryCode?.code != null) {
                              _selectedIsoCode = countryCode!.code!;
                            }
                          },
                          onChanged: (countryCode) {
                            if (countryCode.dialCode != null) {
                              _selectedCountryCode = countryCode.dialCode!;
                            }
                            if (countryCode.code != null) {
                              _selectedIsoCode = countryCode.code!;
                            }
                            if (_phoneController.text.isNotEmpty) {
                              _formKey.currentState?.validate();
                            }
                          },
                          initialSelection: _selectedCountryCode,
                          flagWidth: 24,
                          textStyle: TextStyle(
                            fontSize: 14,
                            color: context.scheme.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                          dialogBackgroundColor: context.scheme.surface,
                          dialogTextStyle: TextStyle(color: context.scheme.onSurface),
                          searchStyle: TextStyle(color: context.scheme.onSurface),
                          searchDecoration: InputDecoration(
                            prefixIcon: Icon(Icons.search, color: context.scheme.onSurface),
                            hintStyle: TextStyle(
                              color: context.scheme.onSurface.withValues(alpha: 0.5),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          closeIcon: Icon(Icons.close, color: context.scheme.onSurface),
                        ),
                      ),
                      10.rhSizedBox(context),
                      CustomTextField(
                        controller: _designationController,
                        labelText: AppLabels.designation.tr,
                        hintText: AppLabels.designationHint.tr,
                        borderRadius: 14,
                        fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                        textInputAction: TextInputAction.next,
                        labelFontWeight: FontWeight.w500,
                        labelColor: context.textSecondary,
                      ),
                    ],
                  ),

                  5.rhSizedBox(context),
                  _buildSectionTitle(context, AppLabels.addressInfo.tr),
                  5.rhSizedBox(context),

                  _buildCardContainer(
                    context: context,
                    children: [
                      CustomTextField(
                        controller: _addressController,
                        labelText: AppLabels.address.tr,
                        hintText: AppLabels.addressHint.tr,
                        isRequired: true,
                        maxLines: 3,
                        borderRadius: 14,
                        fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                        keyboardType: TextInputType.streetAddress,
                        textInputAction: TextInputAction.next,
                        labelFontWeight: FontWeight.w500,
                        labelColor: context.textSecondary,
                        validator: (value) => _requiredValidator(value, AppLabels.addressHint.tr),
                      ),
                      12.rhSizedBox(context),
                      _buildCountryField(),
                      12.rhSizedBox(context),
                      _buildStateField(),
                      12.rhSizedBox(context),
                      _buildCityField(),
                      12.rhSizedBox(context),
                      CustomTextField(
                        controller: _pincodeController,
                        labelText: AppLabels.pincode.tr,
                        hintText: AppLabels.pincodeHint.tr,
                        isRequired: true,
                        borderRadius: 14,
                        fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (value) => _requiredValidator(value, AppLabels.pincodeHint.tr),
                        labelFontWeight: FontWeight.w500,
                        labelColor: context.textSecondary,
                      ),
                    ],
                  ),
                  20.rhSizedBox(context),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.rw(context)),
      child: CustomText(
        title,
        fontSize: 15.rf(context),
        fontWeight: FontWeight.w500,
        color: context.textSecondary,
        letterSpacing: 1,
      ),
    );
  }

  Widget _buildCardContainer({
    required BuildContext context,
    required List<Widget> children,
  }) {
    return Container(
      padding: EdgeInsets.all(14.rw(context)),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.border.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _buildAvatarPicker(BuildContext context) {
    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 96.rh(context),
            height: 96.rh(context),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.isDark ? context.primary.withValues(alpha: 0.2) : const Color(0xFFE0E7FF),
              border: Border.all(
                color: context.border.withValues(alpha: 0.4),
                width: 2,
              ),
            ),
            clipBehavior: Clip.hardEdge,
            alignment: Alignment.center,
            child: ValueListenableBuilder<File?>(
              valueListenable: _selectedImage,
              builder: (context, selectedFile, _) {
                if (selectedFile != null) {
                  return Image.file(
                    selectedFile,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  );
                }
                return Icon(
                  Icons.person_rounded,
                  size: 48.rh(context),
                  color: context.isDark ? const Color(0xFFA5B4FC) : context.primary,
                );
              },
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: () async {
                final pickedImage = await ImagePicker().pickImage(source: ImageSource.gallery);
                if (pickedImage != null) {
                  _selectedImage.value = File(pickedImage.path);
                }
              },
              child: Container(
                padding: EdgeInsets.all(7.rw(context)),
                decoration: BoxDecoration(
                  color: context.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.card, width: 2.5),
                ),
                child: Icon(Icons.edit, color: Colors.white, size: 14.rh(context)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountryField() {
    return BlocConsumer<GetCountryCubit, GetCountryState>(
      listener: (context, state) {
        if (state is GetCountrySuccess && _selectedCountryId.value > 0) {
          final country = context.read<GetCountryCubit>().getCountryById(_selectedCountryId.value);
          if (country != null) {
            _countryController.text = country.name;
            context.read<GetStateCubit>().getState(countryId: country.id);
          }
        }
      },
      builder: (context, state) {
        final isLoading = state is GetCountryLoading;
        final isFailure = state is GetCountryFailure;
        return CustomTextField(
          controller: _countryController,
          labelText: AppLabels.country.tr,
          hintText: isLoading
              ? AppLabels.pleaseWait.tr
              : isFailure
              ? AppLabels.errorOccured.tr
              : AppLabels.countryHint.tr,
          labelFontWeight: FontWeight.w500,
          labelColor: context.textSecondary,
          borderRadius: 14,
          isRequired: true,
          fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
          readOnly: true,
          suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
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
                      _selectedCountryId.value = int.parse(item.value);
                      _stateController.clear();
                      _cityController.clear();
                      _selectedStateId.value = -1;
                      _selectedCityId.value = -1;
                      context.read<GetStateCubit>().getState(countryId: _selectedCountryId.value);
                    },
                  ),
                ),
              ).then((_) => cubit.clearSearch());
            } else if (isFailure) {
              cubit.getCountry();
            }
          },
        );
      },
    );
  }

  Widget _buildStateField() {
    return BlocConsumer<GetStateCubit, GetStateState>(
      listener: (context, state) {
        if (state is GetStateLoaded && _selectedStateId.value > 0) {
          final matched = context.read<GetStateCubit>().getStateById(_selectedStateId.value);
          if (matched != null) {
            _stateController.text = matched.name;
            context.read<GetCityCubit>().getCity(stateId: matched.id);
          }
        }
      },
      builder: (context, state) {
        final isLoading = state is GetStateLoading;
        final isError = state is GetStateError;
        return CustomTextField(
          controller: _stateController,
          labelText: AppLabels.state.tr,
          hintText: isLoading
              ? AppLabels.pleaseWait.tr
              : isError
              ? AppLabels.errorOccured.tr
              : AppLabels.stateHint.tr,
          borderRadius: 14,
          labelFontWeight: FontWeight.w500,
          labelColor: context.textSecondary,
          isRequired: true,
          fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
          readOnly: true,
          suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
          onTap: () {
            if (_selectedCountryId.value <= 0) {
              context.showSnack(AppLabels.countryHint.tr, type: AppSnackType.error);
              return;
            }
            final cubit = context.read<GetStateCubit>();
            if (!isLoading && !isError) {
              showDialog<void>(
                context: context,
                builder: (_) => BlocProvider.value(
                  value: cubit,
                  child: StatePickerDialog(
                    selectedCountryId: _selectedCountryId,
                    onSelected: (item) {
                      _stateController.text = item.label;
                      _selectedStateId.value = int.parse(item.value);
                      _cityController.clear();
                      _selectedCityId.value = -1;
                      context.read<GetCityCubit>().getCity(stateId: _selectedStateId.value);
                    },
                  ),
                ),
              ).then((_) => cubit.clearSearch());
            } else if (isError) {
              cubit.getState(countryId: _selectedCountryId.value);
            }
          },
        );
      },
    );
  }

  Widget _buildCityField() {
    return BlocConsumer<GetCityCubit, GetCityState>(
      listener: (context, state) {
        if (state is GetCityLoaded && _selectedCityId.value > 0) {
          final city = context.read<GetCityCubit>().getCityById(_selectedCityId.value);
          if (city != null) {
            _cityController.text = city.name;
          }
        }
      },
      builder: (context, state) {
        final isLoading = state is GetCityLoading;
        final isError = state is GetCityError;
        return CustomTextField(
          controller: _cityController,
          labelText: AppLabels.city.tr,
          hintText: isLoading
              ? AppLabels.pleaseWait.tr
              : isError
              ? AppLabels.errorOccured.tr
              : AppLabels.cityHint.tr,
          borderRadius: 14,
          isRequired: true,
          labelFontWeight: FontWeight.w500,
          labelColor: context.textSecondary,
          fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
          readOnly: true,
          suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
          onTap: () {
            if (_selectedStateId.value <= 0) {
              context.showSnack(AppLabels.stateHint.tr, type: AppSnackType.error);
              return;
            }
            final cubit = context.read<GetCityCubit>();
            if (!isLoading && !isError) {
              showDialog<void>(
                barrierDismissible: cubit.state is! GetCityLoading,
                context: context,
                builder: (_) => BlocProvider.value(
                  value: cubit,
                  child: CityPickerDialogue(
                    selectedStateId: _selectedStateId,
                    onSelected: (item) {
                      _cityController.text = item.label;
                      _selectedCityId.value = int.parse(item.value);
                    },
                  ),
                ),
              ).then((_) => cubit.clearSearch());
            } else if (isError) {
              cubit.getCity(stateId: _selectedStateId.value);
            }
          },
        );
      },
    );
  }
}
