import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/app_snackbar.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_images_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/commons/widgets/theme_toggle_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart' hide Transition;
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/auth/cubits/auth_cubit.dart';
import 'package:voltaca/features/auth/cubits/sign_in_cubit.dart';
import 'package:voltaca/features/auth/repositories/auth_repository.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();

  static Widget route() {
    return BlocProvider(
      create: (context) => SignInCubit(AuthRepository()),
      child: const LoginScreen(),
    );
  }
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController userNameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    userNameController.dispose();
    passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final heroGradient = context.heroGradientBg;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (context.read<SignInCubit>().state is! SignInProgress) {
          Get.back<void>();
        }
      },
      child: AppScaffold(
        safeAreaTop: false,
        systemUiOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        body: Stack(
          children: [
            // ── Full-Screen Atmospheric Gradient Background ──
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: heroGradient,
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -50,
                      right: -40,
                      child: _GlowCircle(size: 210.rw(context), alpha: 0.07),
                    ),
                    Positioned(
                      top: 120,
                      left: -65,
                      child: _GlowCircle(size: 190.rw(context), alpha: 0.05),
                    ),
                    Positioned(
                      bottom: -60,
                      right: -50,
                      child: _GlowCircle(size: 220.rw(context), alpha: 0.06),
                    ),
                  ],
                ),
              ),
            ),

            // ── Scrollable Foreground Content ──
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Top Right Theme Toggle
                          Padding(
                            padding: EdgeInsets.fromLTRB(18.rw(context), 10.rh(context), 18.rw(context), 0),
                            child: const Align(
                              alignment: Alignment.centerRight,
                              child: IconTheme(
                                data: IconThemeData(color: Colors.white),
                                child: ThemeToggleWidget(),
                              ),
                            ),
                          ),

                          const Spacer(),

                          // Centered Glowing App Logo Badge (no extra text below)
                          Center(
                            child: Container(
                              padding: EdgeInsets.all(4.rw(context)),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: const Color(0xFFFBBF24).withValues(alpha: 0.55),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFBBF24).withValues(alpha: 0.20),
                                    blurRadius: 22,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Container(
                                width: 72.rw(context),
                                height: 72.rw(context),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                clipBehavior: Clip.antiAlias,
                                alignment: Alignment.center,
                                child: CustomImage(
                                  AppImage.splashLogo,
                                  width: 50.rw(context),
                                  height: 50.rw(context),
                                ),
                              ),
                            ),
                          ),

                          20.rhSizedBox(context),

                          Center(
                            child: CustomText(
                              AppLabels.welcomeBack.tr,
                              fontSize: 21.rf(context),
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          4.rhSizedBox(context),
                          Center(
                            child: CustomText(
                              AppLabels.signInToContinue.tr,
                              fontSize: 12.5.rf(context),
                              fontWeight: FontWeight.w400,
                              color: Colors.white,
                            ),
                          ),
                          20.rhSizedBox(context),
                          // ── Floating Login Form Card ──
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 18.rw(context)),
                            child: Container(
                              padding: EdgeInsets.fromLTRB(
                                20.rw(context),
                                24.rh(context),
                                20.rw(context),
                                24.rh(context),
                              ),
                              decoration: BoxDecoration(
                                color: isDark ? context.card : Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: isDark ? 0.12 : 0.65),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 28,
                                    offset: const Offset(0, 14),
                                  ),
                                ],
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // Username Field
                                    CustomTextField(
                                      controller: userNameController,
                                      labelText: AppLabels.username.tr,
                                      hintText: AppLabels.usernameHint.tr,
                                      prefixIcon: const Icon(Icons.person_outline_rounded),
                                      textInputAction: TextInputAction.next,
                                      nextFocus: _passwordFocus,
                                      borderRadius: 14,
                                      height: 50,
                                      isRequired: true,
                                    ),

                                    16.rhSizedBox(context),

                                    // Password Field
                                    CustomTextField(
                                      controller: passwordController,
                                      focusNode: _passwordFocus,
                                      labelText: AppLabels.password.tr,
                                      hintText: AppLabels.passwordHint.tr,
                                      isPassword: true,
                                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                                      textInputAction: TextInputAction.done,
                                      borderRadius: 14,
                                      height: 50,
                                      isRequired: true,
                                    ),

                                    14.rhSizedBox(context),

                                    // // Remember Me Toggle Row
                                    // GestureDetector(
                                    //   onTap: () {
                                    //     HapticFeedback.selectionClick();
                                    //     setState(() => _rememberMe = !_rememberMe);
                                    //   },
                                    //   behavior: HitTestBehavior.opaque,
                                    //   child: Row(
                                    //     mainAxisSize: MainAxisSize.min,
                                    //     children: [
                                    //       SizedBox(
                                    //         width: 22,
                                    //         height: 22,
                                    //         child: Checkbox(
                                    //           value: _rememberMe,
                                    //           onChanged: (val) {
                                    //             HapticFeedback.selectionClick();
                                    //             setState(() => _rememberMe = val ?? true);
                                    //           },
                                    //           activeColor: context.primary,
                                    //           materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    //           shape: RoundedRectangleBorder(
                                    //             borderRadius: BorderRadius.circular(5),
                                    //           ),
                                    //           side: BorderSide(
                                    //             color: context.border,
                                    //             width: 1.5,
                                    //           ),
                                    //         ),
                                    //       ),
                                    //       8.rwSizedBox(context),
                                    //       CustomText(
                                    //         AppLabels.rememberMe.tr,
                                    //         fontSize: 13.rf(context),
                                    //         fontWeight: FontWeight.w500,
                                    //         color: context.textSecondary,
                                    //       ),
                                    //     ],
                                    //   ),
                                    // ),

                                    // 22.rhSizedBox(context),

                                    // Vibrant Gradient Sign In Button
                                    BlocConsumer<SignInCubit, SignInState>(
                                      listener: (context, state) async {
                                        if (state is SignInSuccess) {
                                          context.showSnack(
                                            state.message.tr,
                                            type: AppSnackType.success,
                                          );
                                          await context.read<AuthCubit>().updateAuthDetails(jwtToken: state.jwtToken, authStatus: true);

                                          Get.offAllNamed<void>(Routes.bottomNavigationScreen);
                                        }

                                        if (state is SignInFailure) {
                                          context.showSnack(
                                            state.errorMessage.tr,
                                            type: AppSnackType.error,
                                          );
                                        }
                                      },
                                      builder: (context, state) {
                                        return CustomButton.filled(
                                          isLoading: state is SignInProgress,
                                          onPressed: () {
                                            if (_formKey.currentState!.validate()) {
                                              context.read<SignInCubit>().login(
                                                username: userNameController.text.trim(),
                                                password: passwordController.text.trim(),
                                              );
                                            }
                                          },
                                          text: AppLabels.signIn.tr,
                                          icon: Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 18.rh(context),
                                            color: Colors.white,
                                          ),
                                          iconPosition: AppButtonIconPosition.trailing,
                                          height: 50,
                                          stretch: true,
                                          borderRadius: BorderRadius.circular(14),
                                          gradient: const LinearGradient(
                                            colors: [Color(0xFF3B82F6), Color(0xFF7C3AED)],
                                          ),
                                          shadowColor: const Color(0xFF6366F1).withValues(alpha: 0.45),
                                          elevation: 6,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const Spacer(flex: 2),
                        ],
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

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({
    required this.size,
    required this.alpha,
  });

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
      ),
    );
  }
}
