import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../data/product_data.dart';

class ProductProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Product> _listingProducts = [];
  List<Product> _homeProducts = [];
  bool _isLoading = true;
  bool _seeded = false;

  List<Product> get listingProducts => _listingProducts.isEmpty ? products : _listingProducts;
  List<Product> get homeProductsList => _homeProducts.isEmpty ? homeProducts : _homeProducts;
  bool get isLoading => _isLoading;

  ProductProvider() {
    _init();
  }

  Future<void> _init() async {
    try {
      // Check if products already exist in Firestore
      final snap = await _firestore.collection('products').limit(1).get();
      if (snap.docs.isEmpty && !_seeded) {
        await _seedProducts();
        _seeded = true;
      }
      await _loadProducts();
    } catch (_) {
      // Firestore unavailable — fall back to local data silently
      _listingProducts = [];
      _homeProducts = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _seedProducts() async {
    final batch = _firestore.batch();

    for (final p in products) {
      final ref = _firestore.collection('products').doc(p.id.toString());
      batch.set(ref, _productToMap(p, 'listing'));
    }
    for (final p in homeProducts) {
      final ref = _firestore.collection('products').doc(p.id.toString());
      batch.set(ref, _productToMap(p, 'home'));
    }

    await batch.commit();
  }

  Future<void> _loadProducts() async {
    final snap = await _firestore.collection('products').get();
    final listing = <Product>[];
    final home = <Product>[];

    for (final doc in snap.docs) {
      final data = doc.data();
      try {
        final product = Product(
          id: (data['id'] as num).toInt(),
          name: data['name'] as String,
          price: (data['price'] as num).toDouble(),
          originalPrice: data['originalPrice'] != null
              ? (data['originalPrice'] as num).toDouble()
              : null,
          category: data['category'] as String,
          description: data['description'] as String?,
          isLimited: data['isLimited'] as bool? ?? false,
          image: data['image'] as String,
          galleryImages: (data['galleryImages'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList(),
        );

        final type = data['type'] as String?;
        if (type == 'home') {
          home.add(product);
        } else {
          listing.add(product);
        }
      } catch (_) {
        continue;
      }
    }

    _listingProducts = listing;
    _homeProducts = home;
  }

  Map<String, dynamic> _productToMap(Product p, String type) {
    return {
      'id': p.id,
      'name': p.name,
      'price': p.price,
      'originalPrice': p.originalPrice,
      'category': p.category,
      'description': p.description,
      'isLimited': p.isLimited,
      'image': p.image,
      'galleryImages': p.galleryImages ?? [],
      'type': type,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Find a product by id across both lists (Firestore or local fallback)
  Product? findById(int id) {
    final all = [...listingProducts, ...homeProductsList];
    return all.where((p) => p.id == id).firstOrNull;
  }

  /// Admin: update product price in Firestore
  Future<void> updatePrice(int productId, double newPrice) async {
    await _firestore.collection('products').doc(productId.toString()).update({
      'price': newPrice,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _loadProducts();
    notifyListeners();
  }
}
