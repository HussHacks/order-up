import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:order_up/models/cart_item_model.dart';
import 'package:order_up/models/order_model.dart';
import 'package:order_up/services/order_service.dart';

class OrderProvider with ChangeNotifier {
  final OrderService _orderService = OrderService();

  List<OrderModel> _orders = [];
  bool _isLoading = false;
  bool _isPlacingOrder = false;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  bool get isPlacingOrder => _isPlacingOrder;

  OrderProvider() {
    _loadOrders();
  }

  void _loadOrders() {
    _isLoading = true;
    notifyListeners();

    _orderService.getUserOrders().listen((orders) {
      _orders = orders;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<String?> placeOrder({
    required List<CartItemModel> items,
    required String deliveryAddress,
    required String paymentMethod,
    String? notes,
  }) async {
    _isPlacingOrder = true;
    notifyListeners();

    try {
      final orderId = await _orderService.createOrder(
        items: items,
        deliveryAddress: deliveryAddress,
        paymentMethod: paymentMethod,
        notes: notes,
      ).timeout(const Duration(seconds: 10), onTimeout: () {
        throw Exception('Order is taking too long. Please try again.');
      });
      return orderId;
    } catch (e) {
      return null;
    } finally {
      _isPlacingOrder = false;
      notifyListeners();
    }
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    return await _orderService.getOrderById(orderId);
  }
}