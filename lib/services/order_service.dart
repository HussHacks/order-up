import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:order_up/models/order_model.dart';
import 'package:order_up/models/cart_item_model.dart';
import 'package:order_up/services/firebase_service.dart';
import 'package:order_up/services/auth_service.dart';
import 'package:uuid/uuid.dart';

class OrderService {
  final FirebaseService _firebaseService = FirebaseService();
  final AuthService _authService = AuthService();
  final Uuid _uuid = const Uuid();

  // Create order
  Future<String> createOrder({
    required List<CartItemModel> items,
    required String deliveryAddress,
    required String paymentMethod,
    String? notes,
  }) async {
    final user = _firebaseService.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final subtotal = items.fold(0.0, (sum, item) => sum + item.totalPrice);
    const deliveryFee = 2.99;
    final tax = subtotal * 0.08; // 8% tax
    final total = subtotal + deliveryFee + tax;

    final orderId = _uuid.v4();
    final order = OrderModel(
      id: orderId,
      userId: user.uid,
      items: items,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      tax: tax,
      total: total,
      deliveryAddress: deliveryAddress,
      paymentMethod: paymentMethod,
      status: OrderStatus.pending,
      createdAt: DateTime.now(),
      estimatedDeliveryTime: DateTime.now().add(const Duration(minutes: 45)),
      notes: notes,
    );

    await _firebaseService.ordersCollection.doc(orderId).set(order.toMap());

    // Track order in user history (non-blocking)
    try {
      await _authService.addOrderToUser(user.uid, orderId);
    } catch (_) {
      // Don't fail the order if user tracking fails
    }

    return orderId;
  }

  // Get user orders
  Stream<List<OrderModel>> getUserOrders() {
    final user = _firebaseService.auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firebaseService.ordersCollection
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Get order by ID
  Future<OrderModel?> getOrderById(String orderId) async {
    final doc = await _firebaseService.ordersCollection.doc(orderId).get();
    if (doc.exists) {
      return OrderModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  // Update order status (admin only)
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _firebaseService.ordersCollection.doc(orderId).update({'status': status.name});
  }

  // Cancel order
  Future<void> cancelOrder(String orderId) async {
    await _firebaseService.ordersCollection.doc(orderId).update({'status': OrderStatus.cancelled.name});
  }
}