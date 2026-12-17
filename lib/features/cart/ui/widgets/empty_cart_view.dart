import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/design_tokens.dart';

class EmptyCartView extends StatelessWidget {
  const EmptyCartView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: DesignTokens.spaceHuge),
      child: Center(
        child: Text(
          'Your cart is empty',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
      ),
    );
  }
}
