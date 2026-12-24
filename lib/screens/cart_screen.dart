import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:order_up/providers/cart_provider.dart';
import 'package:order_up/screens/checkout_screen.dart';
import 'package:order_up/theme/app_theme.dart';
import 'package:order_up/widgets/food_image.dart';
import 'package:provider/provider.dart';
import 'package:order_up/models/cart_item_model.dart';
import 'package:intl/intl.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final NumberFormat _currency = NumberFormat.currency(locale: 'en_US', symbol: '\$');

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    if (cartProvider.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Your Cart', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          centerTitle: true,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const Icon(Icons.shopping_cart_outlined, size: 48, color: Color(0xFF9CA3AF)),
              ),
              const SizedBox(height: 24),
              Text(
                'Your cart is empty',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add some delicious food to your cart',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppTheme.textSecondaryColor,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                    side: const BorderSide(color: AppTheme.primaryColor),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Start Ordering'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Your Cart', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: cartProvider.items.length,
              itemBuilder: (context, index) {
                final item = cartProvider.items[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildCartItem(item),
                );
              },
            ),
          ),
          // Order summary
          Container(
            padding: const EdgeInsets.all(20),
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
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildSummaryRow('Subtotal', cartProvider.subtotal),
                  const SizedBox(height: 8),
                  _buildSummaryRow('Delivery Fee', cartProvider.deliveryFee),
                  const SizedBox(height: 8),
                  _buildSummaryRow('Tax', cartProvider.tax),
                  const Divider(height: 24),
                  _buildSummaryRow('Total', cartProvider.total, isTotal: true),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 52,
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CheckoutScreen(
                              cartItems: cartProvider.items,
                              subtotal: cartProvider.subtotal,
                              deliveryFee: cartProvider.deliveryFee,
                              tax: cartProvider.tax,
                              total: cartProvider.total,
                            ),
                          ),
                        );
                      },
                      child: const Text('Proceed to Checkout'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(CartItemModel item) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: FoodImage(
            product: item.product,
            width: 80,
            height: 80,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.product.name,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimaryColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppTheme.errorColor, size: 20),
                    onPressed: () {
                      Provider.of<CartProvider>(context, listen: false).removeItem(item.product.id);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _currency.format(item.product.price),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondaryColor,
                ),
              ),
              if (item.specialInstructions.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Instructions: ${item.specialInstructions.join(', ')}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppTheme.textSecondaryColor,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove, size: 20, color: AppTheme.primaryColor),
                          onPressed: () => Provider.of<CartProvider>(context, listen: false)
                              .decrementQuantity(item.product.id),
                        ),
                        Text(
                          '${item.quantity}',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimaryColor,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add, size: 20, color: AppTheme.primaryColor),
                          onPressed: () => Provider.of<CartProvider>(context, listen: false)
                              .incrementQuantity(item.product.id),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _currency.format(item.totalPrice),
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, double value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
            color: isTotal ? AppTheme.textPrimaryColor : AppTheme.textSecondaryColor,
          ),
        ),
        Text(
          _currency.format(value),
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w500,
            color: isTotal ? AppTheme.primaryColor : AppTheme.textSecondaryColor,
          ),
        ),
      ],
    );
  }
}