import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/design_tokens.dart';
import '../bloc/products_bloc.dart';
import '../bloc/products_event.dart';

class ProductSearchBar extends StatefulWidget {
  const ProductSearchBar({super.key});

  @override
  State<ProductSearchBar> createState() => _ProductSearchBarState();
}

class _ProductSearchBarState extends State<ProductSearchBar> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DesignTokens.spaceLg,
        DesignTokens.spaceSm,
        DesignTokens.spaceLg,
        DesignTokens.spaceMd,
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {});
          context.read<ProductsBloc>().add(SearchProductsEvent(value));
        },
        decoration: InputDecoration(
          hintText: 'Search products...',
          prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
          suffixIcon: AnimatedSwitcher(
            duration: DesignTokens.animFast,
            child: _searchController.text.isNotEmpty
                ? IconButton(
                    key: const ValueKey('clear_search'),
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                      context
                          .read<ProductsBloc>()
                          .add(const SearchProductsEvent(''));
                    },
                  )
                : const SizedBox.shrink(key: ValueKey('empty_search')),
          ),
        ),
      ),
    );
  }
}
