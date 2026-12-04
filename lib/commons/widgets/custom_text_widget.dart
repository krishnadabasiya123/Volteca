import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:marquee/marquee.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart'; // context.textPrimary (AppColors)

/// Which flavour of [CustomText] is being built. Kept private so callers always
/// go through the named constructors instead of passing a raw enum.
enum _CustomTextKind { normal, rich, marquee }

/// A single text widget with three entry points:
///
///   CustomText('Hello')                       // plain, responsive text
///   CustomText.rich(mySpan)                    // rich/inline spans
///   CustomText.marquee('Long title…')          // auto-scrolls only if it overflows
///
/// Design notes (why this is more correct than the originals):
///  • Overflow is measured with the SAME style used for rendering AND with
///    `MediaQuery.textScalerOf` — so a user's accessibility text-size can't make
///    the rendered text overflow while the measurement says it fits.
///  • The marquee's leading widget is generic (`leading`), and the available
///    text width is read from an inner [LayoutBuilder] — no manual icon-width
///    math, so any leading widget works (Icon, your CustomImageWidget, a badge…).
///  • Marquee only kicks in when the text genuinely doesn't fit; otherwise it
///    renders as a normal static line (no needless animation / battery cost).
class CustomText extends StatelessWidget {
  /// Plain responsive text.
  const CustomText(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.textAlign,
    this.textDirection,
    this.maxLines = 10,
    this.showLineThrough = false,
    this.showUnderline = false,
    this.underlineOrLineColor,
    this.letterSpacing,
    this.textBaseline,
    this.height = 1.3,
    this.overflow = TextOverflow.ellipsis,
    this.softWrap = true,
    this.style,
  }) : _kind = _CustomTextKind.normal,
       textSpan = null,
       leading = null,
       spacing = 0,
       velocity = 0,
       blankSpace = 0,
       pauseAfterRound = Duration.zero,
       crossAxisAlignment = CrossAxisAlignment.center;

  /// Inline / rich text. Pass a built [InlineSpan].
  const CustomText.rich(
    this.textSpan, {
    super.key,
    this.textAlign,
    this.textDirection,
    this.maxLines = 10,
    this.overflow = TextOverflow.ellipsis,
    this.softWrap = true,
    this.style,
  }) : _kind = _CustomTextKind.rich,
       text = '',
       color = null,
       fontWeight = null,
       fontStyle = null,
       fontSize = null,
       showLineThrough = false,
       showUnderline = false,
       underlineOrLineColor = null,
       letterSpacing = null,
       textBaseline = null,
       height = 1.3,
       leading = null,
       spacing = 0,
       velocity = 0,
       blankSpace = 0,
       pauseAfterRound = Duration.zero,
       crossAxisAlignment = CrossAxisAlignment.center;

  /// Auto-scrolling text. Scrolls only when [text] overflows the available width;
  /// otherwise behaves like a normal (ellipsised) line.
  const CustomText.marquee(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.maxLines = 1,
    this.letterSpacing,
    this.textBaseline,
    this.height = 1.3,
    this.leading,
    this.spacing = 6,
    this.velocity = 30,
    this.blankSpace = 30,
    this.pauseAfterRound = const Duration(seconds: 2),
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.style,
  }) : _kind = _CustomTextKind.marquee,
       textSpan = null,
       showLineThrough = false,
       showUnderline = false,
       underlineOrLineColor = null,
       overflow = TextOverflow.clip,
       softWrap = false;

  // ---- Shared ----
  final String text;
  final InlineSpan? textSpan;
  final Color? color;
  final FontWeight? fontWeight;
  final FontStyle? fontStyle;
  final double? fontSize;
  final TextAlign? textAlign;
  final ui.TextDirection? textDirection;
  final int maxLines;
  final bool showLineThrough;
  final bool showUnderline;
  final Color? underlineOrLineColor;
  final double? letterSpacing;
  final TextBaseline? textBaseline;
  final double height;
  final TextOverflow overflow;
  final bool softWrap;
  final TextStyle? style;

  // ---- Marquee-only ----
  final Widget? leading;
  final double spacing;
  final double velocity;
  final double blankSpace;
  final Duration pauseAfterRound;
  final CrossAxisAlignment crossAxisAlignment;

  final _CustomTextKind _kind;

  TextStyle _resolveStyle(BuildContext context) {
    final decoration = showLineThrough
        ? TextDecoration.lineThrough
        : showUnderline
        ? TextDecoration.underline
        : null;

    final defaultStyle = DefaultTextStyle.of(context).style;
    final base = defaultStyle.merge(style);

    return base.copyWith(
      color: color ?? style?.color ?? base.color ?? context.textPrimary,
      fontWeight: fontWeight ?? style?.fontWeight ?? base.fontWeight,
      fontStyle: fontStyle ?? style?.fontStyle ?? base.fontStyle,
      fontSize: fontSize?.rf(context) ?? style?.fontSize?.rf(context) ?? base.fontSize,
      decoration: decoration ?? style?.decoration ?? base.decoration,
      decorationColor: underlineOrLineColor ?? style?.decorationColor ?? base.decorationColor,
      height: height != 1.3 ? height : (style?.height ?? base.height ?? 1.3),
      letterSpacing: letterSpacing ?? style?.letterSpacing ?? base.letterSpacing,
      textBaseline: textBaseline ?? style?.textBaseline ?? base.textBaseline,
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle(context);

    return switch (_kind) {
      _CustomTextKind.rich => Text.rich(
        textSpan!,
        style: style,
        textAlign: textAlign,
        textDirection: textDirection,
        maxLines: maxLines,
        overflow: overflow,
        softWrap: softWrap,
      ),
      _CustomTextKind.marquee => _AutoScrollText(
        text: text,
        style: style,
        textAlign: textAlign ?? TextAlign.start,
        textDirection: textDirection,
        maxLines: maxLines,
        leading: leading,
        spacing: spacing,
        velocity: velocity,
        blankSpace: blankSpace,
        pauseAfterRound: pauseAfterRound,
        crossAxisAlignment: crossAxisAlignment,
      ),
      _CustomTextKind.normal => Text(
        text,
        style: style,
        textAlign: textAlign,
        textDirection: textDirection,
        maxLines: maxLines,
        overflow: overflow,
        softWrap: softWrap,
      ),
    };
  }
}

/// Measures the text against the *actual* remaining width (via an inner
/// [LayoutBuilder]) using the same style + the active textScaler, then renders
/// either a [Marquee] (overflowing) or a static [Text] (fits).
class _AutoScrollText extends StatelessWidget {
  const _AutoScrollText({
    required this.text,
    required this.style,
    required this.textAlign,
    required this.maxLines,
    required this.leading,
    required this.spacing,
    required this.velocity,
    required this.blankSpace,
    required this.pauseAfterRound,
    required this.crossAxisAlignment,
    this.textDirection,
  });

  final String text;
  final TextStyle style;
  final TextAlign textAlign;
  final ui.TextDirection? textDirection;
  final int maxLines;
  final Widget? leading;
  final double spacing;
  final double velocity;
  final double blankSpace;
  final Duration pauseAfterRound;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);

    return Row(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        if (leading != null) ...[leading!, SizedBox(width: spacing)],
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final available = constraints.maxWidth;

              final painter = TextPainter(
                text: TextSpan(text: text, style: style),
                textDirection: textDirection ?? ui.TextDirection.ltr,
                maxLines: maxLines,
                textScaler: textScaler, // <- accessibility-correct measurement
              );

              if (maxLines == 1) {
                painter.layout();
              } else {
                painter.layout(maxWidth: available);
              }

              final overflows = maxLines == 1 ? painter.width > available + 0.5 : (painter.didExceedMaxLines || painter.width > available + 0.5);
              final lineHeight = painter.preferredLineHeight;
              painter.dispose();
              if (!overflows) {
                return Text(
                  text,
                  style: style,
                  textAlign: textAlign,
                  textDirection: textDirection,
                  maxLines: maxLines,
                  overflow: TextOverflow.ellipsis,
                );
              }

              final delay = Duration(
                milliseconds: Random().nextInt(1000) + 200,
              );

              return SizedBox(
                height: lineHeight * maxLines + 4,
                child: Marquee(
                  text: text,
                  style: style,
                  textDirection: textDirection ?? ui.TextDirection.ltr,
                  velocity: velocity,
                  blankSpace: blankSpace,
                  pauseAfterRound: pauseAfterRound,
                  startAfter: delay,
                  accelerationDuration: const Duration(seconds: 1),
                  accelerationCurve: Curves.linear,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
