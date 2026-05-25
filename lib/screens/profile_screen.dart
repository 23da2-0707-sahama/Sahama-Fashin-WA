import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/auth_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/app_image.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Color(0xFF785A1A)),
          onPressed: () {},
        ),
        title: Text(
          'SAHAMA FASHION',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            letterSpacing: -0.5,
            color: const Color(0xFF785A1A),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Color(0xFF785A1A)),
            onPressed: () {},
          ),
        ],
      ),
      body: !auth.isLoggedIn 
          ? _buildLoggedOut(context) 
          : _buildLoggedIn(context, auth),
    );
  }

  Widget _buildLoggedOut(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Logged Out Hero Section
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: const Color(0xFFEFEEE9), // surface-container
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF785A1A).withValues(alpha: 0.05),
                width: 4,
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.account_circle,
                color: Color(0xFF785A1A),
                size: 48,
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            "Welcome to Sahama",
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: const Color(0xFF31332F),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Join our community for a curated shopping experience, exclusive early access to collections, and membership rewards.",
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.6,
              color: const Color(0xFF5E605B),
            ),
          ),
          const SizedBox(height: 40),
          
          // Action Buttons
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/login', arguments: 2);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF785A1A),
                foregroundColor: const Color(0xFFFFF8F1),
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 10,
                shadowColor: const Color(0xFF785A1A).withValues(alpha: 0.2),
              ),
              child: Text(
                "LOGIN TO ACCOUNT",
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/register', arguments: 2);
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 20),
                side: BorderSide(color: const Color(0xFF785A1A).withValues(alpha: 0.2)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                backgroundColor: Colors.white,
              ),
              child: Text(
                "CREATE NEW ACCOUNT",
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  fontSize: 12,
                  color: const Color(0xFF785A1A),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 64),
          
          // Minimal Promo Canvas
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFF9DCDC), // secondary-container
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "GUEST PERK",
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.5,
                    color: const Color(0xFF614D4D),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Free Shipping on your first order",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF614D4D),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Register today to claim your welcome gift.",
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    color: const Color(0xFF614D4D).withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoggedIn(BuildContext context, AuthProvider auth) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildProfileHero(auth),
          const SizedBox(height: 48),
          _buildStatsGrid(context, auth),
          const SizedBox(height: 48),
          _buildAccountSettings(context, auth),
        ],
      ),
    );
  }

  Widget _buildProfileHero(AuthProvider auth) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                color: const Color(0xFFEFEEE9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF785A1A).withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: const AppImage(
                  imagePath: "assets/images/content/profile.png",
                  fallbackAsset: "assets/images/user/profile_avatar.png",
                ),
              ),
            ),
            Positioned(
              bottom: -8,
              right: -8,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF785A1A),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: const Icon(Icons.edit, color: Colors.white, size: 14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          auth.userName,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 32, 
            fontWeight: FontWeight.w800, 
            letterSpacing: -1, 
            color: const Color(0xFF31332F),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          auth.userEmail.toLowerCase(), 
          style: GoogleFonts.manrope(
            color: const Color(0xFF5E605B), 
            fontWeight: FontWeight.w500, 
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildTag("GOLD MEMBER", const Color(0xFFF9DCDC), const Color(0xFF785A1A)),
            const SizedBox(width: 8),
            _buildTag("MEMBER", const Color(0xFFF5F4EF), const Color(0xFF5E605B)),
          ],
        ),
      ],
    );
  }

  Widget _buildTag(String text, Color bg, Color textCol) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: textCol),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, AuthProvider auth) {
    final uid = auth.firebaseUid ?? '';
    final wishlist = Provider.of<WishlistProvider>(context);
    return Column(
      children: [
        StreamBuilder<QuerySnapshot>(
          stream: uid.isNotEmpty
              ? FirebaseFirestore.instance
                  .collection('orders')
                  .where('userId', isEqualTo: uid)
                  .snapshots()
              : const Stream.empty(),
          builder: (ctx, snap) {
            final count = snap.data?.docs.length ?? 0;
            return _buildStatCard(count.toString(), 'Total Orders', onTap: () => Navigator.pushNamed(ctx, '/orders'));
          },
        ),
        const SizedBox(height: 12),
        _buildStatCard(wishlist.count.toString(), 'Wishlist Items'),
        const SizedBox(height: 12),
        _buildStatCard('2.4k', 'Reward Points'),
      ],
    );
  }

  Widget _buildStatCard(String value, String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: const Color(0xFF31332F).withValues(alpha: 0.04), blurRadius: 24, offset: const Offset(0, 8)),
            BoxShadow(color: const Color(0xFFB2B2AD).withValues(alpha: 0.1), blurRadius: 1, offset: const Offset(0, 0)),
          ],
        ),
        child: Column(
            children: [
              Text(
                value, 
                style: GoogleFonts.plusJakartaSans(fontSize: 28, fontWeight: FontWeight.w800, color: const Color(0xFF785A1A)),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label.toUpperCase(), 
                    style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Color(0xFF5E605B)),
                  ),
                  if (onTap != null) ...[  
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, size: 12, color: Color(0xFF5E605B)),
                  ],
                ],
              ),
            ],
          ),
      ),
    );
  }

  Widget _buildAccountSettings(BuildContext context, AuthProvider auth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "ACCOUNT SETTINGS", 
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2.5, color: Color(0xFF785A1A)),
        ),
        const SizedBox(height: 24),
        _buildMenuItem(Icons.receipt_long_outlined, "My Orders", onTap: () => Navigator.pushNamed(context, '/orders')),
        _buildMenuItem(Icons.location_on_outlined, "Shipping Addresses", onTap: () => Navigator.pushNamed(context, '/addresses')),
        _buildMenuItem(Icons.credit_card_outlined, "Payment Methods", onTap: () => Navigator.pushNamed(context, '/payment-methods')),
        _buildMenuItem(Icons.notifications_none_outlined, "Notifications", onTap: () => Navigator.pushNamed(context, '/notifications')),

        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => auth.logout(),
            icon: const Icon(Icons.logout, size: 16),
            label: const Text("LOGOUT"),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 20),
              side: const BorderSide(color: Color(0x33A73B21)),
              foregroundColor: const Color(0xFFA73B21),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white, 
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFB2B2AD).withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: const Color(0xFF5E605B)),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title, 
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF31332F)),
                ),
              ),
              const Icon(Icons.chevron_right, size: 18, color: Color(0xFFB2B2AD)),
            ],
          ),
        ),
      ),
    );
  }
}
