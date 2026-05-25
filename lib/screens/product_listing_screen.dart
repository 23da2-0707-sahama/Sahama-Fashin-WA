import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';

class ProductListingScreen extends StatefulWidget {
  const ProductListingScreen({super.key});

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  final List<String> categories = ['All Items', 'Dresses', 'Skirts', 'Heels', 'Jewelry', 'Denim'];
  String selectedCategory = 'All Items';

  final List<Map<String, dynamic>> products = [
    {"id": 1, "name": "Emerald Silk Wrap Dress", "price": "Rs. 12,990", "image": "assets/images/listing_1.png", "offset": 0.0},
    {"id": 2, "name": "24k Gold Layered Heirloom", "price": "Rs. 4,500", "image": "assets/images/listing_2.png", "offset": 32.0},
    {"id": 3, "name": "Nude Sculptural Heels", "price": "Rs. 8,990", "image": "assets/images/listing_3.png", "offset": 0.0},
    {"id": 4, "name": "Vintage High-Rise Straight", "price": "Rs. 6,250", "image": "assets/images/listing_4.png", "offset": 48.0},
    {"id": 5, "name": "Midnight Croc Mini Bag", "price": "Rs. 11,200", "image": "assets/images/listing_5.png", "offset": 0.0},
    {"id": 6, "name": "Pleated Ivory Midi Skirt", "price": "Rs. 5,800", "image": "assets/images/listing_6.png", "offset": 16.0},
    {"id": 7, "name": "Oversized Wool Blend Coat", "price": "Rs. 18,900", "image": "assets/images/listing_7.png", "offset": 0.0},
    {"id": 8, "name": "Crystal Raindrop Earrings", "price": "Rs. 3,450", "image": "assets/images/listing_8.png", "offset": 40.0},
    {"id": 9, "name": "Gardenia Floral Maxi", "price": "Rs. 9,800", "image": "assets/images/listing_9.png", "offset": 0.0},
    {"id": 10, "name": "Lunar White Leather Trainers", "price": "Rs. 7,500", "image": "assets/images/listing_10.png", "offset": 24.0},
    {"id": 11, "name": "Classic Horizon Timepiece", "price": "Rs. 14,200", "image": "assets/images/listing_11.png", "offset": 0.0},
    {"id": 12, "name": "Sand Tailored Blazer", "price": "Rs. 13,500", "image": "assets/images/listing_12.png", "offset": 64.0},
    {"id": 13, "name": "Aria Lace Cocktail Dress", "price": "Rs. 15,990", "image": "assets/images/listing_13.png", "offset": 0.0},
    {"id": 14, "name": "Soft Lavender Knit", "price": "Rs. 4,900", "image": "assets/images/listing_14.png", "offset": 16.0},
    {"id": 15, "name": "Evening Satin Trousers", "price": "Rs. 7,800", "image": "assets/images/listing_15.png", "offset": 0.0},
    {"id": 16, "name": "Organic Cotton Tee Duo", "price": "Rs. 3,200", "image": "assets/images/listing_16.png", "offset": 48.0},
    {"id": 17, "name": "Riviera Sun Hat", "price": "Rs. 2,800", "image": "assets/images/listing_17.png", "offset": 0.0},
    {"id": 18, "name": "Raw Indigo Selvedge Denim", "price": "Rs. 9,500", "image": "assets/images/listing_18.png", "offset": 24.0},
    {"id": 19, "name": "Luminous Glow Kit", "price": "Rs. 5,400", "image": "assets/images/listing_19.png", "offset": 0.0},
    {"id": 20, "name": "Summer Capsule Collection", "price": "Rs. 25,000", "image": "assets/images/listing_20.png", "offset": 8.0},
  ];

  @override
  Widget build(BuildContext context) {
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
              icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF785A1A), size: 20),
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

          // Controls
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3E3DC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        icon: const Icon(Icons.search, color: Color(0xFF7A7B76), size: 20),
                        hintText: "Search our collection...",
                        hintStyle: GoogleFonts.manrope(color: const Color(0xFFB2B2AD), fontSize: 14),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Filter/Sort Buttons
                  Row(
                    children: [
                      _buildControlBtn(Icons.tune, "FILTER"),
                      const SizedBox(width: 12),
                      _buildControlBtn(Icons.expand_more, "SORT", iconTrailing: true),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Categories
                  SizedBox(
                    height: 36,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        final isSelected = selectedCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => setState(() => selectedCategory = cat),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFF9DCDC) : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: isSelected ? null : Border.all(color: const Color(0xFFB2B2AD).withValues(alpha: 0.1)),
                              ),
                              child: Text(
                                cat.toUpperCase(),
                                style: GoogleFonts.manrope(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                  color: isSelected ? const Color(0xFF785A1A) : const Color(0xFF5E605B),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 48,
                crossAxisSpacing: 24,
                childAspectRatio: 0.65,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final product = products[index];
                  final int productId = product['id'];
                  return Padding(
                    padding: EdgeInsets.only(top: product['offset']),
                    child: _buildProductCard(productId, product),
                  );
                },
                childCount: products.length,
              ),
            ),
          ),

          // Footer
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 80),
              child: Column(
                children: [
                  Text(
                    "SHOWING 20 OF 142 ITEMS",
                    style: GoogleFonts.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
                      color: const Color(0xFFB2B2AD),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF785A1A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: Text(
                      "EXPLORE MORE",
                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

  Widget _buildControlBtn(IconData icon, String label, {bool iconTrailing = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFB2B2AD).withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          if (!iconTrailing) Icon(icon, size: 16, color: const Color(0xFF31332F)),
          if (!iconTrailing) const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              color: const Color(0xFF31332F),
            ),
          ),
          if (iconTrailing) const SizedBox(width: 8),
          if (iconTrailing) Icon(icon, size: 16, color: const Color(0xFF31332F)),
        ],
      ),
    );
  }

  Widget _buildProductCard(int id, Map<String, dynamic> product) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/product', arguments: id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFFEFEEE9),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                product['image'],
                fit: BoxFit.cover,
                cacheWidth: 400, // Optimize memory by downscaling
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.image, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            product['name'],
            style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w500, color: const Color(0xFF31332F)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            product['price'],
            style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF785A1A)),
          ),
        ],
      ),
    );
  }
}
