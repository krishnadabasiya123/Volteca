// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:voltaca/commons/cubits/change_password_cubit.dart';
// import 'package:voltaca/commons/widgets/app_snackbar.dart';
// import 'package:voltaca/commons/widgets/custom_button.dart';
// import 'package:voltaca/commons/widgets/custom_dialog.dart';
// import 'package:voltaca/commons/widgets/custom_text_widget.dart';
// import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
// import 'package:voltaca/core/app/all_import_files.dart';
// import 'package:voltaca/core/theme/theme_context.dart';
// import 'package:voltaca/utils/extensions/responsive_size.dart';

// /// Shows the Change Password dialog with New Password, Confirm Password,
// /// top close icon, and Cancel / Change Password buttons.
// Future<void> showChangePasswordDialog(BuildContext context) {
//   final formKey = GlobalKey<FormState>();
//   final newPasswordController = TextEditingController();
//   final confirmPasswordController = TextEditingController();
//   final currentPasswordController = TextEditingController();

//   return showCustomDialog<void>(
//     context: context,
//     padding: EdgeInsets.all(20.rh(context)),
//     barrierDismissible: false,
//     builder: (dialogContext) {
//       return BlocProvider(
//         create: (context) => ChangePasswordCubit(),
//         child: Form(
//           key: formKey,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Header with Title, Subtitle, and Close Icon
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         CustomText(
//                           AppLabels.changePassword.tr,
//                           fontSize: 18.rf(dialogContext),
//                           fontWeight: FontWeight.bold,
//                           color: dialogContext.textPrimary,
//                         ),
//                         4.rhSizedBox(dialogContext),
//                         CustomText(
//                           AppLabels.changePasswordDesc.tr,
//                           fontSize: 12.5.rf(dialogContext),
//                           fontWeight: FontWeight.w400,
//                           color: dialogContext.textSecondary,
//                         ),
//                       ],
//                     ),
//                   ),
//                   8.rwSizedBox(dialogContext),
//                 ],
//               ),
//               16.rhSizedBox(dialogContext),

//               CustomTextField(
//                 controller: currentPasswordController,
//                 isPassword: true,
//                 hintText: AppLabels.currentPasswordHint.tr,
//                 height: 48,
//                 borderRadius: 14,
//                 isRequired: true,
//               ),
//               14.rhSizedBox(dialogContext),

//               // New Password Label & Field
//               CustomTextField(
//                 controller: newPasswordController,
//                 isPassword: true,
//                 hintText: AppLabels.newPasswordHint.tr,
//                 height: 48,
//                 borderRadius: 14,
//                 isRequired: true,
//               ),
//               14.rhSizedBox(dialogContext),

//               // Confirm Password Label & Field
//               CustomTextField(
//                 controller: confirmPasswordController,
//                 isPassword: true,
//                 hintText: AppLabels.confirmPasswordHint.tr,
//                 height: 48,
//                 borderRadius: 14,
//                 isRequired: true,
//               ),
//               20.rhSizedBox(dialogContext),

//               // Two Action Buttons: Cancel & Change Password
//               BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
//                 listener: (context, state) {
//                   if (state is ChangePasswordSuccess) {
//                     context.snackbar(state.message, type: AppSnackType.success);
//                     Get.back<void>();
//                   }
//                   if (state is ChangePasswordFailure) {
//                     context.snackbar(state.error.errorMessageKey, type: AppSnackType.error);
//                   }
//                 },
//                 builder: (context, state) {
//                   return Row(
//                     children: [
//                       Expanded(
//                         child: CustomButton.outline(
//                           text: AppLabels.cancel.tr,
//                           height: 44.rh(dialogContext),
//                           borderRadius: BorderRadius.circular(14),
//                           onPressed: () {
//                             if (state is! ChangePasswordLoading) {
//                               Get.back<void>();
//                             }
//                           },
//                         ),
//                       ),
//                       10.rwSizedBox(dialogContext),
//                       Expanded(
//                         child: CustomButton.filled(
//                           isLoading: state is ChangePasswordLoading,
//                           text: AppLabels.changePassword.tr,
//                           height: 44.rh(dialogContext),
//                           borderRadius: BorderRadius.circular(14),
//                           onPressed: () {
//                             if (formKey.currentState!.validate()) {
//                               context.read<ChangePasswordCubit>().changePassword(
//                                 currentPassword: currentPasswordController.text,
//                                 newPassword: newPasswordController.text,
//                                 confirmPassword: confirmPasswordController.text,
//                               );
//                             }
//                           },
//                         ),
//                       ),
//                     ],
//                   );
//                 },
//               ),
//             ],
//           ),
//         ),
//       );
//     },
//   );
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/cubits/change_password_cubit.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_dialog.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

Future<void> showChangePasswordDialog(BuildContext context) {
  final formKey = GlobalKey<FormState>();

  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final currentPasswordController = TextEditingController();

  return showCustomDialog<void>(
    context: context,
    padding: EdgeInsets.all(20.rh(context)),

    builder: (dialogContext) {
      return BlocProvider(
        create: (_) => ChangePasswordCubit(),
        child: BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
          listener: (context, state) {
            if (state is ChangePasswordSuccess) {
              context.snackbar(
                state.message,
                type: AppSnackType.success,
              );

              Get.back<void>();
            }

            if (state is ChangePasswordFailure) {
              context.snackbar(
                state.error.errorMessageKey,
                type: AppSnackType.error,
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is ChangePasswordLoading;

            return PopScope(
              canPop: !isLoading,

              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                AppLabels.changePassword.tr,
                                fontSize: 18.rf(dialogContext),
                                fontWeight: FontWeight.bold,
                                color: dialogContext.textPrimary,
                              ),
                              4.rhSizedBox(dialogContext),
                              CustomText(
                                AppLabels.changePasswordDesc.tr,
                                fontSize: 12.5.rf(dialogContext),
                                fontWeight: FontWeight.w400,
                                color: dialogContext.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    16.rhSizedBox(dialogContext),

                    // Current Password
                    CustomTextField(
                      controller: currentPasswordController,
                      isPassword: true,
                      hintText: AppLabels.currentPasswordHint.tr,
                      height: 48,
                      borderRadius: 14,
                      isRequired: true,
                    ),

                    14.rhSizedBox(dialogContext),

                    // New Password
                    CustomTextField(
                      controller: newPasswordController,
                      isPassword: true,
                      hintText: AppLabels.newPasswordHint.tr,
                      height: 48,
                      borderRadius: 14,
                      isRequired: true,
                    ),

                    14.rhSizedBox(dialogContext),

                    // Confirm Password
                    CustomTextField(
                      controller: confirmPasswordController,
                      isPassword: true,
                      hintText: AppLabels.confirmPasswordHint.tr,
                      height: 48,
                      borderRadius: 14,
                      isRequired: true,
                    ),

                    20.rhSizedBox(dialogContext),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton.outline(
                            text: AppLabels.cancel.tr,
                            height: 44.rh(dialogContext),
                            borderRadius: BorderRadius.circular(14),
                            onPressed: () {
                              if (!isLoading) {
                                Get.back<void>();
                              }
                            },
                          ),
                        ),

                        10.rwSizedBox(dialogContext),

                        Expanded(
                          child: CustomButton.filled(
                            isLoading: isLoading,
                            text: AppLabels.changePassword.tr,
                            height: 44.rh(dialogContext),
                            borderRadius: BorderRadius.circular(14),
                            onPressed: () {
                              if (isLoading) return;

                              if (formKey.currentState!.validate()) {
                                context.read<ChangePasswordCubit>().changePassword(
                                  currentPassword: currentPasswordController.text,
                                  newPassword: newPasswordController.text,
                                  confirmPassword: confirmPasswordController.text,
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    },
  );
}
