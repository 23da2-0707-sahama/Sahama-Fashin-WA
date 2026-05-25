import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/auth_provider.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _cards = [];
  String? _uid;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    _uid = auth.firebaseUid;
    _loadCards();
  }

  Future<void> _loadCards() async {
    if (_uid == null) {
      setState(() => _isLoading = false);
      return;
    }
    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(_uid)
          .collection('payment_methods')
          .orderBy('createdAt')
          .get();

      setState(() {
        _cards = snap.docs.map((d) {
          final data = Map<String, dynamic>.from(d.data());
          data['docId'] = d.id;
          return data;
        }).toList();
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  String _detectCardType(String number) {
    final n = number.replaceAll(' ', '');
    if (n.startsWith('4')) return 'Visa';
    if (n.startsWith('5') || n.startsWith('2')) return 'Mastercard';
    if (n.startsWith('3')) return 'Amex';
    return 'Card';
  }

  IconData _cardIcon(String type) {
    switch (type) {
      case 'Visa':
        return Icons.credit_card;
      case 'Mastercard':
        return Icons.credit_card;
      case 'Amex':
        return Icons.credit_card;
      default:
        return Icons.credit_card;
    }
  }

  Future<void> _setDefault(String docId) async {
    if (_uid == null) return;
    final batch = FirebaseFirestore.instance.batch();
    final col = FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('payment_methods');

    // Un-default all
    for (final card in _cards) {
      batch.update(col.doc(card['docId'] as String), {'isDefault': false});
    }
    // Set new default
    batch.update(col.doc(docId), {'isDefault': true});
    await batch.commit();
    await _loadCards();
  }

  Future<void> _deleteCard(String docId) async {
    if (_uid == null) return;

    // If deleting the default card, set next one as default
    final isDefault = _cards.firstWhere(
      (c) => c['docId'] == docId,
      orElse: () => {},
    )['isDefault'] as bool? ?? false;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('payment_methods')
        .doc(docId)
        .delete();

    await _loadCards();

    if (isDefault && _cards.isNotEmpty) {
      await _setDefault(_cards.first['docId'] as String);
    }
  }

  void _showAddCardSheet() {
    final numberCtrl = TextEditingController();
    final expiryCtrl = TextEditingController();
    final cvvCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    String detectedType = 'Card';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetCtx).viewInsets.bottom),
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
                // Sheet header
                Row(
                  children: [
                    Text(
                      'ADD CARD',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF31332F),
                      ),
                    ),
                    const Spacer(),
                    if (detectedType != 'Card')
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9DCDC),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          detectedType.toUpperCase(),
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF785A1A),
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                // Cardholder Name
                _sheetField('Cardholder Name', nameCtrl, TextInputType.name, null),
                const SizedBox(height: 16),
                // Card Number with auto-detection
                _sheetField(
                  'Card Number (16 digits)',
                  numberCtrl,
                  TextInputType.number,
                  [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(16)],
                  onChanged: (val) {
                    setSheetState(() {
                      detectedType = _detectCardType(val);
                    });
                  },
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    child: _sheetField(
                      'MM/YY',
                      expiryCtrl,
                      TextInputType.datetime,
                      [LengthLimitingTextInputFormatter(5), _ExpiryFormatter()],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _sheetField(
                      'CVV',
                      cvvCtrl,
                      TextInputType.number,
                      [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                    ),
                  ),
                ]),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final number = numberCtrl.text.replaceAll(' ', '');
                      final name = nameCtrl.text.trim();
                      final expiry = expiryCtrl.text.trim();

                      if (name.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          _snack('Please enter the cardholder name'),
                        );
                        return;
                      }
                      if (number.length < 13) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          _snack('Please enter a valid card number'),
                        );
                        return;
                      }
                      if (expiry.length < 5) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          _snack('Please enter expiry as MM/YY'),
                        );
                        return;
                      }

                      final last4 = number.substring(number.length - 4);
                      final type = _detectCardType(number);
                      final isFirstCard = _cards.isEmpty;

                      if (_uid != null) {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(_uid)
                            .collection('payment_methods')
                            .add({
                          'type': type,
                          'last4': last4,
                          'expiry': expiry,
                          'holderName': name,
                          'isDefault': isFirstCard, // first card is auto-default
                          'createdAt': FieldValue.serverTimestamp(),
                        });
                      }

                      if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                      await _loadCards();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF785A1A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      'SAVE CARD',
                      style: GoogleFonts.manrope(fontWeight: FontWeight.bold, letterSpacing: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheetField(
    String hint,
    TextEditingController ctrl,
    TextInputType type,
    List<TextInputFormatter>? formatters, {
    ValueChanged<String>? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFEFEEE9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: type,
        inputFormatters: formatters,
        onChanged: onChanged,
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

  SnackBar _snack(String msg) => SnackBar(
        content: Text(msg, style: GoogleFonts.manrope(color: Colors.white)),
        backgroundColor: const Color(0xFFA73B21),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFBF9F5),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF785A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'PAYMENT METHODS',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            letterSpacing: -0.5,
            color: const Color(0xFF785A1A),
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF785A1A)))
          : _cards.isEmpty
              ? _buildEmpty()
              : ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(
                      'TAP A CARD TO SET AS DEFAULT',
                      style: GoogleFonts.manrope(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: const Color(0xFFB2B2AD),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._cards.map((card) => _buildCardTile(card)),
                    const SizedBox(height: 16),
                    _buildAddButton(),
                  ],
                ),
      floatingActionButton: _cards.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _showAddCardSheet,
              backgroundColor: const Color(0xFF785A1A),
              foregroundColor: Colors.white,
              label: Text('Add Card', style: GoogleFonts.manrope(fontWeight: FontWeight.bold)),
              icon: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildEmpty() {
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
              child: const Icon(Icons.credit_card_off_outlined, size: 40, color: Color(0xFF785A1A)),
            ),
            const SizedBox(height: 24),
            Text(
              'No Cards Saved',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF31332F),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Add a payment card to speed up checkout.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(fontSize: 14, color: const Color(0xFF5E605B)),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: _showAddCardSheet,
              icon: const Icon(Icons.add),
              label: Text('Add Your First Card', style: GoogleFonts.manrope(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF785A1A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return OutlinedButton.icon(
      onPressed: _showAddCardSheet,
      icon: const Icon(Icons.add, color: Color(0xFF785A1A)),
      label: Text(
        'Add New Card',
        style: GoogleFonts.manrope(fontWeight: FontWeight.bold, color: const Color(0xFF785A1A)),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 18),
        side: BorderSide(color: const Color(0xFF785A1A).withValues(alpha: 0.3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildCardTile(Map<String, dynamic> card) {
    final isDefault = card['isDefault'] as bool? ?? false;
    final docId = card['docId'] as String;
    final type = card['type'] as String? ?? 'Card';
    final last4 = card['last4'] as String? ?? '****';
    final expiry = card['expiry'] as String? ?? '--/--';
    final holderName = card['holderName'] as String? ?? '';

    return GestureDetector(
      onTap: () async {
        if (!isDefault) {
          await _setDefault(docId);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '$type •••• $last4 is now your default card.',
                  style: GoogleFonts.manrope(color: Colors.white),
                ),
                backgroundColor: const Color(0xFF2E7D32),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.all(16),
              ),
            );
          }
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: isDefault
              ? const LinearGradient(
                  colors: [Color(0xFF785A1A), Color(0xFF9E7B2A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isDefault ? null : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isDefault ? null : Border.all(color: const Color(0xFFB2B2AD).withValues(alpha: 0.15)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF31332F).withValues(alpha: isDefault ? 0.12 : 0.04),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _cardIcon(type),
                  color: isDefault ? Colors.white : const Color(0xFF785A1A),
                  size: 28,
                ),
                const Spacer(),
                if (isDefault)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'DEFAULT',
                      style: GoogleFonts.manrope(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  )
                else
                  // Tap hint for non-default
                  Text(
                    'TAP TO SET DEFAULT',
                    style: GoogleFonts.manrope(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFB2B2AD),
                      letterSpacing: 1,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              '•••• •••• •••• $last4',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
                color: isDefault ? Colors.white : const Color(0xFF31332F),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CARDHOLDER',
                      style: GoogleFonts.manrope(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        color: isDefault ? Colors.white60 : const Color(0xFFB2B2AD),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      holderName.isNotEmpty ? holderName.toUpperCase() : type,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDefault ? Colors.white : const Color(0xFF31332F),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'EXPIRES',
                      style: GoogleFonts.manrope(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        color: isDefault ? Colors.white60 : const Color(0xFFB2B2AD),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      expiry,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDefault ? Colors.white : const Color(0xFF31332F),
                      ),
                    ),
                  ],
                ),
                // Delete button
                GestureDetector(
                  onTap: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: const Color(0xFFFBF9F5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        title: Text('Remove Card?', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
                        content: Text(
                          'Remove •••• $last4 from your saved cards?',
                          style: GoogleFonts.manrope(color: const Color(0xFF5E605B)),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: Text('CANCEL', style: GoogleFonts.manrope(color: const Color(0xFF5E605B))),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: Text('REMOVE', style: GoogleFonts.manrope(color: const Color(0xFFA73B21), fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) await _deleteCard(docId);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (isDefault ? Colors.white : const Color(0xFFA73B21)).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.delete_outline,
                      size: 16,
                      color: isDefault ? Colors.white70 : const Color(0xFFA73B21),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Auto-inserts the "/" after MM
class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text.replaceAll('/', '');
    if (text.length > 2) {
      text = '${text.substring(0, 2)}/${text.substring(2)}';
    }
    return newValue.copyWith(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
