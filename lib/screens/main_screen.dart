import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:order_up/providers/auth_provider.dart';
import 'package:order_up/providers/cart_provider.dart';
import 'package:order_up/screens/cart_screen.dart';
import 'package:order_up/screens/favorites_screen.dart';
import 'package:order_up/screens/home_screen.dart';
import 'package:order_up/screens/profile_screen.dart';
import 'package:order_up/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const FavoritesScreen(),
    const CartScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) => setState(() => _selectedIndex = index),
            type: BottomNavigationBarType.fixed,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home_outlined, size: 24),
                activeIcon: const Icon(Icons.home, size: 24, color: AppTheme.primaryColor),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.favorite_outline, size: 24),
                activeIcon: const Icon(Icons.favorite, size: 24, color: AppTheme.primaryColor),
                label: 'Favorites',
              ),
              BottomNavigationBarItem(
                icon: badges.Badge(
                  position: badges.BadgePosition.topEnd(top: 0, end: 0),
                  showBadge: cartProvider.isNotEmpty,
                  badgeContent: Text(
                    cartProvider.itemCount.toString(),
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Icon(Icons.shopping_cart_outlined, size: 24),
                ),
                activeIcon: badges.Badge(
                  position: badges.BadgePosition.topEnd(top: 0, end: 0),
                  showBadge: cartProvider.isNotEmpty,
                  badgeContent: Text(
                    cartProvider.itemCount.toString(),
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Icon(Icons.shopping_cart, size: 24, color: AppTheme.primaryColor),
                ),
                label: 'Cart',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline, size: 24),
                activeIcon: const Icon(Icons.person, size: 24, color: AppTheme.primaryColor),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}