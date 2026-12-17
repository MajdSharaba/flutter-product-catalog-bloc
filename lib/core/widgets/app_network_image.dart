import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  Widget _buildBox({required Widget child}) {
    return Container(
      width: width ?? double.infinity,
      height: height ?? double.infinity,
      color: AppTheme.imageBackgroundColor,
      child: Center(child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (imageUrl.trim().isEmpty) {
      content = _buildBox(
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: AppTheme.textSecondary,
        ),
      );
    } else {
      content = CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, _) => _buildBox(
          child: const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        errorWidget: (_, _, _) => _buildBox(
          child: const Icon(
            Icons.image_not_supported_outlined,
            color: AppTheme.textSecondary,
          ),
        ),
      );
    }

  if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: content,
      );
    }

    return content;
  }
}
