import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/notification_service.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _firebaseUser;
  String _userName = '';
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider() {
    // Listen to Firebase auth state changes in real time
    _auth.authStateChanges().listen((User? user) async {
      _firebaseUser = user;
      if (user != null) {
        await _fetchUserName(user.uid);
      } else {
        _userName = '';
      }
      notifyListeners();
    });
  }

  // ── Getters ──────────────────────────────────────────────────────────────
  bool get isLoggedIn => _firebaseUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get firebaseUid => _firebaseUser?.uid;
  String get userName => _userName.isNotEmpty ? _userName : (_firebaseUser?.displayName ?? 'Member');
  String get userEmail => _firebaseUser?.email ?? '';

  /// Legacy map accessor kept for compatibility with profile_screen.dart
  Map<String, String> get user => {
    'name': userName,
    'email': userEmail,
    'gender': 'Member',
  };

  // ── Private helpers ───────────────────────────────────────────────────────
  Future<void> _fetchUserName(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        _userName = (doc.data()?['name'] as String?) ?? '';
      }
    } catch (_) {
      _userName = '';
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ── Auth actions ──────────────────────────────────────────────────────────

  /// Sign in with email + password. Returns true on success.
  Future<bool> login(String email, String password) async {
    _errorMessage = null;
    _setLoading(true);
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // Save FCM token for push notifications
      if (credential.user != null) {
        await NotificationService.saveTokenForUser(credential.user!.uid);
      }
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyError(e.code);
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  /// Register a new account, then save the user's name in Firestore.
  /// Returns true on success.
  Future<bool> register(String name, String email, String password) async {
    _errorMessage = null;
    _setLoading(true);
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user!.uid;

      // Update display name on the Firebase Auth profile
      await credential.user!.updateDisplayName(name.trim());

      // Persist the user's name to Firestore
      await _firestore.collection('users').doc(uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      _userName = name.trim();

      // Save FCM token + send welcome notification
      await NotificationService.saveTokenForUser(uid);
      await NotificationService.onWelcome(uid: uid, name: name.trim());

      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyError(e.code);
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'An unexpected error occurred. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  /// Sign out the current user.
  Future<void> logout() async {
    final uid = _firebaseUser?.uid;
    if (uid != null) {
      await NotificationService.clearTokenForUser(uid);
    }
    await _auth.signOut();
  }

  // ── Error messages ────────────────────────────────────────────────────────
  String _friendlyError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password. Please try again.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
