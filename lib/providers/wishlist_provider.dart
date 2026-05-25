import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../services/notification_service.dart';

class WishlistProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Set<int> _wishlistIds = {};

  WishlistProvider() {
    // React to auth state changes — load/clear wishlist accordingly
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        _loadWishlist(user.uid);
      } else {
        _wishlistIds.clear();
        notifyListeners();
      }
    });
  }

  Set<int> get wishlistIds => _wishlistIds;
  int get count => _wishlistIds.length;

  bool isWishlisted(int productId) => _wishlistIds.contains(productId);

  Future<void> _loadWishlist(String uid) async {
    try {
      final snapshot = await _firestore
          .collection('wishlists')
          .doc(uid)
          .collection('items')
          .get();
      _wishlistIds.clear();
      for (var doc in snapshot.docs) {
        final id = doc.data()['productId'];
        if (id is int) _wishlistIds.add(id);
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> toggleWishlist(Product product) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docRef = _firestore
        .collection('wishlists')
        .doc(user.uid)
        .collection('items')
        .doc(product.id.toString());

    if (_wishlistIds.contains(product.id)) {
      _wishlistIds.remove(product.id);
      notifyListeners();
      await docRef.delete();
    } else {
      _wishlistIds.add(product.id);
      notifyListeners();
      await docRef.set({
        'productId': product.id,
        'name': product.name,
        'price': product.price,
        'image': product.image,
        'category': product.category,
        'addedAt': FieldValue.serverTimestamp(),
      });
      // Fire wishlist notification
      await NotificationService.onWishlistAdded(
        uid: user.uid,
        productName: product.name,
      );
    }
  }
}
