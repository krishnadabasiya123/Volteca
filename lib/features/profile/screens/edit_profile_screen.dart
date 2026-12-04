import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  String selectedCountryCode = '+91';

  final ValueNotifier<File?> _selectedImage = ValueNotifier<File?>(null);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: 'Dominic Emerson');
    _emailController = TextEditingController(text: 'test@gmail.com');
    _phoneController = TextEditingController(text: '9876543210');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _selectedImage.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: CustomAppBar(
        title: AppLabels.editProfile.tr,
        onTapBackButton: () {
          Get.back<void>();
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
          vertical: 24.rh(context),
        ),
        child: Column(
          children: [
            // Image Picker Section
            Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 120.rh(context),
                    height: 120.rh(context),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.card,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: context.isDark ? 0.35 : 0.12,
                          ),
                          blurRadius: 20,
                          spreadRadius: 2,
                          offset: const Offset(0, 8),
                        ),
                        BoxShadow(
                          color: context.primary.withValues(alpha: 0.15),
                          blurRadius: 14,
                          spreadRadius: 1,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: ValueListenableBuilder<File?>(
                        valueListenable: _selectedImage,
                        builder: (context, selectedFile, _) {
                          return Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: context.isDark ? context.primary.withValues(alpha: 0.2) : const Color(0xFFE0E7FF),
                            ),
                            clipBehavior: Clip.hardEdge,
                            alignment: Alignment.center,
                            child: selectedFile != null
                                ? Image.file(
                                    selectedFile,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                  )
                                : Icon(
                                    Icons.person_rounded,
                                    size: 64.rh(context),
                                    color: context.isDark ? const Color(0xFFA5B4FC) : context.primary,
                                  ),
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 4.rh(context),
                    right: 4.rw(context),
                    child: GestureDetector(
                      onTap: () async {
                        final pickedImage = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          //imageQuality: imageQuality,
                        );
                        if (pickedImage != null) {
                          _selectedImage.value = File(pickedImage.path);
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.all(8.rw(context)),
                        decoration: BoxDecoration(
                          color: context.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: context.card,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: context.primary.withValues(alpha: 0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.edit,
                          color: Colors.white,
                          size: 16.rh(context),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            36.rhSizedBox(context),

            // Edit Name Field
            CustomTextField(
              controller: _nameController,
              prefixIcon: Icon(
                Icons.person_rounded,
                color: context.textSecondary,
                size: 20.rh(context),
              ),
              fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.done,
              borderColor: context.scheme.outline,
            ),

            12.rhSizedBox(context),

            // Email Field (Read Only)
            CustomTextField(
              controller: _emailController,
              prefixIcon: Icon(
                Icons.email_outlined,
                color: context.textSecondary,
                size: 20.rh(context),
              ),
              fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
              keyboardType: TextInputType.emailAddress,
              readOnly: true,
              enabled: false,
              borderColor: context.scheme.outline,
            ),

            12.rhSizedBox(context),

            // Phone Field (Read Only with Country Code prefix)
            CustomTextField(
              controller: _phoneController,
              enabled: false,
              readOnly: true,
              keyboardType: TextInputType.phone,
              fillColor: context.isDark ? null : const Color(0xFFF8FAFC),
              borderColor: context.scheme.outline,
              prefixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      left: 14.rw(context),
                      right: 8.rw(context),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🇮🇳', style: TextStyle(fontSize: 16)),
                        6.rwSizedBox(context),
                        CustomText(
                          selectedCountryCode,
                          fontSize: 14.rf(context),
                          fontWeight: FontWeight.w500,
                          color: context.textPrimary,
                        ),
                        4.rwSizedBox(context),
                        Icon(
                          Icons.arrow_drop_down_rounded,
                          color: context.textSecondary,
                          size: 20.rh(context),
                        ),
                        8.rwSizedBox(context),
                        Container(
                          height: 20.rh(context),
                          width: 1,
                          color: context.border.withValues(alpha: 0.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
