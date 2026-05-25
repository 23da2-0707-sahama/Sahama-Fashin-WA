import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    if (!auth.isLoggedIn) {
      return Scaffold(
        backgroundColor: const Color(0xFFFBF9F5),
        appBar: _appBar(context),
        body: Center(
          child: Text(
            'Please login to view your orders.',
            style: GoogleFonts.manrope(color: const Color(0xFF5E605B)),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F5),
      appBar: _appBar(context),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: auth.firebaseUid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Could not load orders.\nPlease try again later.',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(color: const Color(0xFF5E605B)),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF785A1A)));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState(context);
          }

          // Sort client-side by createdAt descending (newest first)
          final orders = snapshot.data!.docs.toList()
            ..sort((a, b) {
              final aTime = (a.data() as Map)['createdAt'] as Timestamp?;
              final bTime = (b.data() as Map)['createdAt'] as Timestamp?;
              if (aTime == null) return 1;
              if (bTime == null) return -1;
              return bTime.compareTo(aTime);
            });

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final data = orders[index].data() as Map<String, dynamic>;
              return _buildOrderCard(context, data, orders[index].id);
            },
          );
        },
      ),
    );
  }

  AppBar _appBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFFBF9F5),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF785A1A)),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'ORDER HISTORY',
        style: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w800,
          fontSize: 16,
          letterSpacing: -0.5,
          color: const Color(0xFF785A1A),
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: const Color(0xFFEFEEE9),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.receipt_long_outlined, size: 40, color: Color(0xFF785A1A)),
            ),
            const SizedBox(height: 32),
            Text(
              'No Orders Yet',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF31332F),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Your order history will appear here once you place your first order.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(fontSize: 14, color: const Color(0xFF5E605B), height: 1.6),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF785A1A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'SHOP NOW',
                style: GoogleFonts.manrope(fontWeight: FontWeight.bold, letterSpacing: 2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Map<String, dynamic> data, String orderId) {
    final items = (data['items'] as List<dynamic>?) ?? [];
    final total = (data['total'] as num?)?.toDouble() ?? 0;
    final status = (data['status'] as String?) ?? 'Processing';
    final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
    final dateStr = createdAt != null
        ? DateFormat('MMM d, yyyy').format(createdAt)
        : 'Recently';

    final statusColor = _statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF31332F).withValues(alpha: 0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ORDER',
                    style: GoogleFonts.manrope(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      color: const Color(0xFF5E605B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '#${orderId.substring(0, 8).toUpperCase()}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF31332F),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: Color(0x0D31332F)),
          const SizedBox(height: 16),

          // Items summary
          ...items.take(2).map((item) {
            final itemMap = item as Map<String, dynamic>;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFEEE9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.shopping_bag_outlined, size: 18, color: Color(0xFF785A1A)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      itemMap['name'] as String? ?? 'Product',
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF31332F),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    'x${itemMap['quantity'] ?? 1}',
                    style: GoogleFonts.manrope(fontSize: 12, color: const Color(0xFF5E605B)),
                  ),
                ],
              ),
            );
          }),

          if (items.length > 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '+${items.length - 2} more items',
                style: GoogleFonts.manrope(fontSize: 12, color: const Color(0xFF5E605B)),
              ),
            ),

          const SizedBox(height: 16),
          const Divider(color: Color(0x0D31332F)),
          const SizedBox(height: 16),

          // Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateStr,
                style: GoogleFonts.manrope(fontSize: 12, color: const Color(0xFF5E605B)),
              ),
              Text(
                'Rs. ${NumberFormat('#,###').format(total)}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF785A1A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return const Color(0xFF2E7D32);
      case 'shipped':
        return const Color(0xFF1565C0);
      case 'processing':
      default:
        return const Color(0xFF785A1A);
    }
  }
}
