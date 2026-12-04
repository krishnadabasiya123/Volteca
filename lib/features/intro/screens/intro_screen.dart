import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart' hide ContextExtensionss;
import 'package:voltaca/commons/cubits/theme_cubit.dart';
import 'package:voltaca/commons/widgets/app_scaffold.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart' hide Transition;
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/intro/models/enums/intro_art.dart';
import 'package:voltaca/features/intro/models/intro_item.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> with TickerProviderStateMixin {
  static const List<IntroItem> _items = [
    IntroItem(
      titleKey: AppLabels.onboardingTitle1,
      subtitleKey: AppLabels.onboardingSubtitle1,
      art: IntroArt.orders,
    ),
    IntroItem(
      titleKey: AppLabels.onboardingTitle2,
      subtitleKey: AppLabels.onboardingSubtitle2,
      art: IntroArt.quotations,
    ),
    IntroItem(
      titleKey: AppLabels.onboardingTitle3,
      subtitleKey: AppLabels.onboardingSubtitle3,
      art: IntroArt.analytics,
    ),
  ];

  late final PageController _pageController;
  late final AnimationController _floatCtrl; // gentle, endless floating
  late final AnimationController _entryCtrl; // staggered entrance per slide
  late final AnimationController _loopCtrl; // the slide's story, replayed on a loop
  int _page = 0;

  bool get _isLast => _page == _items.length - 1;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _floatCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    _entryCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();
    _loopCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 6500))..repeat();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _floatCtrl.dispose();
    _entryCtrl.dispose();
    _loopCtrl.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    HapticFeedback.selectionClick();
    setState(() => _page = index);
    _entryCtrl.forward(from: 0);
    _loopCtrl
      ..value = 0
      ..repeat();
  }

  Future<void> _onNext() async {
    HapticFeedback.lightImpact();
    if (_isLast) {
      HapticFeedback.mediumImpact();
      await HiveUtils.instance.setOnboardingCompleted();
      Get.offAllNamed<void>(Routes.loginScreen);
      return;
    }
    _pageController.nextPage(duration: const Duration(milliseconds: 550), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final item = _items[_page];

    return AppScaffold(
      safeAreaTop: false,
      backgroundColor: context.bg,
      body: Stack(
        children: [
          Positioned.fill(child: _AmbientBackground(float: _floatCtrl)),
          SafeArea(
            child: Column(
              children: [
                // ── Top bar: brand mark + theme toggle ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 10, 16, 0),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: context.gradientButtonBg),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 20),
                      ),
                      const Spacer(),
                      const _ThemeToggle(),
                    ],
                  ),
                ),

                // ── Swipeable artwork ──
                Expanded(
                  flex: 11,
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: _onPageChanged,
                    itemCount: _items.length,
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      return AnimatedBuilder(
                        animation: Listenable.merge([_pageController, _floatCtrl, _entryCtrl, _loopCtrl]),
                        builder: (context, _) {
                          var offset = _page.toDouble();
                          if (_pageController.hasClients && _pageController.position.haveDimensions) {
                            offset = _pageController.page ?? offset;
                          }
                          final delta = (offset - index).clamp(-1.0, 1.0);
                          return Opacity(
                            opacity: (1 - delta.abs() * 0.6).clamp(0.0, 1.0),
                            child: _IntroArtwork(
                              item: _items[index],
                              delta: delta,
                              float: Curves.easeInOutSine.transform(_floatCtrl.value),
                              entry: index == _page ? _entryCtrl.value : 1.0,
                              // pages being swiped in show their finished state
                              loop: index == _page ? _loopCtrl.value : 0.7,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

                // ── Text (animated per slide) ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: 104.rh(context)),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 450),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.topCenter,
                        children: [...previous, ?current],
                      ),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween(begin: const Offset(0, 0.12), end: Offset.zero).animate(anim),
                          child: child,
                        ),
                      ),
                      child: _IntroText(key: ValueKey(_page), item: item),
                    ),
                  ),
                ),

                // ── Breathing space between text and bottom controls ──
                32.rhSizedBox(context),

                // ── Bottom: dots + progress button ──
                Padding(
                  padding: EdgeInsets.fromLTRB(24, 0, 24, 24.rh(context)),
                  child: SizedBox(
                    height: 64,
                    child: LayoutBuilder(
                      builder: (context, c) => Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          AnimatedOpacity(
                            opacity: _isLast ? 0 : 1,
                            duration: const Duration(milliseconds: 250),
                            child: _Dots(count: _items.length, index: _page),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: _NextButton(
                              isLast: _isLast,
                              progress: (_page + 1) / _items.length,
                              fullWidth: c.maxWidth,
                              onTap: _onNext,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// Text block
// =============================================================================

class _IntroText extends StatelessWidget {
  const _IntroText({required this.item, super.key});

  final IntroItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomText(
          item.titleKey.tr,
          fontSize: 26,
          fontWeight: FontWeight.w800,
          textAlign: TextAlign.center,
          height: 1.2,
          color: context.textPrimary,
        ),
        12.rhSizedBox(context),
        CustomText(
          item.subtitleKey.tr,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          textAlign: TextAlign.center,
          height: 1.5,
          color: context.textSecondary,
        ),
      ],
    );
  }
}

// =============================================================================
// Bottom controls
// =============================================================================

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(right: 6),
          height: 8,
          width: active ? 28 : 8,
          decoration: BoxDecoration(
            gradient: active ? LinearGradient(colors: context.gradientButtonBg) : null,
            color: active ? null : context.border,
            borderRadius: BorderRadius.circular(8),
          ),
        );
      }),
    );
  }
}

/// Circle button with a progress ring; grows into a full "Get started" pill on the last slide.
class _NextButton extends StatelessWidget {
  const _NextButton({
    required this.isLast,
    required this.progress,
    required this.fullWidth,
    required this.onTap,
  });

  final bool isLast;
  final double progress;
  final double fullWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gradient = context.gradientButtonBg;
    final primary = context.primary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      width: isLast ? fullWidth : 64,
      height: isLast ? 56 : 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Progress ring (hidden on last page)
          AnimatedOpacity(
            opacity: isLast ? 0 : 1,
            duration: const Duration(milliseconds: 200),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: progress),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => CustomPaint(
                size: const Size(64, 64),
                painter: _RingPainter(progress: value, color: primary, track: context.border),
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            width: isLast ? fullWidth : 50,
            height: isLast ? 56 : 50,
            decoration: BoxDecoration(
              color: context.primary,
              // gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(color: primary.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 8)),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: GestureDetector(
                onTap: onTap,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: ScaleTransition(scale: anim, child: child),
                    ),
                    child: isLast
                        ? Row(
                            key: const ValueKey('start'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomText(
                                AppLabels.getStarted.tr,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                maxLines: 1,
                              ),
                              8.rwSizedBox(context),
                              const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                            ],
                          )
                        : const Icon(
                            Icons.arrow_forward_rounded,
                            key: ValueKey('next'),
                            color: Colors.white,
                            size: 22,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.color, required this.track});

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = track;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(r, 0, math.pi * 2, false, base);
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * progress, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.color != color || old.track != track;
}

// =============================================================================
// Theme toggle (icon only)
// =============================================================================

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, _) {
        final isDark = context.isDark;
        return Material(
          color: context.surface,
          shape: CircleBorder(side: BorderSide(color: context.border)),
          child: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              context.read<ThemeCubit>().toggleTheme();
            },
            child: SizedBox(
              width: 40,
              height: 40,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, anim) => RotationTransition(
                  turns: Tween<double>(begin: 0.75, end: 1).animate(anim),
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  key: ValueKey(isDark),
                  size: 19,
                  color: isDark ? const Color(0xFFFBBF24) : const Color(0xFFF59E0B),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// =============================================================================
// Soft moving background glow
// =============================================================================

class _AmbientBackground extends StatelessWidget {
  const _AmbientBackground({required this.float});

  final Animation<double> float;

  @override
  Widget build(BuildContext context) {
    final primary = context.primary;
    final a = context.isDark ? 0.22 : 0.12;

    Widget blob(double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            primary.withValues(alpha: a),
            primary.withValues(alpha: 0),
          ],
        ),
      ),
    );

    return AnimatedBuilder(
      animation: float,
      builder: (context, _) {
        final t = Curves.easeInOutSine.transform(float.value);
        return Stack(
          children: [
            Positioned(top: -120 + t * 30, left: -100 + t * 20, child: blob(340)),
            Positioned(bottom: 40 - t * 30, right: -140 + t * 20, child: blob(320)),
          ],
        );
      },
    );
  }
}

// =============================================================================
// Artwork — a small animated story for each slide
//
//  entry : 0..1 once per slide  → cards fly in
//  loop  : 0..1 repeating       → the story plays, holds, resets, replays
//  float : 0..1 ping-pong       → gentle floating
// =============================================================================

/// Eased progress of [t] inside the window [a]..[b].
double _seg(double t, double a, double b, [Curve curve = Curves.easeOutCubic]) => curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

/// Story progress inside the loop: plays in [a]..[b], holds, then resets near the end.
double _story(double loop, double a, double b, [Curve curve = Curves.easeOutCubic]) => _seg(loop, a, b, curve) * (1 - _seg(loop, 0.86, 0.97, Curves.easeInOut));

String _inr(int v) {
  final s = v.toString();
  if (s.length <= 3) return s;
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '${parts.join(',')},$last3';
}

/// Fades + slides a child in, with an extra live offset (parallax / floating).
class _Enter extends StatelessWidget {
  const _Enter({required this.t, required this.child, this.from = const Offset(0, 24), this.offset = Offset.zero});

  final double t;
  final Offset from;
  final Offset offset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: t.clamp(0.0, 1.0),
      child: Transform.translate(offset: offset + from * (1 - t), child: child),
    );
  }
}

class _IntroArtwork extends StatelessWidget {
  const _IntroArtwork({
    required this.item,
    required this.delta,
    required this.float,
    required this.entry,
    required this.loop,
  });

  final IntroItem item;
  final double delta;
  final double float;
  final double entry;
  final double loop;

  @override
  Widget build(BuildContext context) {
    final primary = context.primary;

    return Center(
      child: SizedBox(
        width: 300.rw(context),
        height: 235.rh(context),
        child: FittedBox(
          child: SizedBox(
            width: 330,
            height: 310,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        primary.withValues(alpha: context.isDark ? 0.28 : 0.15),
                        primary.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
                // Orbit ring with a travelling dot
                Transform.rotate(
                  angle: loop * math.pi * 2,
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: primary.withValues(alpha: 0.10), width: 1.5),
                    ),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(color: primary.withValues(alpha: 0.5), shape: BoxShape.circle),
                      ),
                    ),
                  ),
                ),
                _Sparkles(loop: loop, color: primary),
                switch (item.art) {
                  IntroArt.orders => _OrdersScene(entry: entry, float: float, delta: delta, loop: loop),
                  IntroArt.quotations => _QuoteScene(entry: entry, float: float, delta: delta, loop: loop),
                  IntroArt.analytics => _InsightsScene(entry: entry, float: float, delta: delta, loop: loop),
                },
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Four twinkling sparkles around the scene.
class _Sparkles extends StatelessWidget {
  const _Sparkles({required this.loop, required this.color});

  final double loop;
  final Color color;

  static const _spots = [(-0.92, -0.78, 14.0, 0.0), (0.95, -0.25, 10.0, 0.35), (-0.98, 0.42, 9.0, 0.6), (0.82, 0.92, 12.0, 0.8)];

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Stack(
        children: [
          for (final (x, y, size, phase) in _spots)
            Align(
              alignment: Alignment(x, y),
              child: Builder(
                builder: (context) {
                  final s = (math.sin((loop * 3 + phase) * math.pi * 2) + 1) / 2;
                  return Opacity(
                    opacity: 0.25 + 0.75 * s,
                    child: Transform.scale(
                      scale: 0.5 + 0.5 * s,
                      child: CustomPaint(
                        size: Size.square(size),
                        painter: _SparklePainter(color: color),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 1) ORDERS — status tracker + live status toast + dispatch truck
// ─────────────────────────────────────────────────────────────────────────────

class _OrdersScene extends StatelessWidget {
  const _OrdersScene({required this.entry, required this.float, required this.delta, required this.loop});

  final double entry;
  final double float;
  final double delta;
  final double loop;

  @override
  Widget build(BuildContext context) {
    final bob = (float - 0.5) * 12;
    final steps = _story(loop, 0.08, 0.62, Curves.easeInOut) * 3; // 0..3
    final stage = steps.floor().clamp(0, 3);
    final truck = _story(loop, 0.64, 0.84, Curves.easeInOut);
    final amount = (42500 * _seg(entry, 0.1, 0.8)).round();

    final toast = switch (stage) {
      0 => (Icons.shopping_bag_rounded, 'Order placed', 'by Ramesh · Field sales', context.primary),
      1 => (Icons.task_alt_rounded, 'Confirmed', 'by office · Synced to Tally', context.primary),
      2 => (Icons.verified_rounded, 'Approved', 'Credit check passed', context.success),
      _ => (Icons.local_shipping_rounded, 'Dispatched', 'GJ-12 · On the way', context.success),
    };

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        // Main order card
        _Enter(
          t: _seg(entry, 0, 0.5),
          from: const Offset(0, 40),
          offset: Offset(delta * -40, bob * 0.4),
          child: _GlassCard(
            width: 262.rw(context),
            radius: 24,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const _GradientIcon(icon: Icons.receipt_long_rounded),
                    10.rwSizedBox(context),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CustomText('ORD-2412', fontSize: 13, fontWeight: FontWeight.w800, color: context.textPrimary),
                              6.rwSizedBox(context),
                              _LiveDot(pulse: float, color: context.success),
                            ],
                          ),
                          2.rhSizedBox(context),
                          CustomText('Shree Ganesh Traders', fontSize: 10.5, color: context.textSecondary, maxLines: 1),
                        ],
                      ),
                    ),
                    CustomText(
                      '₹${_inr(amount)}',
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: context.primary,
                    ),
                  ],
                ),
                16.rhSizedBox(context),
                _StatusTracker(progress: steps, pulse: float),
                16.rhSizedBox(context),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      for (var i = 0; i < 3; i++)
                        Transform.translate(
                          offset: Offset(0, -math.max(0, math.sin((loop * 4 - i * 0.18) * math.pi * 2)) * 3),
                          child: Container(
                            width: 30,
                            height: 30,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(color: context.card, borderRadius: BorderRadius.circular(8)),
                            child: Icon(
                              const [Icons.plumbing_rounded, Icons.settings_rounded, Icons.bolt_rounded][i],
                              size: 16,
                              color: context.primary,
                            ),
                          ),
                        ),
                      CustomText(
                        '+5 items',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: context.textSecondary,
                      ),
                      const Spacer(),
                      CustomText('27 pcs', fontSize: 10.5, fontWeight: FontWeight.w700, color: context.textPrimary),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Live status toast — text changes with every step
        Positioned(
          top: 0,
          right: -6,
          child: _Enter(
            t: _seg(entry, 0.55, 1, Curves.easeOutBack),
            from: const Offset(30, 0),
            offset: Offset(delta * -70, -bob),
            child: _GlassCard(
              padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.5), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
                child: Row(
                  key: ValueKey(stage),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(color: toast.$4, shape: BoxShape.circle),
                      child: Icon(toast.$1, size: 15, color: Colors.white),
                    ),
                    8.rwSizedBox(context),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomText(toast.$2, fontSize: 11.5, fontWeight: FontWeight.w800, color: context.textPrimary),
                        CustomText(
                          toast.$3,
                          fontSize: 9.5,
                          color: context.textSecondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Dispatch: truck drives to the shop once the order is dispatched
        Positioned(
          bottom: 0,
          left: -6,
          child: _Enter(
            t: _seg(entry, 0.5, 0.95),
            from: const Offset(-30, 0),
            offset: Offset(delta * 60, bob),
            child: _GlassCard(
              width: 156,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomText(
                    truck >= 1 ? 'Delivered to shop' : (stage == 3 ? 'On the way' : 'Waiting to dispatch'),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: truck >= 1 ? context.success : context.textPrimary,
                  ),
                  8.rhSizedBox(context),
                  SizedBox(
                    height: 22,
                    width: 132,
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        CustomPaint(
                          size: const Size(132, 2),
                          painter: _DashPainter(color: context.border),
                        ),
                        // travelled part of the road
                        Container(
                          width: 110 * truck,
                          height: 2,
                          decoration: BoxDecoration(gradient: LinearGradient(colors: context.gradientButtonBg)),
                        ),
                        Positioned(
                          left: truck * 92,
                          child: Transform.translate(
                            offset: Offset(0, truck > 0 && truck < 1 ? math.sin(loop * math.pi * 40) * 0.8 : 0),
                            child: Icon(Icons.local_shipping_rounded, size: 20, color: context.primary),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          child: Transform.scale(
                            scale: 1 + (truck >= 1 ? 0.18 : 0),
                            child: Icon(
                              Icons.storefront_rounded,
                              size: 17,
                              color: truck >= 1 ? context.success : context.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LiveDot extends StatelessWidget {
  const _LiveDot({required this.pulse, required this.color});

  final double pulse;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 14,
      height: 14,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 6 + pulse * 8,
            height: 6 + pulse * 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.35 * (1 - pulse)),
            ),
          ),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
        ],
      ),
    );
  }
}

/// Placed → Confirmed → Approved → Dispatched. [progress] is 0..3.
class _StatusTracker extends StatelessWidget {
  const _StatusTracker({required this.progress, required this.pulse});

  final double progress;
  final double pulse;

  static const _labels = ['Placed', 'Confirmed', 'Approved', 'Dispatched'];

  @override
  Widget build(BuildContext context) {
    final primary = context.primary;
    final active = progress.ceil().clamp(0, 3);

    Widget dot(int i) {
      final isDone = progress >= i;
      final isActive = i == active && progress < 3;
      // little "pop" right after a step completes
      final pop = isDone ? 1 + 0.25 * (1 - ((progress - i) * 4).clamp(0.0, 1.0)) : 1.0;
      return SizedBox(
        width: 26,
        height: 26,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (isActive)
              Container(
                width: 18 + pulse * 9,
                height: 18 + pulse * 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primary.withValues(alpha: 0.28 * (1 - pulse) + 0.06),
                ),
              ),
            Transform.scale(
              scale: pop,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDone ? (i == 3 ? context.success : primary) : context.card,
                  border: Border.all(color: isDone ? Colors.transparent : context.border, width: 2),
                ),
                child: isDone ? const Icon(Icons.check_rounded, size: 12, color: Colors.white) : null,
              ),
            ),
          ],
        ),
      );
    }

    Widget line(int i) {
      final fill = (progress - i).clamp(0.0, 1.0);
      return Expanded(
        child: Container(
          height: 3,
          decoration: BoxDecoration(color: context.border, borderRadius: BorderRadius.circular(2)),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: fill,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: context.gradientButtonBg),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(children: [dot(0), line(0), dot(1), line(1), dot(2), line(2), dot(3)]),
        6.rhSizedBox(context),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < 4; i++)
              CustomText(
                _labels[i],
                fontSize: 9,
                fontWeight: progress >= i ? FontWeight.w700 : FontWeight.w500,
                color: progress >= i ? context.textPrimary : context.textSecondary,
              ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2) QUOTATIONS — signature, stamp slam with shake + ripple, read receipts
// ─────────────────────────────────────────────────────────────────────────────

class _QuoteScene extends StatelessWidget {
  const _QuoteScene({required this.entry, required this.float, required this.delta, required this.loop});

  final double entry;
  final double float;
  final double delta;
  final double loop;

  @override
  Widget build(BuildContext context) {
    final bob = (float - 0.5) * 12;
    final primary = context.primary;
    final paper = _seg(entry, 0, 0.5);
    final sign = _story(loop, 0.12, 0.42, Curves.easeInOut);
    final stamp = _story(loop, 0.48, 0.58, Curves.easeIn);
    final impact = _seg(loop, 0.57, 0.72);
    final shake = (impact > 0 && impact < 1) ? math.sin(impact * math.pi * 6) * (1 - impact) * 5 : 0.0;
    final read = _story(loop, 0.28, 0.34);
    final convert = _story(loop, 0.66, 0.76, Curves.easeOutBack);
    final paperOffset = Offset(delta * -40 + shake, bob * 0.4);

    Widget row(int i, String name, String qty, String amt) => _Enter(
      t: _seg(entry, 0.2 + i * 0.1, 0.55 + i * 0.1),
      from: const Offset(0, 8),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Row(
          children: [
            Expanded(
              child: CustomText(name, fontSize: 10.5, fontWeight: FontWeight.w600, color: context.textPrimary, maxLines: 1),
            ),
            SizedBox(width: 34, child: CustomText(qty, fontSize: 10, color: context.textSecondary)),
            CustomText(
              amt,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ],
        ),
      ),
    );

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        // Back sheet
        _Enter(
          t: paper,
          offset: Offset(delta * -25 + 18, bob * 0.3 - 10),
          child: Transform.rotate(
            angle: 0.09 + (float - 0.5) * 0.02,
            child: _GlassCard(width: 236.rw(context), radius: 20, child: const SizedBox(height: 250)),
          ),
        ),

        // Quotation paper
        _Enter(
          t: paper,
          from: const Offset(0, 40),
          offset: paperOffset,
          child: Transform.rotate(
            angle: -0.03 + (float - 0.5) * 0.015,
            child: _GlassCard(
              width: 240.rw(context),
              radius: 20,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              'QUOTATION',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2,
                              color: primary,
                            ),
                            2.rhSizedBox(context),
                            CustomText(
                              'QT-1042',
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: context.textPrimary,
                            ),
                          ],
                        ),
                      ),
                      const _GradientIcon(icon: Icons.request_quote_rounded, size: 34),
                    ],
                  ),
                  10.rhSizedBox(context),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(10)),
                    child: Row(
                      children: [
                        Icon(Icons.storefront_rounded, size: 14, color: context.textSecondary),
                        6.rwSizedBox(context),
                        Expanded(
                          child: CustomText('Kutch Engineering Works', fontSize: 10.5, fontWeight: FontWeight.w600, color: context.textPrimary, maxLines: 1),
                        ),
                        CustomText(
                          '-8%',
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: context.success,
                        ),
                      ],
                    ),
                  ),
                  12.rhSizedBox(context),
                  row(0, 'PLC Controller', '× 2', '₹1,24,000'),
                  row(1, 'Servo Drive 5kW', '× 1', '₹86,500'),
                  row(2, 'Proximity Sensor', '× 6', '₹38,500'),
                  CustomPaint(
                    size: const Size(double.infinity, 2),
                    painter: _DashPainter(color: context.border),
                  ),
                  10.rhSizedBox(context),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomPaint(
                              size: const Size(70, 22),
                              painter: _SignaturePainter(progress: sign, color: primary),
                            ),
                            CustomText(
                              'Authorised',
                              fontSize: 8.5,
                              color: context.textSecondary,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          CustomText(
                            'Grand total',
                            fontSize: 9.5,
                            color: context.textSecondary,
                          ),
                          CustomText(
                            '₹2,93,820',
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: primary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        // APPROVED stamp — slams down, ripple on impact
        Positioned(
          bottom: 88.rh(context),
          right: 24.rw(context),
          child: Transform.translate(
            offset: paperOffset,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                if (impact > 0 && impact < 1 && stamp > 0)
                  Container(
                    width: 120 + impact * 70,
                    height: 44 + impact * 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: context.success.withValues(alpha: 0.45 * (1 - impact)), width: 2),
                    ),
                  ),
                Opacity(
                  opacity: stamp.clamp(0.0, 1.0),
                  child: Transform.rotate(
                    angle: -0.26,
                    child: Transform.scale(
                      scale: 1 + (1 - stamp) * 1.4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: context.card.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: context.success, width: 2.5),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.verified_rounded, size: 15, color: context.success),
                            5.rwSizedBox(context),
                            CustomText(
                              'APPROVED',
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                              color: context.success,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Sent to customer — ticks turn blue when read
        Positioned(
          top: 4,
          left: -8,
          child: _Enter(
            t: _seg(entry, 0.4, 0.75),
            from: const Offset(-30, 0),
            offset: Offset(delta * 60, -bob),
            child: _GlassCard(
              radius: 30,
              padding: const EdgeInsets.fromLTRB(8, 7, 12, 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(color: Color(0xFF25D366), shape: BoxShape.circle),
                    child: const Icon(Icons.chat_rounded, size: 12, color: Colors.white),
                  ),
                  7.rwSizedBox(context),
                  CustomText(
                    read > 0.5 ? 'Seen by customer' : 'Sent to customer',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                  5.rwSizedBox(context),
                  Icon(
                    Icons.done_all_rounded,
                    size: 15,
                    color: Color.lerp(context.textSecondary, const Color(0xFF34B7F1), read),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Convert to order — appears after approval, with a shimmer sweep
        Positioned(
          bottom: -2,
          left: 6,
          child: _Enter(
            t: _seg(entry, 0.6, 1) * convert,
            from: const Offset(0, 16),
            offset: Offset(delta * 60, bob),
            child: Transform.scale(
              scale: 0.9 + 0.1 * convert.clamp(0.0, 1.2) + float * 0.03,
              child: _Shimmer(
                loop: loop,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: context.gradientButtonBg),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 6))],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CustomText(
                        'Convert to order',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      6.rwSizedBox(context),
                      Transform.translate(
                        offset: Offset(float * 3, 0),
                        child: const Icon(Icons.arrow_forward_rounded, size: 15, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3) INSIGHTS — chart draws, numbers count up, milestone bursts
// ─────────────────────────────────────────────────────────────────────────────

class _InsightsScene extends StatelessWidget {
  const _InsightsScene({required this.entry, required this.float, required this.delta, required this.loop});

  final double entry;
  final double float;
  final double delta;
  final double loop;

  @override
  Widget build(BuildContext context) {
    final bob = (float - 0.5) * 12;
    final draw = _story(loop, 0.1, 0.6, Curves.easeInOutCubic);
    final milestone = _story(loop, 0.52, 0.62, Curves.easeOutBack);
    final burst = _seg(loop, 0.55, 0.75);
    final wiggle = math.sin(loop * math.pi * 24) * 0.14 * (1 - _seg(loop, 0.6, 0.78));

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        _Enter(
          t: _seg(entry, 0, 0.5),
          from: const Offset(0, 40),
          offset: Offset(delta * -40, bob * 0.4),
          child: _GlassCard(
            width: 262.rw(context),
            radius: 24,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            'Monthly sales',
                            fontSize: 10.5,
                            color: context.textSecondary,
                          ),
                          2.rhSizedBox(context),
                          CustomText(
                            '₹${(12.4 * draw).toStringAsFixed(1)}L',
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: context.textPrimary,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: context.success.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.trending_up_rounded, size: 13, color: context.success),
                          3.rwSizedBox(context),
                          CustomText(
                            '${(34.8 * draw).toStringAsFixed(1)}%',
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: context.success,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                12.rhSizedBox(context),
                SizedBox(
                  height: 92,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _LineChartPainter(
                      progress: draw,
                      colors: context.gradientButtonBg,
                      grid: context.border,
                      target: context.warning,
                    ),
                  ),
                ),
                12.rhSizedBox(context),
                Row(
                  children: [
                    SizedBox(
                      width: 70,
                      height: 24,
                      child: Stack(
                        children: [
                          for (var i = 0; i < 4; i++)
                            Positioned(
                              left: i * 15.0,
                              child: Transform.scale(
                                scale: _seg(entry, 0.4 + i * 0.1, 0.7 + i * 0.1, Curves.easeOutBack),
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: context.primary.withValues(alpha: 0.18 + i * 0.18),
                                    border: Border.all(color: context.card, width: 2),
                                  ),
                                  alignment: Alignment.center,
                                  child: CustomText(
                                    const ['SG', 'JA', 'PS', '+'][i],
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                    color: i == 3 ? Colors.white : context.primary,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: CustomText(
                        '${(248 * _seg(entry, 0.4, 1)).round()} active customers',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: context.textSecondary,

                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Milestone badge — pops with a confetti burst when the line crosses target
        Positioned(
          top: 0,
          right: -6,
          child: Transform.translate(
            offset: Offset(delta * -70, -bob),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (burst > 0 && burst < 1)
                  for (var i = 0; i < 8; i++)
                    Positioned(
                      left: 22 + math.cos(i * math.pi / 4) * (10 + burst * 30),
                      top: 22 + math.sin(i * math.pi / 4) * (10 + burst * 30),
                      child: Opacity(
                        opacity: 1 - burst,
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: i.isEven ? BoxShape.circle : BoxShape.rectangle,
                            color: i % 3 == 0 ? context.warning : (i % 3 == 1 ? context.primary : context.success),
                          ),
                        ),
                      ),
                    ),
                Opacity(
                  opacity: milestone.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: 0.6 + 0.4 * milestone,
                    child: _GlassCard(
                      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.rotate(
                            angle: wiggle,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(color: context.warning.withValues(alpha: 0.18), shape: BoxShape.circle),
                              child: Icon(Icons.emoji_events_rounded, size: 17, color: context.warning),
                            ),
                          ),
                          8.rwSizedBox(context),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomText(
                                'Milestone',
                                fontSize: 9.5,
                                color: context.textSecondary,
                              ),
                              CustomText(
                                '₹10L crossed',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: context.textPrimary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Target ring — fills with the chart
        Positioned(
          bottom: 0,
          left: -6,
          child: _Enter(
            t: _seg(entry, 0.5, 0.9),
            from: const Offset(-30, 0),
            offset: Offset(delta * 60, bob),
            child: _GlassCard(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 34,
                    height: 34,
                    child: CircularProgressIndicator(
                      value: 0.83 * draw,
                      strokeWidth: 4,
                      strokeCap: StrokeCap.round,
                      color: context.primary,
                      backgroundColor: context.border,
                    ),
                  ),
                  10.rwSizedBox(context),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomText(
                        '${(83 * draw).round()}%',
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: context.textPrimary,
                      ),
                      CustomText(
                        'of target',
                        fontSize: 10,
                        color: context.textSecondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Painters & small pieces
// ─────────────────────────────────────────────────────────────────────────────

/// A light band that sweeps across [child] on every loop.
class _Shimmer extends StatelessWidget {
  const _Shimmer({required this.loop, required this.child});

  final double loop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = ((loop * 1.6) % 1) * 1.6 - 0.3; // -0.3..1.3
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (rect) => LinearGradient(
        colors: [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: 0.35), Colors.white.withValues(alpha: 0)],
        stops: [(p - 0.15).clamp(0.0, 1.0), p.clamp(0.0, 1.0), (p + 0.15).clamp(0.0, 1.0)],
      ).createShader(rect),
      child: child,
    );
  }
}

class _GradientIcon extends StatelessWidget {
  const _GradientIcon({required this.icon, this.size = 40});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: context.gradientButtonBg, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [BoxShadow(color: context.primary.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.52),
    );
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final k = r * 0.28;
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + k, c.dy - k, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + k, c.dy + k, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - k, c.dy + k, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - k, c.dy - k, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.7));
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.color != color;
}

class _DashPainter extends CustomPainter {
  _DashPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    for (double x = 0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + 4, size.width), y), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, h * 0.7)
      ..cubicTo(w * 0.1, h * 0.1, w * 0.2, h * 0.1, w * 0.22, h * 0.6)
      ..cubicTo(w * 0.25, h * 1.0, w * 0.35, h * 0.2, w * 0.45, h * 0.5)
      ..cubicTo(w * 0.55, h * 0.8, w * 0.6, h * 0.3, w * 0.72, h * 0.45)
      ..cubicTo(w * 0.82, h * 0.6, w * 0.9, h * 0.4, w, h * 0.3);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final m in path.computeMetrics()) {
      final len = m.length * progress;
      canvas.drawPath(m.extractPath(0, len), paint);
      // pen tip while writing
      if (progress < 1) {
        final tip = m.getTangentForOffset(len)?.position;
        if (tip != null) canvas.drawCircle(tip, 2.6, Paint()..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(_SignaturePainter old) => old.progress != progress || old.color != color;
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({required this.progress, required this.colors, required this.grid, required this.target});

  final double progress;
  final List<Color> colors;
  final Color grid;
  final Color target;

  static const _points = [0.30, 0.42, 0.36, 0.58, 0.50, 0.72, 0.88];
  static const _target = 0.80;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Offset pt(int i) => Offset(w * i / (_points.length - 1), h - _points[i] * h);

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 1; i <= 3; i++) {
      canvas.drawLine(Offset(0, h * i / 4), Offset(w, h * i / 4), gridPaint);
    }

    final ty = h - _target * h;
    final targetPaint = Paint()
      ..color = target
      ..strokeWidth = 1.5;
    for (double x = 0; x < w; x += 7) {
      canvas.drawLine(Offset(x, ty), Offset(math.min(x + 4, w), ty), targetPaint);
    }

    if (progress <= 0.001) return;

    final path = Path()..moveTo(pt(0).dx, pt(0).dy);
    for (var i = 0; i < _points.length - 1; i++) {
      final a = pt(i);
      final b = pt(i + 1);
      final mx = (a.dx + b.dx) / 2;
      path.cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy);
    }
    final metric = path.computeMetrics().first;
    final len = metric.length * progress;
    final partial = metric.extractPath(0, len);
    final end = metric.getTangentForOffset(len)!.position;

    final area = Path.from(partial)
      ..lineTo(end.dx, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.first.withValues(alpha: 0.28), colors.first.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      partial,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(colors: colors).createShader(Offset.zero & size),
    );

    // Glowing end point (brighter once above target)
    final above = end.dy < ty;
    canvas.drawCircle(end, above ? 10 : 8, Paint()..color = (above ? target : colors.first).withValues(alpha: 0.25));
    canvas.drawCircle(end, 4.5, Paint()..color = colors.last);
    canvas.drawCircle(end, 2, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_LineChartPainter old) => old.progress != progress || old.grid != grid || old.target != target;
}

// =============================================================================
// Small building blocks
// =============================================================================

class _GlassCard extends StatelessWidget {
  const _GlassCard({
    required this.child,
    this.width,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    this.radius = 16,
  });

  final Widget child;
  final double? width;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Container(
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: context.border),
        boxShadow: [
          BoxShadow(
            color: context.primary.withValues(alpha: isDark ? 0.20 : 0.12),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}
