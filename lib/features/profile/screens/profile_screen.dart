import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:voltaca/commons/cubits/user_detail_cubit.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_appbar.dart';
import 'package:voltaca/commons/widgets/custom_dialog.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/localization/cubit/app_localization_cubit.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/auth/cubits/auth_cubit.dart';
import 'package:voltaca/features/auth/cubits/sign_out_cubit.dart';
import 'package:voltaca/features/auth/models/user.dart';
import 'package:voltaca/features/auth/repositories/auth_repository.dart';
import 'package:voltaca/features/profile/models/setting_menu_model.dart';
import 'package:voltaca/features/profile/widgets/change_password_dialog.dart';
import 'package:voltaca/features/profile/widgets/language_selector_sheet.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();

  static Widget route() {
    return BlocProvider(
      create: (context) => SignOutCubit(AuthRepository()),
      child: const ProfileScreen(),
    );
  }
}

class _ProfileScreenState extends State<ProfileScreen> {
  String name = 'test';

  String email = 'test@gmail.com';

  Future<void> _showLogoutDialog(BuildContext context) async {
    HapticFeedback.lightImpact();
    final confirmed = await showConfirmDialog(
      context: context,
      title: AppLabels.logoutTitle.tr,
      message: AppLabels.logoutMessage.tr,
      confirmText: AppLabels.logoutConfirm.tr,
      isDestructive: true,
    );
    if ((confirmed ?? false) && context.mounted) {
      context.read<SignOutCubit>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = <SettingCategoryData>[
      SettingCategoryData(
        title: AppLabels.general.tr,
        items: [
          SettingMenuData(
            icon: Icons.lock_outline_rounded,
            title: AppLabels.changePassword.tr,
            subtitle: AppLabels.changePasswordSubtitle.tr,
            onTap: () {
              showChangePasswordDialog(context);
            },
          ),

          SettingMenuData(
            icon: Icons.language_sharp,
            title: AppLabels.language.tr,
            subtitle: AppLabels.languageSubtitle.tr,
            onTap: () {
              showLanguageBottomSheet(context);
            },
          ),
          // SettingMenuData(
          //   icon: Icons.dark_mode_outlined,
          //   title: AppLabels.theme.tr,
          //   subtitle: AppLabels.themeSubtitle.tr,
          //   onTap: () {
          //     showThemeBottomSheet(context);
          //   },
          // ),
        ],
      ),
      SettingCategoryData(
        title: AppLabels.support.tr,
        items: [
          SettingMenuData(
            icon: Icons.article_outlined,
            title: AppLabels.termsAndConditions.tr,
            subtitle: AppLabels.termsAndConditionsSubtitle.tr,
            onTap: () {},
          ),
          SettingMenuData(
            icon: Icons.privacy_tip_outlined,
            title: AppLabels.privacyPolicy.tr,
            subtitle: AppLabels.privacyPolicySubtitle.tr,
            onTap: () {},
          ),
          SettingMenuData(
            icon: Icons.info_outline_rounded,
            title: AppLabels.aboutUs.tr,
            subtitle: AppLabels.aboutUsSubtitle.tr,
            onTap: () {},
          ),
        ],
      ),
    ];

    return BlocListener<AppLocalizationCubit, AppLocalizationState>(
      listenWhen: (prev, curr) => prev is AppLocalizationLoading && curr is! AppLocalizationLoading,
      listener: (context, state) {
        if (state is AppLocalizationFailure) {
          context.showSnack(AppLabels.somethingWentWrongLbl.tr);
        } else if (state is AppLocalizationSuccess) {
          context.showSnack(
            AppLabels.languageChangedTo.trParams({
              'name': getLanguageNameFor(context, state.languageCode),
            }),
          );
        }
      },
      child: BlocListener<SignOutCubit, SignOutState>(
        listener: (context, state) {
          if (state is SignOutSuccess) {
            context.read<AuthCubit>().signOut();
            Get.offAllNamed<void>(Routes.loginScreen);
          } else if (state is SignOutFailure) {
            context.showSnack(state.error.tr);
          }
        },
        child: Stack(
          children: [
            AppScaffold(
              appBar: CustomAppBar(
                automaticallyImplyLeading: false,
                title: AppLabels.settings.tr,
                // actions: const [
                //   Center(child: ThemeToggleWidget()),
                // ],
              ),
              body: BlocBuilder<UserDetailsCubit, UserDetailsState>(
                builder: (context, state) {
                  final isLoading = state is! UserDetailsSuccess;
                  final userProfile = state is UserDetailsSuccess ? state.profileData : UserDetails.empty();
                  return Skeletonizer(
                    enabled: isLoading,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(
                        left: 12.rw(context),
                        right: 12.rw(context),
                        top: 10.rh(context),
                        bottom: 80.rh(context),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Dummy User Profile Card
                          Container(
                            padding: EdgeInsets.all(12.rw(context)),
                            decoration: BoxDecoration(
                              color: context.card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: context.border.withValues(
                                  alpha: context.isDark ? 0.35 : 0.65,
                                ),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: context.isDark ? 0.2 : 0.03,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // Avatar Box
                                Container(
                                  width: 54.rh(context),
                                  height: 54.rh(context),
                                  decoration: BoxDecoration(
                                    color: context.isDark ? context.primary.withValues(alpha: 0.25) : const Color(0xFFE0E7FF),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.person_rounded,
                                    size: 28.rh(context),
                                    color: context.isDark ? const Color(0xFFA5B4FC) : context.primary,
                                  ),
                                ),
                                14.rwSizedBox(context),

                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CustomText(
                                        userProfile.name,
                                        fontSize: 17.rf(context),
                                        fontWeight: FontWeight.w500,
                                        color: context.textPrimary,
                                      ),
                                      if (userProfile.email.trim().isNotEmpty) ...[
                                        4.rhSizedBox(context),
                                        CustomText(
                                          userProfile.email,
                                          fontSize: 13.rf(context),
                                          fontWeight: FontWeight.w500,
                                          color: context.textSecondary,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                // Edit Profile Button
                                Skeleton.ignore(
                                  child: GestureDetector(
                                    onTap: () {
                                      Get.toNamed<void>(Routes.editProfileScreen);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: context.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: context.primary.withValues(alpha: 0.2),
                                        ),
                                      ),
                                      child: CustomImage(
                                        AppImage.edit,
                                        color: context.primary,
                                        width: 15.rh(context),
                                        height: 15.rw(context),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          12.rhSizedBox(context),

                          // Categorized Settings Menu List
                          ...categories.map((category) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 12.rh(context)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(
                                      left: 4.rw(context),
                                      bottom: 6.rh(context),
                                      top: 4.rh(context),
                                    ),
                                    child: CustomText(
                                      category.title.tr,
                                      fontSize: 13.rf(context),
                                      fontWeight: FontWeight.w600,
                                      color: context.textSecondary,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: context.card,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: context.border.withValues(
                                          alpha: context.isDark ? 0.35 : 0.65,
                                        ),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: context.isDark ? 0.2 : 0.03,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: ListView.separated(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      padding: EdgeInsets.zero,
                                      itemCount: category.items.length,
                                      separatorBuilder: (context, index) => Divider(
                                        height: 1,
                                        thickness: 0.8,
                                        indent: 52.rw(context),
                                        endIndent: 14.rw(context),
                                        color: context.border.withValues(
                                          alpha: context.isDark ? 0.2 : 0.5,
                                        ),
                                      ),
                                      itemBuilder: (context, index) {
                                        return _SettingMenuItemWidget(
                                          data: category.items[index],
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          8.rhSizedBox(context),

                          BlocBuilder<SignOutCubit, SignOutState>(
                            builder: (context, state) {
                              final isLoggingOut = state is SignOutProgress;
                              return SizedBox(
                                width: double.infinity,
                                height: 48.rh(context),
                                child: OutlinedButton.icon(
                                  onPressed: isLoggingOut ? null : () => _showLogoutDialog(context),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: isLoggingOut
                                          ? context.error.withValues(
                                              alpha: 0.4,
                                            )
                                          : context.error,
                                      width: 1.2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        14.rh(context),
                                      ),
                                    ),
                                    foregroundColor: context.error,
                                    backgroundColor: context.card,
                                  ),
                                  icon: isLoggingOut
                                      ? SizedBox(
                                          width: 16.rh(context),
                                          height: 16.rh(context),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: context.error,
                                          ),
                                        )
                                      : Icon(
                                          Icons.logout_rounded,
                                          size: 18.rh(context),
                                        ),
                                  label: CustomText(
                                    isLoggingOut ? AppLabels.loggingOut.tr : AppLabels.logout.tr,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: isLoggingOut ? context.error.withValues(alpha: 0.5) : context.error,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            BlocBuilder<SignOutCubit, SignOutState>(
              builder: (context, state) {
                if (state is! SignOutProgress) return const SizedBox.shrink();
                return Positioned.fill(
                  child: AbsorbPointer(
                    child: ColoredBox(
                      color: Colors.black.withValues(alpha: 0.45),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingMenuItemWidget extends StatelessWidget {
  const _SettingMenuItemWidget({required this.data});

  final SettingMenuData data;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: data.onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 14.rw(context),
          vertical: 13.rh(context),
        ),
        child: Row(
          children: [
            // Icon in circular tinted container
            Container(
              padding: EdgeInsets.all(8.rw(context)),
              decoration: BoxDecoration(
                color: context.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                data.icon,
                size: 20.rh(context),
                color: context.primary,
              ),
            ),
            14.rwSizedBox(context),

            // Title & Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    data.title.tr,
                    fontSize: 14.5.rf(context),
                    fontWeight: FontWeight.w500,
                    color: context.textPrimary,
                  ),
                  2.rhSizedBox(context),
                  CustomText(
                    data.subtitle.tr,
                    fontSize: 12.rf(context),
                    fontWeight: FontWeight.w400,
                    color: context.textSecondary,
                  ),
                ],
              ),
            ),

            // Optional trailing text or badge
            if (data.badgeCount != null)
              Container(
                margin: EdgeInsets.only(right: 8.rw(context)),
                padding: EdgeInsets.symmetric(
                  horizontal: 8.rw(context),
                  vertical: 2.rh(context),
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: CustomText(
                  data.badgeCount.toString(),
                  fontSize: 12.rf(context),
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),

            if (data.trailingText != null)
              Padding(
                padding: EdgeInsets.only(right: 8.rw(context)),
                child: CustomText(
                  data.trailingText!,
                  fontSize: 13.rf(context),
                  fontWeight: FontWeight.bold,
                  color: context.primary,
                ),
              ),

            // Chevron Arrow
            Icon(
              Icons.chevron_right_rounded,
              size: 20.rh(context),
              color: context.textSecondary.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}
