import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';

class DatabaseSeeder {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final Random _random = Random();

  static Future<void> seedAllFakeData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('You must be logged in to seed data!');
    }
    
    final uid = user.uid;
    print('Starting database seed for user: $uid...');

    // 1. Seed Notifications
    await _seedNotifications(uid);
    print('✅ Notifications seeded');

    // 2. Seed Addresses
    await _seedAddresses(uid);
    print('✅ Addresses seeded');

    // 3. Seed Payment Methods
    await _seedPaymentMethods(uid);
    print('✅ Payment Methods seeded');

    // 4. Seed Wishlist
    await _seedWishlist(uid);
    print('✅ Wishlist seeded');

    // 5. Seed Orders
    await _seedOrders(uid);
    print('✅ Orders seeded');

    print('🎉 ALL DATA SUCCESSFULLY SEEDED!');
  }

  static Future<void> _seedNotifications(String uid) async {
    final col = _db.collection('users').doc(uid).collection('notifications');
    
    final notifications = [
      {'title': 'Spring Collection is Live!', 'body': 'Check out the new floral styles arriving this week.', 'type': 'new_arrivals'},
      {'title': 'Flash Sale: 20% Off', 'body': 'Use code FLASH20 at checkout for the next 24 hours.', 'type': 'promotion'},
      {'title': 'Your Order is Out for Delivery', 'body': 'Order #A8392K will be delivered today before 8 PM.', 'type': 'order_shipped'},
    ];

    for (var n in notifications) {
      await col.add({
        ...n,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  static Future<void> _seedAddresses(String uid) async {
    final col = _db.collection('users').doc(uid).collection('addresses');
    
    await col.add({
      'name': 'Home',
      'street': '123 Fashion Avenue',
      'city': 'Colombo',
      'state': 'Western Province',
      'zip': '00100',
      'isDefault': true,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await col.add({
      'name': 'Office',
      'street': '45 Tech Park, Block C',
      'city': 'Colombo',
      'state': 'Western Province',
      'zip': '00300',
      'isDefault': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> _seedPaymentMethods(String uid) async {
    final col = _db.collection('users').doc(uid).collection('payment_methods');
    
    await col.add({
      'type': 'Visa',
      'last4': '4242',
      'expiry': '12/26',
      'holderName': 'JANE DOE',
      'isDefault': true,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await col.add({
      'type': 'Mastercard',
      'last4': '5566',
      'expiry': '08/25',
      'holderName': 'JANE DOE',
      'isDefault': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> _seedWishlist(String uid) async {
    final col = _db.collection('wishlists').doc(uid).collection('items');
    
    final items = [
      {'id': 1, 'name': 'Emerald Silk Wrap Dress', 'price': 12990.0, 'category': 'Dresses', 'image': 'assets/images/listing_1.png'},
      {'id': 3, 'name': 'Nude Sculptural Heels', 'price': 8990.0, 'category': 'Heels', 'image': 'assets/images/listing_3.png'},
      {'id': 5, 'name': 'Midnight Croc Mini Bag', 'price': 11200.0, 'category': 'Accessories', 'image': 'assets/images/listing_5.png'},
    ];

    for (var item in items) {
      await col.doc(item['id'].toString()).set({
        'productId': item['id'],
        'name': item['name'],
        'price': item['price'],
        'image': item['image'],
        'category': item['category'],
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  static Future<void> _seedOrders(String uid) async {
    final col = _db.collection('orders');
    
    final statuses = ['Processing', 'Shipped', 'Delivered'];
    
    // Generate 4 fake past orders
    for (int i = 0; i < 4; i++) {
      final isDelivered = i > 1; // Last 2 are delivered
      
      await col.add({
        'userId': uid,
        'status': isDelivered ? 'Delivered' : statuses[_random.nextInt(2)],
        'total': (15000 + _random.nextInt(30000)).toDouble(), // Random total between 15k and 45k
        'createdAt': isDelivered 
            ? Timestamp.fromDate(DateTime.now().subtract(Duration(days: 10 + _random.nextInt(20)))) // Old order
            : Timestamp.fromDate(DateTime.now().subtract(Duration(days: _random.nextInt(3)))), // Recent order
        'items': [
          {
            'productId': 1 + _random.nextInt(10),
            'name': 'Sample Premium Product',
            'price': 12500.0,
            'image': 'assets/images/listing_1.png',
            'quantity': 1 + _random.nextInt(2),
          },
          {
            'productId': 1 + _random.nextInt(10),
            'name': 'Designer Accessory',
            'price': 4500.0,
            'image': 'assets/images/listing_2.png',
            'quantity': 1,
          }
        ]
      });
    }
  }
}
