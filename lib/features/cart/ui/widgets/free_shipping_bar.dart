import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/design_tokens.dart';
import '../cubit/cart_cubit.dart';

class FreeShippingBar extends StatelessWidget {
  const FreeShippingBar({super.key});

  @override
  Widget build(BuildContext context) {
    final cartCubit = context.watch<CartCubit>();
    final unlocked = cartCubit.isFreeShippingUnlocked;
    final remaining = cartCubit.remainingForFreeShipping;
    final progress = cartCubit.freeShippingProgress;

    return Container(
      padding: const EdgeInsets.all(DesignTokens.spaceMd),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: AppTheme.radiusMd,
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            unlocked
                ? 'Free shipping unlocked'
                : 'Add \$${remaining.toStringAsFixed(2)} more for free shipping',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: unlocked ? AppTheme.accentColor : AppTheme.primaryColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: DesignTokens.spaceSm),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: progress),
            duration: DesignTokens.animNormal,
            curve: DesignTokens.animCurve,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: AppTheme.radiusPill,
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: AppTheme.borderColor,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    unlocked ? AppTheme.accentColor : AppTheme.primaryColor,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
