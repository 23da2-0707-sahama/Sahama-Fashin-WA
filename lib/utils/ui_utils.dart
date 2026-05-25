import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/product.dart';

class UIUtils {
  static void showAddToCartSheet(BuildContext context, Product product) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: 480,
        decoration: const BoxDecoration(
          color: Color(0xFFFBF9F5),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFB2B2AD).withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFF9DCDC),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF785A1A).withValues(alpha: 0.1)),
              ),
              child: const Icon(
                Icons.check_circle_outline,
                color: Color(0xFF785A1A),
                size: 48,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "ADDED TO CART",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
                color: const Color(0xFF31332F),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.name,
              style: GoogleFonts.manrope(
                fontSize: 14,
                color: const Color(0xFF5E605B),
                letterSpacing: 1,
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF785A1A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        "CONTINUE SHOPPING",
                        style: GoogleFonts.manrope(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
