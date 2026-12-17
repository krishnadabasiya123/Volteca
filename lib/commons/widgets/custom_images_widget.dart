import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:voltaca/core/constants/app_images.dart';
import 'package:voltaca/core/theme/theme_context.dart';

/// A single image widget that handles every source and format:
///
/// **Formats:** SVG · PNG · JPG · JPEG · WebP · GIF
/// **Sources:** Network (http/https) · Asset (assets/) · File (device path)
///
/// ```dart
/// CustomImage('assets/icons/logo.svg', color: Colors.white);
/// CustomImage('assets/images/banner.png', width: 300);
/// CustomImage('https://example.com/tile.jpg', radius: 12);
/// CustomImage.circular(imageUrl: user.avatar, width: 48, height: 48);
/// ```
class CustomImage extends StatelessWidget {
  const CustomImage(
    this.imageUrl, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.color,
    this.radius,
    this.isCircular = false,
    this.package,
    this.supportsRTL = false,
    this.cacheWidth,
    this.cacheHeight,
    this.semanticLabel,
    this.placeholder,
    this.error,
    this.fadeInDuration = const Duration(milliseconds: 300),
  });

  /// Circular avatar variant (defaults to cover fit + circle clip).
  const CustomImage.circular({
    required this.imageUrl,
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.color,
    this.package,
    this.supportsRTL = false,
    this.cacheWidth,
    this.cacheHeight,
    this.semanticLabel,
    this.placeholder,
    this.error,
    this.fadeInDuration = const Duration(milliseconds: 50),
  }) : isCircular = true,
       radius = null;

  /// Network URL, asset path, or local file path.
  /// Format (SVG vs PNG/JPG/JPEG) is auto-detected from the extension.
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;

  /// Tint color — works on SVGs and local images.
  final Color? color;

  /// Corner radius. Ignored when [isCircular] is true.
  final double? radius;
  final bool isCircular;

  /// For images inside a Flutter package.
  final String? package;
  final bool supportsRTL;

  /// Decode size hints to reduce memory for large images.
  final int? cacheWidth;
  final int? cacheHeight;

  final String? semanticLabel;

  /// Custom placeholder / error widgets. Defaults provided when null.
  final Widget? placeholder;
  final Widget? error;

  final Duration fadeInDuration;

  // ---------------------------------------------------------------
  // Source detection — no synchronous disk I/O, just string checks.
  //
  //   .svg extension  →  SVG path  (SvgPicture)
  //   anything else   →  image path (PNG/JPG/JPEG/WebP/GIF via Image)
  //
  //   http/https      →  network
  //   / or file:      →  local file
  //   everything else →  asset
  // ---------------------------------------------------------------

  _Source get _source {
    final lower = imageUrl.toLowerCase();
    final isSvg = lower.endsWith('.svg');

    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return isSvg ? _Source.networkSvg : _Source.networkImage;
    }
    if (imageUrl.startsWith('/') || lower.startsWith('file:')) {
      return isSvg ? _Source.fileSvg : _Source.fileImage;
    }
    return isSvg ? _Source.assetSvg : _Source.assetImage;
  }

  ColorFilter? get _colorFilter => color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn);

  Widget _placeholder(BuildContext context) => placeholder ?? _fallback(context);

  Widget _error(BuildContext context) => error ?? _fallback(context);

  /// Default placeholder/error graphic. Centered with [BoxFit.contain] and
  /// proportional padding so logos never stretch or crowd overlays.
  Widget _fallback(BuildContext context) {
    if (imageUrl == AppImage.placeHolderImage) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: width,
      height: height,
      color: context.primary.withValues(alpha: isDark ? 0.16 : 0.08),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shortest = constraints.biggest.shortestSide;
          final pad = shortest.isFinite ? (shortest * 0.22).clamp(6.0, 26.0) : 14.0;
          return Padding(
            padding: EdgeInsets.all(pad),
            child: Center(
              child: CustomImage(
                AppImage.placeHolderImage,
                color: context.primary,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (imageUrl.trim().isEmpty) {
      return Container(
        width: width,
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: (isCircular || radius == null) ? null : BorderRadius.circular(radius!),
        ),
        child: _error(context),
      );
    }

    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: (isCircular || radius == null) ? null : BorderRadius.circular(radius!),
      ),
      child: switch (_source) {
        // ---- Network PNG / JPG / JPEG / WebP / GIF ----
        _Source.networkImage => CachedNetworkImage(
          imageUrl: imageUrl,
          width: width,
          height: height,
          fit: fit,
          alignment: alignment.resolve(Directionality.of(context)),
          memCacheWidth: cacheWidth,
          memCacheHeight: cacheHeight,
          fadeInDuration: fadeInDuration,
          fadeOutDuration: fadeInDuration,
          placeholder: (context, _) => _placeholder(context),
          errorWidget: (context, _, _) => _error(context),
        ),

        // ---- Network SVG ----
        // _Source.networkSvg => SvgPicture.network(
        //   imageUrl,
        //   width: width,
        //   height: height,
        //   fit: fit,
        //   alignment: alignment,
        //   colorFilter: _colorFilter,
        //   matchTextDirection: supportsRTL,
        //   semanticsLabel: semanticLabel,
        //   placeholderBuilder: _placeholder,
        // ),
        _Source.networkSvg => SvgPicture.network(
          imageUrl,
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          colorFilter: _colorFilter,
          matchTextDirection: supportsRTL,
          semanticsLabel: semanticLabel,
          // placeholderBuilder: _placeholder,
          // errorBuilder: (context, error, stackTrace) {
          // log('SVG load error: $error');
          //   return _error(context);
          // },
        ),

        // ---- Asset PNG / JPG / JPEG / WebP / GIF ----
        _Source.assetImage => Image.asset(
          imageUrl,
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          color: color,
          package: package,
          cacheWidth: cacheWidth,
          cacheHeight: cacheHeight,
          matchTextDirection: supportsRTL,
          semanticLabel: semanticLabel,
          errorBuilder: (context, _, _) => _error(context),
        ),

        // ---- Asset SVG ----
        _Source.assetSvg => SvgPicture.asset(
          imageUrl,
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          colorFilter: _colorFilter,
          package: package,
          matchTextDirection: supportsRTL,
          semanticsLabel: semanticLabel,
          placeholderBuilder: _placeholder,
        ),

        // ---- File PNG / JPG / JPEG / WebP / GIF ----
        _Source.fileImage => Image.file(
          File(imageUrl),
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          color: color,
          cacheWidth: cacheWidth,
          cacheHeight: cacheHeight,
          semanticLabel: semanticLabel,
          errorBuilder: (context, _, _) => _error(context),
        ),

        // ---- File SVG ----
        _Source.fileSvg => SvgPicture.file(
          File(imageUrl),
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          colorFilter: _colorFilter,
          matchTextDirection: supportsRTL,
          semanticsLabel: semanticLabel,
          placeholderBuilder: _placeholder,
        ),
      },
    );
  }
}

/// Two formats (SVG vs image) × three sources (network, asset, file).
enum _Source {
  networkImage, // PNG, JPG, JPEG, WebP, GIF from URL
  networkSvg, // SVG from URL
  assetImage, // PNG, JPG, JPEG, WebP, GIF from assets/
  assetSvg, // SVG from assets/
  fileImage, // PNG, JPG, JPEG, WebP, GIF from device
  fileSvg, // SVG from device
}
