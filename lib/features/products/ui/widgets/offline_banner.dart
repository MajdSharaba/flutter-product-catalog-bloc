import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/design_tokens.dart';

class OfflineBanner extends StatelessWidget {
  final VoidCallback onRetry;

  const OfflineBanner({
    super.key,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(
        DesignTokens.spaceLg,
        0,
        DesignTokens.spaceLg,
        DesignTokens.spaceMd,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spaceMd,
        vertical: DesignTokens.spaceSm,
      ),
      decoration: BoxDecoration(
        color: AppTheme.offlineBannerBackground,
        borderRadius: AppTheme.radiusMd,
        border: Border.all(color: AppTheme.offlineBannerBorder),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 18,
            color: AppTheme.offlineBannerText,
          ),
          const SizedBox(width: DesignTokens.spaceSm),
          const Expanded(
            child: Text(
              'Offline mode — showing saved products',
              style: TextStyle(
                color: AppTheme.offlineBannerText,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          GestureDetector(
            onTap: onRetry,
            child: const Text(
              'Retry',
              style: TextStyle(
                color: AppTheme.offlineBannerText,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
