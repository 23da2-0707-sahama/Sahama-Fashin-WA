import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import 'package:sahama_fashion/providers/auth_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F5),
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              color: const Color(0xFFFBF9F5).withValues(alpha: 0.7),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu, color: Color(0xFF785A1A)),
                        onPressed: () {},
                      ),
                      Text(
                        "SAHAMA FASHION",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.4,
                          color: const Color(0xFF785A1A),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.search, color: Color(0xFF785A1A)),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top padding for AppBar
            SizedBox(height: MediaQuery.of(context).padding.top + 64),
            
            // Auth Bar
            if (!authProvider.isLoggedIn)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/login'),
                      child: Text(
                        "Login",
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF5E605B),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        "|",
                        style: TextStyle(
                          color: const Color(0xFFB2B2AD).withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/register'),
                      child: Text(
                        "Register",
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF5E605B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Hero Promotion
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: AspectRatio(
                aspectRatio: size.width > 600 ? 21 / 9 : 4 / 5,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFFEFEEE9),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Image with grayscale and brightness adjustment
                      ColorFiltered(
                        colorFilter: const ColorFilter.matrix([
                          // 20% Grayscale matrix approximate
                          0.8, 0.1, 0.1, 0, 0,
                          0.1, 0.8, 0.1, 0, 0,
                          0.1, 0.1, 0.8, 0, 0,
                          0,   0,   0,   1, 0,
                        ]),
                        child: Image.asset(
                          "assets/images/home_hero.png",
                          fit: BoxFit.cover,
                        ),
                      ),
                      // Gradient Overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              const Color(0xFF0E0E0D).withValues(alpha: 0.4),
                            ],
                          ),
                        ),
                      ),
                      // Content
                      Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "SUMMER COLLECTION 2024",
                              style: GoogleFonts.manrope(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 3.0,
                                color: const Color(0xFFFFF8F1),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Ethereal Silk &\nTonal Layers",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 36, // 4xl
                                fontWeight: FontWeight.w800, // extrabold
                                height: 1.1,
                                letterSpacing: -1.0,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF785A1A),
                                foregroundColor: const Color(0xFFFFF8F1),
                                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                "EXPLORE NOW",
                                style: GoogleFonts.manrope(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Categories
            const SizedBox(height: 48),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "The Edit",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                      color: const Color(0xFF31332F),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/listing'),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: const Color(0xFF785A1A).withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                      ),
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        "VIEW ALL",
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: const Color(0xFF785A1A),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildCategoryItem("Dresses", "assets/images/cat_dresses.png"),
                  _buildCategoryItem("Tops", "assets/images/cat_tops.png"),
                  _buildCategoryItem("Skirts", "assets/images/cat_skirts.png"),
                  _buildCategoryItem("Shoes", "assets/images/cat_shoes.png"),
                  _buildCategoryItem("Accessories", "assets/images/cat_accessories.png"),
                ],
              ),
            ),

            // Curated Arrivals
            const SizedBox(height: 80),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                "Curated Arrivals",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 30, // 3xl
                  fontWeight: FontWeight.w800, // extrabold
                  letterSpacing: -1.0,
                  color: const Color(0xFF31332F),
                ),
              ),
            ),
            const SizedBox(height: 48),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Asymmetric grid layout
                  return Wrap(
                    spacing: 24,
                    runSpacing: 48,
                    children: [
                      _buildProductCard(context, 101, "Tailored Wool Coat", "Rs. 18,500", "assets/images/prod_1.png", constraints.maxWidth, false),
                      _buildProductCard(context, 102, "Classic Oxford Shirt", "Rs. 6,800", "assets/images/prod_2.png", constraints.maxWidth, true),
                      _buildProductCard(context, 103, "Structured Leather Bag", "Rs. 24,000", "assets/images/prod_3.png", constraints.maxWidth, false),
                      _buildProductCard(context, 104, "Silk Slip Dress", "Rs. 12,500", "assets/images/prod_4.png", constraints.maxWidth, true),
                      _buildProductCard(context, 105, "Straight Cut Denim", "Rs. 8,200", "assets/images/prod_5.png", constraints.maxWidth, false),
                      _buildProductCard(context, 106, "Cashmere Blend Knit", "Rs. 9,500", "assets/images/prod_6.png", constraints.maxWidth, true),
                      _buildProductCard(context, 107, "Floral Garden Dress", "Rs. 14,200", "assets/images/prod_7.png", constraints.maxWidth, false),
                      _buildProductCard(context, 108, "Nappa Leather Sneakers", "Rs. 11,000", "assets/images/prod_8.png", constraints.maxWidth, true),
                      _buildProductCard(context, 109, "Wide Leg Trousers", "Rs. 7,900", "assets/images/prod_9.png", constraints.maxWidth, false),
                      _buildProductCard(context, 110, "Signature Blazer", "Rs. 16,500", "assets/images/prod_10.png", constraints.maxWidth, true),
                    ],
                  );
                },
              ),
            ),

            // Newsletter
            const SizedBox(height: 128),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF9DCDC), // secondary-container
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(48),
                child: Column(
                  children: [
                    Text(
                      "Join the Inner Circle",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 30, // 3xl
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.0,
                        color: const Color(0xFF31332F),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Be the first to experience new collections and exclusive editorial content.",
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        color: const Color(0xFF614D4D).withValues(alpha: 0.8),
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    Column(
                      children: [
                        TextField(
                          decoration: InputDecoration(
                            hintText: "Your email address",
                            hintStyle: GoogleFonts.manrope(color: const Color(0xFF9E9D99)),
                            filled: true,
                            fillColor: const Color(0xFFFFFFFF),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF785A1A),
                              foregroundColor: const Color(0xFFFFF8F1),
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              "SUBSCRIBE",
                              style: GoogleFonts.manrope(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 120), // Bottom padding for nav bar
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(String title, String imagePath) {
    return Padding(
      padding: const EdgeInsets.only(right: 24),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Color(0xFFE3E3DC),
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                cacheWidth: 160,
                errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title.toUpperCase(),
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
              color: const Color(0xFF5E605B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, int id, String title, String price, String imagePath, double maxWidth, bool isOffset) {
    // Calculate width for 2 columns with 24px spacing
    final cardWidth = (maxWidth - 24) / 2;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/product', arguments: id),
      child: Container(
        width: cardWidth,
        margin: EdgeInsets.only(top: isOffset ? 48 : 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 3 / 4,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: const Color(0xFFF5F4EF),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      imagePath,
                      fit: BoxFit.cover,
                      cacheWidth: 500,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.image, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title.toUpperCase(),
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.2,
                color: const Color(0xFF5E605B),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              price,
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF785A1A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
