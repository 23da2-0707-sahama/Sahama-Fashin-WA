import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onIndexChanged;
  
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    this.onIndexChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 24, right: 24, bottom: 32),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            color: const Color(0xFFFBF9F5).withValues(alpha: 0.85),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  context, 
                  Icons.home_filled, 
                  "Home", 
                  currentIndex == 0, 
                  () {
                    if (onIndexChanged != null) {
                      onIndexChanged!(0);
                    } else {
                      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
                    }
                  },
                ),
                _buildNavItem(
                  context, 
                  Icons.shopping_bag_outlined, 
                  "Bag", 
                  currentIndex == 1, 
                  () {
                    if (onIndexChanged != null) {
                      onIndexChanged!(1);
                    } else {
                      Navigator.pushNamed(context, '/cart');
                    }
                  },
                ),
                _buildNavItem(
                  context, 
                  Icons.person_outline, 
                  "Profile", 
                  currentIndex == 2, 
                  () {
                    if (onIndexChanged != null) {
                      onIndexChanged!(2);
                    } else {
                      Navigator.pushNamed(context, '/profile');
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFF9DCDC) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              icon, 
              color: isActive ? const Color(0xFF785A1A) : const Color(0x9931332F), 
              size: 24,
            ),
            if (isActive) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.manrope(
                  color: const Color(0xFF785A1A),
                  fontWeight: FontWeight.w800,
                  fontSize: 10,
                  letterSpacing: 1,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
