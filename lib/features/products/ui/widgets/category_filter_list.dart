import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/design_tokens.dart';
import '../bloc/products_bloc.dart';
import '../bloc/products_event.dart';

class CategoryFilterList extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;

  const CategoryFilterList({
    super.key,
    required this.categories,
    required this.selectedCategory,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) =>
            const SizedBox(width: DesignTokens.spaceSm),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == selectedCategory;
          return ChoiceChip(
            label: Text(
              category[0].toUpperCase() + category.substring(1),
            ),
            selected: isSelected,
            onSelected: (_) => context
                .read<ProductsBloc>()
                .add(SelectCategoryEvent(category)),
            selectedColor: AppTheme.primaryColor,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : AppTheme.primaryColor,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            backgroundColor: AppTheme.surfaceColor,
            shape: RoundedRectangleBorder(
              borderRadius: AppTheme.radiusSm,
              side: BorderSide(
                color: isSelected ? AppTheme.primaryColor : AppTheme.borderColor,
              ),
            ),
            showCheckmark: false,
          );
        },
      ),
    );
  }
}
