import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:order_up/models/user_model.dart';
import 'package:order_up/services/firebase_service.dart';

class AuthService {
  final FirebaseService _firebaseService = FirebaseService();

  // Get current user
  User? get currentUser => _firebaseService.auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges =>
      _firebaseService.auth.authStateChanges();

  // Sign up with email and password
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    final credential = await _firebaseService.auth
        .createUserWithEmailAndPassword(email: email, password: password);

    // Create user document in Firestore
    if (credential.user != null) {
      final userModel = UserModel(
        id: credential.user!.uid,
        name: name,
        email: email,
        phone: phone,
        address: '',
        profileImageUrl: '',
        createdAt: DateTime.now(),
      );
      await _firebaseService.usersCollection
          .doc(credential.user!.uid)
          .set(userModel.toMap());
    }

    return credential;
  }

  // Sign in with email and password
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await _firebaseService.auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _firebaseService.auth.sendPasswordResetEmail(email: email);
  }

  // Sign out
  Future<void> signOut() async {
    await _firebaseService.auth.signOut();
  }

  // Get user data
  Future<UserModel?> getUserData(String uid) async {
    final doc = await _firebaseService.usersCollection.doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  // Update user profile
  Future<void> updateUserProfile({
    required String uid,
    String? name,
    String? phone,
    String? address,
    String? profileImageUrl,
  }) async {
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (phone != null) updates['phone'] = phone;
    if (address != null) updates['address'] = address;
    if (profileImageUrl != null) updates['profileImageUrl'] = profileImageUrl;

    await _firebaseService.usersCollection.doc(uid).update(updates);
  }

  // Add/remove favorite
  Future<void> toggleFavorite(String userId, String productId) async {
    final userDoc = _firebaseService.usersCollection.doc(userId);
    await _firebaseService.firestore.runTransaction((transaction) async {
      final userSnapshot = await transaction.get(userDoc);
      final userData = userSnapshot.data() as Map<String, dynamic>?;
      final favorites = List<String>.from(
        userData?['favoriteProductIds'] ?? const <String>[],
      );

      if (favorites.contains(productId)) {
        favorites.removeWhere((favorite) => favorite == productId);
      } else {
        favorites.add(productId);
      }

      transaction.set(userDoc, {
        'favoriteProductIds': favorites,
      }, SetOptions(merge: true));
    });
  }

  // Check if product is favorite
  Future<bool> isFavorite(String userId, String productId) async {
    final userDoc = await _firebaseService.usersCollection.doc(userId).get();
    if (userDoc.exists) {
      final userData = userDoc.data() as Map<String, dynamic>;
      final favorites = List<String>.from(userData['favoriteProductIds'] ?? []);
      return favorites.contains(productId);
    }
    return false;
  }

  // Get user favorites
  Future<List<String>> getUserFavorites(String userId) async {
    final userDoc = await _firebaseService.usersCollection.doc(userId).get();
    if (userDoc.exists) {
      final userData = userDoc.data() as Map<String, dynamic>;
      return List<String>.from(userData['favoriteProductIds'] ?? []);
    }
    return [];
  }

  // Add order to user's order history
  Future<void> addOrderToUser(String userId, String orderId) async {
    final userDoc = _firebaseService.usersCollection.doc(userId);
    final userSnapshot = await userDoc.get();

    final userData = userSnapshot.data() as Map<String, dynamic>?;
    final orders = List<String>.from(
      (userData != null && userData['orderIds'] is List)
          ? userData['orderIds']
          : [],
    );
    orders.add(orderId);

    if (userSnapshot.exists) {
      await userDoc.update({'orderIds': orders});
    } else {
      await userDoc.set({'orderIds': orders}, SetOptions(merge: true));
    }
  }
}
