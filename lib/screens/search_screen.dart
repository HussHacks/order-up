import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:order_up/providers/product_provider.dart';
import 'package:order_up/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:order_up/widgets/product_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: GoogleFonts.poppins(),
          decoration: InputDecoration(
            hintText: 'Search for food...',
            hintStyle: GoogleFonts.poppins(
              color: AppTheme.textSecondaryColor,
              fontSize: 14,
            ),
            border: InputBorder.none,
            hintMaxLines: 1,
          ),
          onChanged: (value) {
            setState(() => _query = value);
          },
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Categories
          SizedBox(
            height: 64,
            child: Consumer<ProductProvider>(
              builder: (context, productProvider, _) {
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: productProvider.categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final category = productProvider.categories[index];
                    return _buildFilterChip(
                      category,
                      category == productProvider.selectedCategory,
                    );
                  },
                );
              },
            ),
          ),
          // Results
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (context, productProvider, _) {
                final query = _query.trim().toLowerCase();
                final results = productProvider.products.where((product) {
                  return query.isEmpty ||
                      product.name.toLowerCase().contains(query) ||
                      product.description.toLowerCase().contains(query) ||
                      product.tags.any(
                        (tag) => tag.toLowerCase().contains(query),
                      );
                }).toList();

                if (_query.isNotEmpty && results.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: AppTheme.textSecondaryColor.withOpacity(0.5)),
                        const SizedBox(height: 16),
                        Text(
                          'No results found',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimaryColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try searching for something else',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: AppTheme.textSecondaryColor,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: ProductCard(product: results[index]),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return FilterChip(
      label: Text(
        label,
        style: GoogleFonts.poppins(
          color: isSelected ? Colors.white : AppTheme.textSecondaryColor,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        context.read<ProductProvider>().setSelectedCategory(label);
      },
      backgroundColor: Colors.white,
      selectedColor: AppTheme.primaryColor,
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: isSelected ? AppTheme.primaryColor : const Color(0xFFE5E7EB),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}