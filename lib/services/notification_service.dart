import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Top-level background message handler — must be a top-level function
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Background messages are shown automatically by FCM on Android.
  // Save to Firestore inbox if user is known from message data.
  final uid = message.data['uid'] as String?;
  if (uid != null && uid.isNotEmpty) {
    await NotificationService._saveToInbox(
      uid: uid,
      title: message.notification?.title ?? message.data['title'] ?? 'Sahama Fashion',
      body: message.notification?.body ?? message.data['body'] ?? '',
      type: message.data['type'] ?? 'general',
    );
  }
}

class NotificationService {
  NotificationService._();

  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();

  /// Android notification channel
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'sahama_fashion_channel',
    'Sahama Fashion',
    description: 'Order updates, promotions, and new arrivals.',
    importance: Importance.high,
    playSound: true,
  );

  // ── Initialization ───────────────────────────────────────────────────────

  static Future<void> initialize() async {
    try {
      // 1. Request permission
      await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (!kIsWeb) {
        // 2. Set up local notifications (for foreground messages)
        const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
        const iosInit = DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );
        await _localNotif.initialize(
          const InitializationSettings(android: androidInit, iOS: iosInit),
        );

        // 3. Create the Android channel
        await _localNotif
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.createNotificationChannel(_channel);

        // 4. Background handler
        FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      }

      // 5. Foreground handler — show local notification banner
      FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
        final notification = message.notification;
        if (notification != null && !kIsWeb) {
          await _localNotif.show(
            notification.hashCode,
            notification.title,
            notification.body,
            NotificationDetails(
              android: AndroidNotificationDetails(
                _channel.id,
                _channel.name,
                channelDescription: _channel.description,
                importance: Importance.high,
                priority: Priority.high,
                icon: '@mipmap/ic_launcher',
              ),
            ),
            payload: jsonEncode(message.data),
          );
        }

        // Also write to Firestore inbox
        final uid = message.data['uid'] as String? ??
            FirebaseAuth.instance.currentUser?.uid;
        if (uid != null) {
          await _saveToInbox(
            uid: uid,
            title: notification?.title ?? message.data['title'] ?? 'Sahama Fashion',
            body: notification?.body ?? message.data['body'] ?? '',
            type: message.data['type'] ?? 'general',
          );
        }
      });

      // 6. When app is opened from a notification
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        // Could navigate to a specific screen based on message.data['route']
      });
    } catch (e) {
      // FCM is not fully supported or configured on Web by default. 
      // Catching the exception ensures the app continues to load without a white screen.
      debugPrint('FCM Initialization skipped: $e');
    }
  }

  // ── FCM Token management ─────────────────────────────────────────────────

  /// Call after login — saves the FCM token to Firestore so the server can
  /// send targeted push notifications to this device.
  static Future<void> saveTokenForUser(String uid) async {
    try {
      final token = await _fcm.getToken();
      if (token != null) {
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'fcmToken': token,
          'fcmUpdatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      // Listen for token refreshes
      _fcm.onTokenRefresh.listen((newToken) {
        FirebaseFirestore.instance.collection('users').doc(uid).set({
          'fcmToken': newToken,
          'fcmUpdatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      });
    } catch (_) {}
  }

  /// Call on logout — removes the FCM token so no notifications are sent
  /// to a logged-out device.
  static Future<void> clearTokenForUser(String uid) async {
    try {
      await _fcm.deleteToken();
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({'fcmToken': FieldValue.delete()});
    } catch (_) {}
  }

  // ── Firestore inbox helpers ───────────────────────────────────────────────

  /// Writes a notification document to `users/{uid}/notifications/`.
  /// This is the inbox that the NotificationsScreen reads from.
  static Future<void> _saveToInbox({
    required String uid,
    required String title,
    required String body,
    required String type,
    Map<String, dynamic>? extra,
  }) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('notifications')
          .add({
        'title': title,
        'body': body,
        'type': type,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
        ...?extra,
      });
    } catch (_) {}
  }

  // ── App-triggered notifications ──────────────────────────────────────────

  /// Called when an order is placed successfully.
  static Future<void> onOrderPlaced({
    required String uid,
    required String orderId,
    required double total,
  }) async {
    await _saveToInbox(
      uid: uid,
      title: '🛍️ Order Confirmed!',
      body:
          'Your order #${orderId.substring(0, 8).toUpperCase()} for Rs. ${total.toStringAsFixed(0)} is being prepared.',
      type: 'order_placed',
      extra: {'orderId': orderId},
    );

    // Also show a local notification immediately (Mobile only)
    if (!kIsWeb) {
      await _localNotif.show(
        orderId.hashCode,
        '🛍️ Order Confirmed!',
        'Your order #${orderId.substring(0, 8).toUpperCase()} is being prepared.',
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
      );
    }
  }

  /// Called when the user adds a product to their wishlist.
  static Future<void> onWishlistAdded({
    required String uid,
    required String productName,
  }) async {
    await _saveToInbox(
      uid: uid,
      title: '❤️ Added to Wishlist',
      body: '$productName has been saved to your wishlist.',
      type: 'wishlist',
    );
  }

  /// Called when a user registers for the first time.
  static Future<void> onWelcome({required String uid, required String name}) async {
    await _saveToInbox(
      uid: uid,
      title: '👋 Welcome to Sahama Fashion, $name!',
      body:
          'Discover our curated editorial collections and find your signature style.',
      type: 'welcome',
    );
  }

  // ── Unread count stream ──────────────────────────────────────────────────

  /// Stream the count of unread notifications for badge purposes.
  static Stream<int> unreadCountStream(String uid) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.docs.length);
  }

  // ── Icon helper ──────────────────────────────────────────────────────────

  static IconData iconForType(String type) {
    switch (type) {
      case 'order_placed':
        return Icons.check_circle_outline;
      case 'order_shipped':
        return Icons.local_shipping_outlined;
      case 'order_delivered':
        return Icons.inventory_2_outlined;
      case 'wishlist':
        return Icons.favorite_border;
      case 'promotion':
        return Icons.local_offer_outlined;
      case 'new_arrivals':
        return Icons.star_border_outlined;
      case 'price_drop':
        return Icons.trending_down_outlined;
      case 'welcome':
        return Icons.waving_hand_outlined;
      default:
        return Icons.notifications_none_outlined;
    }
  }

  static Color colorForType(String type) {
    switch (type) {
      case 'order_placed':
      case 'order_delivered':
        return const Color(0xFF2E7D32);
      case 'order_shipped':
        return const Color(0xFF1565C0);
      case 'wishlist':
        return const Color(0xFFC62828);
      case 'promotion':
        return const Color(0xFF6A1B9A);
      case 'welcome':
        return const Color(0xFF785A1A);
      default:
        return const Color(0xFF785A1A);
    }
  }

  static Color bgForType(String type) {
    switch (type) {
      case 'order_placed':
      case 'order_delivered':
        return const Color(0xFFE8F5E9);
      case 'order_shipped':
        return const Color(0xFFE3F2FD);
      case 'wishlist':
        return const Color(0xFFFFEBEE);
      case 'promotion':
        return const Color(0xFFF3E5F5);
      case 'welcome':
        return const Color(0xFFF9DCDC);
      default:
        return const Color(0xFFEFEEE9);
    }
  }
}
