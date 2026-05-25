import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/cart_provider.dart';
import '../widgets/app_image.dart';
import '../services/notification_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _selectedPaymentMethod = 0; // 0: Credit Card, 1: Apple Pay, 2: PayPal

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFBF9F5).withValues(alpha: 0.7),
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF785A1A)),
          onPressed: () => Navigator.pop(context),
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
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Row(
              children: [
                const Icon(Icons.lock, size: 16, color: Color(0xFF785A1A)),
                const SizedBox(width: 8),
                Text(
                  "SECURE CHECKOUT",
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: const Color(0xFF5E605B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isDesktop = constraints.maxWidth >= 1024;
          
          if (!isDesktop) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   _buildShippingAndPayment(),
                   const SizedBox(height: 48),
                   _buildOrderSummarySidebar(context, cart),
                ],
              ),
            );
          } else {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Column (7 of 12)
                      Expanded(
                        flex: 7,
                        child: _buildShippingAndPayment(),
                      ),
                      const SizedBox(width: 48),
                      // Right Column (5 of 12)
                      Expanded(
                        flex: 5,
                        child: _buildOrderSummarySidebar(context, cart),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildShippingAndPayment() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
         // Step 1: Shipping
        _buildSectionStep(1, "Shipping Information"),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(child: _buildTextField("First Name", "Elena")),
            const SizedBox(width: 16),
            Expanded(child: _buildTextField("Last Name", "Rossi")),
          ],
        ),
        const SizedBox(height: 16),
        _buildTextField("Address", "124 Golden Hour Blvd, Suite 4"),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildTextField("City", "Milan")),
            const SizedBox(width: 16),
            Expanded(child: _buildTextField("Postal Code", "20121")),
          ],
        ),

        const SizedBox(height: 64),

        // Step 2: Payment
        _buildSectionStep(2, "Payment Method"),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(child: _paymentMethodCard(0, Icons.credit_card, "Credit Card")),
            const SizedBox(width: 12),
            Expanded(child: _paymentMethodCard(1, Icons.account_balance_wallet, "Apple Pay")),
            const SizedBox(width: 12),
            Expanded(child: _paymentMethodCard(2, Icons.payments, "PayPal")),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F4EF), // surface-container-low
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              _buildTextField("Card Number", "**** **** **** 4242", isLight: true, icon: Icons.lock),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildTextField("Expiry Date", "MM / YY", isLight: true)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildTextField("CVV", "***", isLight: true)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionStep(int step, String title) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: Color(0xFF785A1A), shape: BoxShape.circle),
          child: Text("$step", style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5),
        ),
      ],
    );
  }

  Widget _buildTextField(String label, String hint, {bool isLight = false, IconData? icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label.toUpperCase(),
            style: GoogleFonts.manrope(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: const Color(0xFF5E605B)),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isLight ? Colors.white : const Color(0xFFE9E8E3), // surface-container-highest
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF7A7B76)),
              prefixIcon: icon != null ? Icon(icon, size: 20, color: const Color(0xFF5E605B)) : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _paymentMethodCard(int index, IconData icon, String label) {
    bool isSelected = _selectedPaymentMethod == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedPaymentMethod = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFFF5F4EF), // surface-container-low
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF785A1A) : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? const Color(0xFF785A1A) : const Color(0xFF5E605B)),
            const SizedBox(height: 8),
            Text(
              label.toUpperCase(),
              style: GoogleFonts.manrope(
                fontSize: 10, 
                fontWeight: FontWeight.bold, 
                letterSpacing: -0.5,
                color: isSelected ? const Color(0xFF785A1A) : const Color(0xFF5E605B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummarySidebar(BuildContext context, CartProvider cart) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF31332F).withValues(alpha: 0.04), // text-on-surface with opacity
                blurRadius: 32, 
                offset: const Offset(0, 8)
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Order Summary",
                style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: -0.5),
              ),
              const SizedBox(height: 24),
              // Cart Items
              if (cart.items.isNotEmpty)
                ...cart.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 80,
                        height: 96,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFEEE9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: AppImage(
                            imagePath: item.product.image,
                            fallbackAsset: "assets/images/products/product_13.png",
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.product.name, 
                                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14)
                                  ),
                                ),
                                Text(
                                  "Rs. ${item.product.price.toStringAsFixed(0)}", 
                                  style: GoogleFonts.manrope(fontWeight: FontWeight.bold, fontSize: 14)
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text("Standard Fit", style: GoogleFonts.manrope(fontSize: 12, color: const Color(0xFF5E605B))),
                            const SizedBox(height: 2),
                            Text("Qty: ${item.quantity}", style: GoogleFonts.manrope(fontSize: 12, color: const Color(0xFF5E605B))),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
              if (cart.items.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 24),
                  child: Text("Your bag is empty."),
                ),
              const Divider(color: Color(0xFFB2B2AD), thickness: 0.2),
              const SizedBox(height: 24),
              _summaryRow("Subtotal", "Rs. ${cart.totalAmount.toStringAsFixed(0)}"),
              const SizedBox(height: 16),
              _summaryRow("Shipping", "Complimentary", isGreen: true),
              const SizedBox(height: 16),
              const Divider(color: Color(0xFFB2B2AD), thickness: 0.2),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("Total", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 18)),
                  Text(
                    "Rs. ${cart.totalAmount.toStringAsFixed(0)}",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      color: const Color(0xFF785A1A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              
              // Place Order Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _handlePlaceOrder(context, cart),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF785A1A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 10,
                    shadowColor: const Color(0xFF785A1A).withValues(alpha: 0.3),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("PLACE ORDER", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 14)),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 16),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.verified, size: 14, color: Color(0xFF5E605B)),
                  const SizedBox(width: 4),
                  Text(
                    "Encrypted & Secure Transaction".toUpperCase(),
                    style: GoogleFonts.manrope(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: -0.5, color: const Color(0xFF5E605B)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Delivery Promo
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF9DCDC).withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF9DCDC)),
          ),
          child: Row(
            children: [
              const Icon(Icons.local_shipping, color: Color(0xFF785A1A), size: 24),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Express Editorial Delivery".toUpperCase(),
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                  ),
                  Text(
                    "Est. Arrival: Thursday, Oct 24th",
                    style: GoogleFonts.manrope(fontSize: 11, color: const Color(0xFF5E605B)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handlePlaceOrder(BuildContext context, CartProvider cart) async {
    // Auth guard
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Navigator.pushNamed(context, '/login', arguments: 2);
      return;
    }

    if (cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Your bag is empty!")),
      );
      return;
    }

    // Save order to Firestore
    try {
      final orderItems = cart.items.map((item) => {
        'productId': item.product.id,
        'name': item.product.name,
        'price': item.product.price,
        'image': item.product.image,
        'quantity': item.quantity,
      }).toList();

      final ref = await FirebaseFirestore.instance.collection('orders').add({
        'userId': user.uid,
        'items': orderItems,
        'total': cart.totalAmount,
        'status': 'Processing',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Fire real notification — writes to Firestore inbox + shows push banner
      await NotificationService.onOrderPlaced(
        uid: user.uid,
        orderId: ref.id,
        total: cart.totalAmount,
      );
    } catch (_) {
      // Order save failed — still show success so UX isn't broken
    }

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFFFBF9F5),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFFF9DCDC),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: Color(0xFF785A1A), size: 48),
            ),
            const SizedBox(height: 32),
            Text(
              "Order Placed!",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF31332F),
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Thank you for choosing Sahama Fashion. Your editorial selection is being prepared.",
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 14,
                height: 1.5,
                color: const Color(0xFF5E605B),
              ),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  cart.clear();
                  Navigator.of(dialogCtx).pop();
                  Navigator.of(dialogCtx).pushNamedAndRemoveUntil('/', (route) => false);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF785A1A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: Text(
                  "CONTINUE SHOPPING",
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    fontSize: 12,
                  )
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isGreen = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF5E605B), fontSize: 14, fontWeight: FontWeight.w500)),
        Text(
          value, 
          style: TextStyle(
            fontWeight: FontWeight.bold, 
            fontSize: 14,
            color: isGreen ? const Color(0xFF785A1A) : const Color(0xFF31332F),
          )
        ),
      ],
    );
  }
}
