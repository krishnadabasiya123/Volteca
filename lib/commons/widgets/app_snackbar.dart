import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/theme/app_palette.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/app_text_size.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

enum AppSnackType { info, success, error, warning }

/// Stacked snackbar system (max 3 visible, iOS-notification style).
///
/// Lifecycle of an item
///   show() -> active (entry animation) -> startDismissal() (exit animation)
///   -> remove() (deleted from list, overlay torn down when empty).
class AppSnack {
  AppSnack._();

  static const int _maxVisible = 3;
  static const Duration _entryDuration = Duration(milliseconds: 350);
  static const Duration _depthShiftDuration = Duration(milliseconds: 250);

  static final ValueNotifier<List<SnackItem>> _items = ValueNotifier(const []);
  static OverlayEntry? _entry;
  static int _id = 0;

  static void show(
    BuildContext context,
    String message, {
    AppSnackType type = AppSnackType.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    // (Re)mount the overlay if it was torn down.
    if (_entry == null || _entry?.mounted == false) {
      _entry?.remove();
      _entry = _mount(context);
    }

    // Evict the oldest ACTIVE item when the visible stack is full.
    final active = _items.value.where((it) => !it.isRemoving);
    if (active.length >= _maxVisible) {
      startDismissal(active.first.id);
    }

    final item = SnackItem(
      _id++,
      message,
      type,
      actionLabel: actionLabel,
      onAction: onAction,
    );
    item.timer = Timer(duration, () => startDismissal(item.id));
    _items.value = [..._items.value, item];
  }

  /// Marks the item as removing so its card can play the exit animation.
  /// Actual deletion happens in [remove], called by the card when done.
  static void startDismissal(int id) {
    var changed = false;
    for (final it in _items.value) {
      if (it.id == id && !it.isRemoving) {
        it
          ..isRemoving = true
          ..cancelTimer();
        changed = true;
      }
    }
    // Mutate items but publish a NEW list reference so the notifier fires.
    // Item identity is preserved -> widget keys stay stable.
    if (changed) _items.value = List.of(_items.value);
  }

  static void remove(int id) {
    final next = _items.value.where((it) => it.id != id).toList();
    for (final it in _items.value) {
      if (it.id == id) it.cancelTimer();
    }
    _items.value = next;

    if (next.isEmpty) {
      _entry?.remove();
      _entry = null;
    }
  }

  /// Immediately clears everything (e.g. on logout / route reset).
  static void clearAll() {
    for (final it in _items.value) {
      it.cancelTimer();
    }
    _items.value = const [];
    _entry?.remove();
    _entry = null;
  }

  static OverlayEntry _mount(BuildContext context) {
    final entry = OverlayEntry(builder: (_) => _SnackHost(items: _items));
    Overlay.of(context, rootOverlay: true).insert(entry);
    return entry;
  }
}

class SnackItem {
  SnackItem(
    this.id,
    this.message,
    this.type, {
    this.actionLabel,
    this.onAction,
  });

  final int id;
  final String message;
  final AppSnackType type;
  final String? actionLabel;
  final VoidCallback? onAction;

  bool isRemoving = false;
  Timer? timer;

  void cancelTimer() {
    timer?.cancel();
    timer = null;
  }
}

class _SnackHost extends StatelessWidget {
  const _SnackHost({required this.items});

  final ValueNotifier<List<SnackItem>> items;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 24.rh(context),
      child: RepaintBoundary(
        child: ValueListenableBuilder<List<SnackItem>>(
          valueListenable: items,
          builder: (context, list, _) {
            // Depth is computed against ACTIVE items only, so when the
            // oldest dismisses, remaining cards slide forward smoothly.
            final active = list.where((it) => !it.isRemoving).toList(growable: false);

            return Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [for (final item in list) _buildCard(item, active)],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCard(SnackItem item, List<SnackItem> active) {
    // Removing items animate out at depth 0 (front) and, because list order
    // is insertion order, they naturally render BEHIND newer active cards.
    final depth = item.isRemoving ? 0 : active.length - 1 - active.indexOf(item);

    // Anything deeper than the visible window is not built at all.
    if (depth >= AppSnack._maxVisible) {
      return SizedBox.shrink(key: ValueKey(item.id));
    }

    // STABLE key: identical whether the item is active or removing.
    // This preserves _SnackCardState so didUpdateWidget can reverse
    // the animation instead of the widget being destroyed/recreated.
    return _SnackCard(key: ValueKey(item.id), item: item, depth: depth);
  }
}

class _SnackCard extends StatefulWidget {
  const _SnackCard({required this.item, required this.depth, super.key});

  final SnackItem item;
  final int depth;

  @override
  State<_SnackCard> createState() => _SnackCardState();
}

class _SnackCardState extends State<_SnackCard> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppSnack._entryDuration,
  );

  late final Animation<Offset> _slide =
      Tween<Offset>(
        begin: const Offset(0, 1.2),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInBack,
        ),
      );

  late final Animation<double> _scale = Tween<double>(begin: 0.85, end: 1).animate(
    CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ),
  );

  late final Animation<double> _fade = Tween<double>(begin: 0, end: 1).animate(
    CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
    // Edge case: item was already flagged as removing before first build.
    if (widget.item.isRemoving) _startExit();
  }

  @override
  void didUpdateWidget(covariant _SnackCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.isRemoving) _startExit();
  }

  void _startExit() {
    final status = _controller.status;
    if (status == AnimationStatus.reverse || status == AnimationStatus.dismissed) return;

    _controller.reverse().then((_) {
      if (mounted) AppSnack.remove(widget.item.id);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // TweenAnimationBuilder smoothly animates depth changes (0 -> 1 -> 2)
    // when new snacks arrive, instead of the old instant jump.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: widget.depth.toDouble()),
      duration: AppSnack._depthShiftDuration,
      curve: Curves.easeOutCubic,
      builder: (context, depth, child) {
        final targetScale = (1.0 - (depth * 0.05)).clamp(0.0, 1.0);
        final targetOpacity = (1.0 - (depth * 0.20)).clamp(0.0, 1.0);
        final targetTranslation = -(depth * 10.rh(context));

        return Opacity(
          opacity: targetOpacity,
          child: Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.identity()
              ..translateByDouble(0, targetTranslation, 0, 1)
              ..scaleByDouble(targetScale, targetScale, 1, 1),
            child: child,
          ),
        );
      },
      // Entry/exit animations live in the child so the depth builder
      // above does NOT rebuild them every frame.
      child: FadeTransition(
        opacity: _fade,
        child: ScaleTransition(
          scale: _scale,
          child: SlideTransition(
            position: _slide,
            child: Dismissible(
              key: ValueKey('dismiss_${widget.item.id}'),
              // Only the front-most, non-removing card is swipeable.
              direction: (widget.depth == 0 && !widget.item.isRemoving) ? DismissDirection.horizontal : DismissDirection.none,
              onDismissed: (_) => AppSnack.remove(widget.item.id),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.rw(context)),
                child: _card(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: 16.rw(context),
          vertical: 14.rh(context),
        ),
        decoration: BoxDecoration(
          color: _bg(context),
          borderRadius: BorderRadius.circular(16.rh(context)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16.rh(context),
              offset: Offset(0, 6.rh(context)),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(_icon(), color: _fg(context), size: 20.rh(context)),
            SizedBox(width: 12.rw(context)),
            Expanded(
              child: CustomText(
                widget.item.message.tr,
                color: _fg(context),
                fontSize: context.textSize.t13,
                fontWeight: FontWeight.w500,
                maxLines: 2,
              ),
            ),
            if (widget.item.actionLabel != null && widget.item.onAction != null) ...[
              SizedBox(width: 8.rw(context)),
              TextButton(
                onPressed: () {
                  widget.item.onAction!();
                  AppSnack.remove(widget.item.id);
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.rw(context),
                    vertical: 6.rh(context),
                  ),
                  backgroundColor: AppPalette.white.withValues(alpha: 0.15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.rh(context)),
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: CustomText(
                  widget.item.actionLabel!.tr,
                  color: _fg(context),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _bg(BuildContext context) => switch (widget.item.type) {
    AppSnackType.info => context.colorScheme.primary,
    AppSnackType.success => AppPalette.success,
    AppSnackType.error => AppPalette.error,
    AppSnackType.warning => AppPalette.warning,
  };

  Color _fg(BuildContext context) => widget.item.type == AppSnackType.info ? context.colorScheme.onPrimary : AppPalette.white;

  IconData _icon() => switch (widget.item.type) {
    AppSnackType.info => Icons.info_outline_rounded,
    AppSnackType.success => Icons.check_circle_outline_rounded,
    AppSnackType.error => Icons.error_outline_rounded,
    AppSnackType.warning => Icons.warning_amber_rounded,
  };
}

extension AppSnackContext on BuildContext {
  void showSnack(
    String message, {
    AppSnackType type = AppSnackType.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    AppSnack.show(
      this,
      message,
      type: type,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  void snackbar(
    String message, {
    AppSnackType type = AppSnackType.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    AppSnack.show(
      this,
      message,
      type: type,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}
