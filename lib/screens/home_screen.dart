import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:order_up/providers/auth_provider.dart';
import 'package:order_up/providers/product_provider.dart';
import 'package:order_up/screens/search_screen.dart';
import 'package:order_up/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:order_up/widgets/product_card.dart';
import 'package:order_up/widgets/category_chip.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Good morning,',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textSecondaryColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Consumer<AuthProvider>(
                              builder: (context, auth, _) {
                                return Text(
                                  auth.userModel?.name ?? 'Customer',
                                  style: GoogleFonts.poppins(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimaryColor,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.notifications_none, color: AppTheme.textPrimaryColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Search bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SearchScreen()),
                        );
                      },
                      readOnly: true,
                      style: GoogleFonts.poppins(),
                      decoration: InputDecoration(
                        hintText: 'Search for food, restaurants...',
                        hintStyle: GoogleFonts.poppins(
                          color: AppTheme.textSecondaryColor,
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondaryColor, size: 20),
                        suffixIcon: const Icon(Icons.tune, color: AppTheme.textSecondaryColor, size: 20),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 16),
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Categories
            SizedBox(
              height: 100,
              child: Consumer<ProductProvider>(
                builder: (context, productProvider, _) {
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: productProvider.categories.length,
                    itemBuilder: (context, index) {
                      final category = productProvider.categories[index];
                      final isSelected = productProvider.selectedCategory == category;
                      return Padding(
                        padding: EdgeInsets.only(left: 20, right: index == productProvider.categories.length - 1 ? 20 : 0),
                        child: CategoryChip(category: category, isSelected: isSelected),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            // Popular Products Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Consumer<ProductProvider>(
                builder: (context, productProvider, _) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        productProvider.selectedCategory == 'All'
                            ? 'Popular'
                            : productProvider.selectedCategory,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimaryColor,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SearchScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'See All',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Consumer<ProductProvider>(
                builder: (context, productProvider, _) {
                  final popular = productProvider.popularProducts;
                  if (productProvider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (popular.isEmpty) {
                    return Center(
                      child: Text(
                        'No popular items yet',
                        style: GoogleFonts.poppins(color: AppTheme.textSecondaryColor),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: popular.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: ProductCard(product: popular[index]),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}