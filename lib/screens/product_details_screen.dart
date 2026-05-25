import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import 'package:sahama_fashion/data/product_data.dart';
import 'package:sahama_fashion/models/product.dart';
import 'package:sahama_fashion/providers/cart_provider.dart';
import 'package:sahama_fashion/providers/wishlist_provider.dart';
import 'package:sahama_fashion/utils/ui_utils.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProductDetailsScreen extends StatefulWidget {
  final int productId;
  const ProductDetailsScreen({super.key, required this.productId});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int selectedSizeIndex = 1; // Default to 'S'
  int selectedColorIndex = 0;
  int activeImageIndex = 0;
  final NumberFormat _currencyFormat = NumberFormat("#,###");

  @override
  Widget build(BuildContext context) {
    // Find the product by ID from either products or homeProducts
    final Product? product = [...products, ...homeProducts].where((p) => p.id == widget.productId).firstOrNull;

    if (product == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Color(0xFF785A1A)),
              const SizedBox(height: 16),
              Text("Product not found", style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text("ID: ${widget.productId}", style: GoogleFonts.manrope(color: Colors.grey)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Go Back"),
              ),
            ],
          ),
        ),
      );
    }

    final List<String> displayImages = product.galleryImages ?? [product.image];
    final List<String> sizes = ["XS", "S", "M", "L", "XL"];
    final List<Color> colors = [const Color(0xFFF5F5DC), const Color(0xFF1A1A1A), const Color(0xFFE6E6FA)];
    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F5),
      body: CustomScrollView(
        slivers: [
          // TopAppBar
          SliverAppBar(
            floating: true,
            pinned: true,
            backgroundColor: const Color(0xFFFBF9F5).withValues(alpha: 0.7),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Color(0xFF785A1A)),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'SAHAMA FASHION',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                letterSpacing: -0.4,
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
            flexibleSpace: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Breadcrumbs
                  Row(
                    children: [
                      _breadcrumbItem("Apparel"),
                      const Icon(Icons.chevron_right, size: 14, color: Color(0xFF7A7B76)),
                      _breadcrumbItem(product.category),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Image Gallery Section
                  Column(
                    children: [
                      // Main Image
                      Stack(
                        children: [
                          AspectRatio(
                            aspectRatio: 3 / 4,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: const Color(0xFFEFEEE9),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(
                                displayImages[activeImageIndex],
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Icon(Icons.image, color: Colors.grey),
                              ),
                            ),
                          ),
                          if (product.isLimited)
                            Positioned(
                              top: 16,
                              left: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  "LIMITED EDITION",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                    color: const Color(0xFF785A1A),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Thumbnails
                      if (displayImages.length > 1)
                        SizedBox(
                          height: 100,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: displayImages.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: GestureDetector(
                                  onTap: () => setState(() => activeImageIndex = index),
                                  child: Container(
                                    width: 80,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: activeImageIndex == index ? const Color(0xFF785A1A) : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Image.asset(
                                      displayImages[index],
                                      fit: BoxFit.cover,
                                      cacheWidth: 160,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 48),

                  // Product Title & Price
                  Text(
                    product.name,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                      color: const Color(0xFF31332F),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        "Rs. ${_currencyFormat.format(product.price)}",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 24,
                          fontWeight: FontWeight.w300,
                          color: const Color(0xFF785A1A),
                        ),
                      ),
                      if (product.originalPrice != null) ...[
                        const SizedBox(width: 16),
                        Text(
                          "Rs. ${_currencyFormat.format(product.originalPrice!)}",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w300,
                            decoration: TextDecoration.lineThrough,
                            color: const Color(0xFFB2B2AD),
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 32),
                  Text(
                    product.description ?? "Designed for the modern woman who values comfort without compromising on elegance. Crafted from premium materials with attention to every detail.",
                    style: GoogleFonts.manrope(
                      fontSize: 15,
                      height: 1.6,
                      fontWeight: FontWeight.w300,
                      color: const Color(0xFF5E605B),
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Size Selection
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "SELECT SIZE",
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2.0,
                          color: const Color(0xFF31332F),
                        ),
                      ),
                      Text(
                        "SIZE GUIDE",
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                          color: const Color(0xFF785A1A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: List.generate(sizes.length, (index) {
                      bool isSelected = selectedSizeIndex == index;
                      bool isDisabled = index == 4; // XL disabled per design
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Opacity(
                          opacity: isDisabled ? 0.4 : 1.0,
                          child: GestureDetector(
                            onTap: isDisabled ? null : () => setState(() => selectedSizeIndex = index),
                            child: Container(
                              width: 54,
                              height: 54,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFF9DCDC) : Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF785A1A) : const Color(0xFFB2B2AD).withValues(alpha: 0.15),
                                ),
                              ),
                              child: Text(
                                sizes[index],
                                style: GoogleFonts.manrope(
                                  fontSize: 13,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? const Color(0xFF785A1A) : const Color(0xFF31332F),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 48),

                  // Color Selection
                  Text(
                    "AVAILABLE COLORS",
                    style: GoogleFonts.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
                      color: const Color(0xFF31332F),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: List.generate(colors.length, (index) {
                      bool isSelected = selectedColorIndex == index;
                      return Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: GestureDetector(
                          onTap: () => setState(() => selectedColorIndex = index),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: colors[index],
                              shape: BoxShape.circle,
                              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                              border: Border.all(
                                color: isSelected ? const Color(0xFF785A1A) : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            padding: const EdgeInsets.all(2),
                            child: isSelected 
                              ? Container(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2))) 
                              : null,
                          ),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 48),

                  // Actions
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final cartProvider = Provider.of<CartProvider>(context, listen: false);
                            cartProvider.addToCart(product);
                            
                            UIUtils.showAddToCartSheet(context, product);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF785A1A),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.shopping_bag_outlined, size: 20),
                              const SizedBox(width: 12),
                              Text(
                                "ADD TO CART",
                                style: GoogleFonts.manrope(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Consumer<WishlistProvider>(
                        builder: (context, wishlist, _) {
                          final isWishlisted = wishlist.isWishlisted(product.id);
                          return Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: isWishlisted ? const Color(0xFFF9DCDC) : Colors.white,
                              border: Border.all(color: const Color(0xFFB2B2AD).withValues(alpha: 0.2)),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: IconButton(
                              icon: Icon(
                                isWishlisted ? Icons.favorite : Icons.favorite_border,
                                color: const Color(0xFF785A1A),
                              ),
                              onPressed: () {
                                final user = FirebaseAuth.instance.currentUser;
                                if (user == null) {
                                  Navigator.pushNamed(context, '/login', arguments: 0);
                                } else {
                                  wishlist.toggleWishlist(product);
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 64),

                  // Details Accordion
                  _buildAccordion("MATERIAL & CARE", "Dry clean only. 100% Silk. Iron at low temperature using a pressing cloth to maintain the garment's natural sheen."),
                  _buildAccordion("SHIPPING & RETURNS", "Free standard shipping on orders over Rs. 10,000. Easy returns within 14 days of delivery."),

                  const SizedBox(height: 80),

                  // Recommendations
                  Text(
                    "CURATED FOR YOU",
                    style: GoogleFonts.manrope(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3.0,
                      color: const Color(0xFF785A1A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Style With These",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF31332F),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildRecomItem("Gold Link Choker", "Rs. 8,900", "assets/images/recom_1.png"),
                      _buildRecomItem("Woven Evening Clutch", "Rs. 12,500", "assets/images/recom_2.png"),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildRecomItem("Pure Silk Scarf", "Rs. 4,200", "assets/images/recom_3.png"),
                      _buildRecomItem("Urban Shades", "Rs. 5,800", "assets/images/recom_4.png", isSoldOut: true),
                    ],
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _breadcrumbItem(String text) {
    return Text(
      text.toUpperCase(),
      style: GoogleFonts.manrope(
        fontSize: 10,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
        color: const Color(0xFF7A7B76),
      ),
    );
  }

  Widget _buildAccordion(String title, String content) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFB2B2AD), width: 0.2)),
      ),
      child: ExpansionTile(
        title: Text(
          title,
          style: GoogleFonts.manrope(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
            color: const Color(0xFF31332F),
          ),
        ),
        tilePadding: EdgeInsets.zero,
        iconColor: const Color(0xFF31332F),
        childrenPadding: const EdgeInsets.only(bottom: 24),
        children: [
          Text(
            content,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w300,
              height: 1.5,
              color: const Color(0xFF5E605B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecomItem(String title, String price, String image, {bool isSoldOut = false}) {
    final width = (MediaQuery.of(context).size.width - 72) / 2;
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 3 / 4,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFFEFEEE9),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Image.asset(
                    image,
                    fit: BoxFit.cover,
                    cacheWidth: 400,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.image, color: Colors.grey),
                  ),
                  if (isSoldOut)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFA73B21),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          "SOLD OUT",
                          style: GoogleFonts.manrope(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w500, color: const Color(0xFF31332F)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            price,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF785A1A).withValues(alpha: isSoldOut ? 0.5 : 1.0),
            ),
          ),
        ],
      ),
    );
  }
}
