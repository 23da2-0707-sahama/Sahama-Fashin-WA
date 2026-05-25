import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/auth_provider.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  void _showAddAddressSheet(String uid) {
    final labelCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final postalCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
          decoration: const BoxDecoration(
            color: Color(0xFFFBF9F5),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ADD ADDRESS', style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w800, color: const Color(0xFF31332F))),
              const SizedBox(height: 24),
              _sheetField('Label (e.g. Home)', labelCtrl),
              const SizedBox(height: 16),
              _sheetField('Street Address', addressCtrl),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: _sheetField('City', cityCtrl)),
                const SizedBox(width: 12),
                Expanded(child: _sheetField('Postal Code', postalCtrl)),
              ]),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (addressCtrl.text.isEmpty) return;
                    await FirebaseFirestore.instance
                        .collection('users').doc(uid).collection('addresses')
                        .add({
                      'label': labelCtrl.text.trim().isEmpty ? 'Home' : labelCtrl.text.trim(),
                      'address': addressCtrl.text.trim(),
                      'city': cityCtrl.text.trim(),
                      'postal': postalCtrl.text.trim(),
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF785A1A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('SAVE ADDRESS', style: GoogleFonts.manrope(fontWeight: FontWeight.bold, letterSpacing: 2)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetField(String hint, TextEditingController ctrl) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFEFEEE9), borderRadius: BorderRadius.circular(12)),
      child: TextField(
        controller: ctrl,
        style: GoogleFonts.manrope(fontSize: 14, color: const Color(0xFF31332F)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.manrope(color: const Color(0xFFB2B2AD), fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final uid = auth.firebaseUid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFBF9F5),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Color(0xFF785A1A)), onPressed: () => Navigator.pop(context)),
        title: Text('SHIPPING ADDRESSES', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: -0.5, color: const Color(0xFF785A1A))),
        centerTitle: true,
        actions: [IconButton(icon: const Icon(Icons.add, color: Color(0xFF785A1A)), onPressed: () => _showAddAddressSheet(uid))],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: uid.isNotEmpty
            ? FirebaseFirestore.instance.collection('users').doc(uid).collection('addresses').snapshots()
            : const Stream.empty(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF785A1A)));
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_off_outlined, size: 64, color: Color(0xFFB2B2AD)),
                    const SizedBox(height: 24),
                    Text('No addresses saved', style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Tap + to add a shipping address.', style: GoogleFonts.manrope(fontSize: 14, color: const Color(0xFF5E605B)), textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              return _buildAddressCard(data, docs[index].id, uid);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddAddressSheet(uid),
        backgroundColor: const Color(0xFF785A1A),
        foregroundColor: Colors.white,
        label: Text('Add Address', style: GoogleFonts.manrope(fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildAddressCard(Map<String, dynamic> data, String docId, String uid) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: const Color(0xFF31332F).withValues(alpha: 0.04), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFF9DCDC), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.location_on_outlined, color: Color(0xFF785A1A), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text((data['label'] as String? ?? 'Address').toUpperCase(), style: GoogleFonts.manrope(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: const Color(0xFF785A1A))),
                const SizedBox(height: 4),
                Text(data['address'] as String? ?? '', style: GoogleFonts.manrope(fontSize: 14, color: const Color(0xFF31332F))),
                if ((data['city'] as String?)?.isNotEmpty ?? false)
                  Text('${data['city']}  ${data['postal'] ?? ''}', style: GoogleFonts.manrope(fontSize: 13, color: const Color(0xFF5E605B))),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFB2B2AD), size: 20),
            onPressed: () => FirebaseFirestore.instance.collection('users').doc(uid).collection('addresses').doc(docId).delete(),
          ),
        ],
      ),
    );
  }
}
