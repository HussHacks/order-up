import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:order_up/models/product_model.dart';
import 'package:order_up/services/firebase_service.dart';

class ProductService {
  final FirebaseService _firebaseService = FirebaseService();

  // Get all products
  Stream<List<ProductModel>> getProducts() {
    return _firebaseService.productsCollection
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Get products by category
  Stream<List<ProductModel>> getProductsByCategory(String category) {
    return _firebaseService.productsCollection
        .where('category', isEqualTo: category)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Get popular products
  Stream<List<ProductModel>> getPopularProducts() {
    return _firebaseService.productsCollection
        .where('isPopular', isEqualTo: true)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Search products
  Future<List<ProductModel>> searchProducts(String query) async {
    final snapshot = await _firebaseService.productsCollection
        .where('isAvailable', isEqualTo: true)
        .get();

    final products = snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .where((product) =>
            product.name.toLowerCase().contains(query.toLowerCase()) ||
            product.description.toLowerCase().contains(query.toLowerCase()) ||
            product.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase())))
        .toList();

    return products;
  }

  // Get product by ID
  Future<ProductModel?> getProductById(String id) async {
    final doc = await _firebaseService.productsCollection.doc(id).get();
    if (doc.exists) {
      return ProductModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  // Get all categories
  Stream<List<String>> getCategories() {
    return _firebaseService.categoriesCollection
        .orderBy('order')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => doc.id)
            .toList());
  }

  // Add product (admin only)
  Future<void> addProduct(ProductModel product) async {
    await _firebaseService.productsCollection.doc(product.id).set(product.toMap());
  }

  // Update product (admin only)
  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    await _firebaseService.productsCollection.doc(id).update(data);
  }

  // Delete product (admin only)
  Future<void> deleteProduct(String id) async {
    await _firebaseService.productsCollection.doc(id).delete();
  }
}