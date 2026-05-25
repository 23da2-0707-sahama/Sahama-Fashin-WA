import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Notification preferences (persisted to Firestore)
  bool _orderUpdates = true;
  bool _promotions = true;
  bool _newArrivals = false;
  bool _priceDrops = true;
  bool _isSaving = false;
  String? _uid;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    _uid = auth.firebaseUid;
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    if (_uid == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_uid)
          .get();
      final prefs = doc.data()?['notificationPrefs'] as Map<String, dynamic>?;
      if (prefs != null && mounted) {
        setState(() {
          _orderUpdates = prefs['orderUpdates'] as bool? ?? true;
          _promotions = prefs['promotions'] as bool? ?? true;
          _newArrivals = prefs['newArrivals'] as bool? ?? false;
          _priceDrops = prefs['priceDrops'] as bool? ?? true;
        });
      }
    } catch (_) {}
  }

  Future<void> _savePrefs() async {
    if (_uid == null) return;
    setState(() => _isSaving = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(_uid).set({
        'notificationPrefs': {
          'orderUpdates': _orderUpdates,
          'promotions': _promotions,
          'newArrivals': _newArrivals,
          'priceDrops': _priceDrops,
        },
      }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Notification preferences saved.',
              style: GoogleFonts.manrope(color: Colors.white),
            ),
            backgroundColor: const Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } catch (_) {}
    if (mounted) setState(() => _isSaving = false);
  }

  Future<void> _markRead(String docId) async {
    if (_uid == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('notifications')
        .doc(docId)
        .update({'isRead': true});
  }

  Future<void> _markAllRead(List<QueryDocumentSnapshot> docs) async {
    if (_uid == null) return;
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in docs) {
      if (!(doc.data() as Map<String, dynamic>)['isRead']) {
        batch.update(doc.reference, {'isRead': true});
      }
    }
    await batch.commit();
  }

  Future<void> _deleteNotification(String docId) async {
    if (_uid == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .collection('notifications')
        .doc(docId)
        .delete();
  }

  String _timeAgo(Timestamp? ts) {
    if (ts == null) return 'Just now';
    final now = DateTime.now();
    final dt = ts.toDate();
    final diff = now.difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    if (_uid == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFFBF9F5),
        appBar: _appBar(context, 0, []),
        body: Center(
          child: Text(
            'Please login to see notifications.',
            style: GoogleFonts.manrope(color: const Color(0xFF5E605B)),
          ),
        ),
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(_uid)
          .collection('notifications')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final unread = docs.where(
          (d) => !((d.data() as Map<String, dynamic>)['isRead'] as bool? ?? false),
        ).length;

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            backgroundColor: const Color(0xFFFBF9F5),
            appBar: _appBar(context, unread, docs),
            body: TabBarView(
              children: [
                _buildInbox(snapshot, docs, unread),
                _buildSettings(),
              ],
            ),
          ),
        );
      },
    );
  }

  AppBar _appBar(BuildContext context, int unread, List<QueryDocumentSnapshot> docs) {
    return AppBar(
      backgroundColor: const Color(0xFFFBF9F5),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF785A1A)),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'NOTIFICATIONS',
        style: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w800,
          fontSize: 16,
          letterSpacing: -0.5,
          color: const Color(0xFF785A1A),
        ),
      ),
      centerTitle: true,
      actions: [
        if (unread > 0)
          TextButton(
            onPressed: () => _markAllRead(docs),
            child: Text(
              'Mark all read',
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF785A1A),
              ),
            ),
          ),
      ],
      bottom: TabBar(
        labelColor: const Color(0xFF785A1A),
        unselectedLabelColor: const Color(0xFF5E605B),
        indicatorColor: const Color(0xFF785A1A),
        indicatorWeight: 2,
        labelStyle: GoogleFonts.manrope(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('INBOX'),
                if (unread > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF785A1A),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$unread',
                      style: GoogleFonts.manrope(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Tab(text: 'SETTINGS'),
        ],
      ),
    );
  }

  Widget _buildInbox(
    AsyncSnapshot<QuerySnapshot> snapshot,
    List<QueryDocumentSnapshot> docs,
    int unread,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting && docs.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF785A1A)),
      );
    }

    if (snapshot.hasError) {
      return Center(
        child: Text(
          'Could not load notifications.',
          style: GoogleFonts.manrope(color: const Color(0xFF5E605B)),
        ),
      );
    }

    if (docs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.notifications_none_outlined, size: 64, color: Color(0xFFB2B2AD)),
            const SizedBox(height: 16),
            Text(
              'No notifications yet',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF31332F),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Place an order to receive updates here.',
              style: GoogleFonts.manrope(fontSize: 13, color: const Color(0xFF5E605B)),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final doc = docs[index];
        final data = doc.data() as Map<String, dynamic>;
        final isRead = data['isRead'] as bool? ?? false;
        final type = data['type'] as String? ?? 'general';
        final title = data['title'] as String? ?? 'Notification';
        final body = data['body'] as String? ?? '';
        final ts = data['createdAt'] as Timestamp?;

        return Dismissible(
          key: Key(doc.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFA73B21),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          onDismissed: (_) => _deleteNotification(doc.id),
          child: GestureDetector(
            onTap: () => !isRead ? _markRead(doc.id) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isRead ? const Color(0xFFFBF9F5) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: isRead
                    ? Border.all(color: const Color(0xFFB2B2AD).withValues(alpha: 0.1))
                    : Border.all(color: const Color(0xFF785A1A).withValues(alpha: 0.15)),
                boxShadow: isRead
                    ? null
                    : [
                        BoxShadow(
                          color: const Color(0xFF31332F).withValues(alpha: 0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon badge
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: NotificationService.bgForType(type),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      NotificationService.iconForType(type),
                      size: 20,
                      color: NotificationService.colorForType(type),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: isRead ? FontWeight.w600 : FontWeight.w700,
                                  color: const Color(0xFF31332F),
                                ),
                              ),
                            ),
                            if (!isRead)
                              Container(
                                width: 7,
                                height: 7,
                                margin: const EdgeInsets.only(left: 6, top: 2),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF785A1A),
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          body,
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            color: const Color(0xFF5E605B),
                            height: 1.5,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _timeAgo(ts),
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            color: const Color(0xFFB2B2AD),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSettings() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'PUSH NOTIFICATIONS',
          style: GoogleFonts.manrope(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: const Color(0xFF785A1A),
          ),
        ),
        const SizedBox(height: 16),
        _buildToggle(
          icon: Icons.receipt_long_outlined,
          title: 'Order Updates',
          subtitle: 'Shipping, delivery and order status changes',
          value: _orderUpdates,
          onChanged: (v) => setState(() => _orderUpdates = v),
        ),
        _buildToggle(
          icon: Icons.local_offer_outlined,
          title: 'Promotions & Offers',
          subtitle: 'Flash sales, discount codes and special events',
          value: _promotions,
          onChanged: (v) => setState(() => _promotions = v),
        ),
        _buildToggle(
          icon: Icons.star_border_outlined,
          title: 'New Arrivals',
          subtitle: 'Be first to know when new collections drop',
          value: _newArrivals,
          onChanged: (v) => setState(() => _newArrivals = v),
        ),
        _buildToggle(
          icon: Icons.trending_down_outlined,
          title: 'Price Drops',
          subtitle: 'Get notified when your saved items go on sale',
          value: _priceDrops,
          onChanged: (v) => setState(() => _priceDrops = v),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _savePrefs,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF785A1A),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              disabledBackgroundColor: const Color(0xFFB2B2AD),
            ),
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Text(
                    'SAVE PREFERENCES',
                    style: GoogleFonts.manrope(fontWeight: FontWeight.bold, letterSpacing: 2),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildToggle({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB2B2AD).withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFEFEEE9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF785A1A)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF31332F),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    color: const Color(0xFF5E605B),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: const Color(0xFF785A1A),
            activeTrackColor: const Color(0xFFF9DCDC),
          ),
        ],
      ),
    );
  }
}
