import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/app_colors.dart';
import '../widgets/app_widgets.dart';

class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({super.key});
  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  final _fs = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  void _showCreateSheet() {
    final titleCtrl = TextEditingController();
    final orgCtrl   = TextEditingController();
    final descCtrl  = TextEditingController();
    final slotsCtrl = TextEditingController();
    bool posting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            top: 24, left: 24, right: 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('Post New Event',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textSecondary),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                AppTextField(controller: titleCtrl, hint: 'Event title', icon: Icons.title_outlined),
                const SizedBox(height: 12),
                AppTextField(controller: orgCtrl, hint: 'Organization name', icon: Icons.business_outlined),
                const SizedBox(height: 12),
                AppTextField(controller: descCtrl, hint: 'Description', icon: Icons.notes_outlined, maxLines: 3),
                const SizedBox(height: 12),
                AppTextField(
                  controller: slotsCtrl,
                  hint: 'Total volunteer slots',
                  icon: Icons.group_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: 'Publish Event',
                  loading: posting,
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    setSheet(() => posting = true);
                    await _fs.collection('events').add({
                      'title':       titleCtrl.text.trim(),
                      'org':         orgCtrl.text.trim().isNotEmpty ? orgCtrl.text.trim() : 'Community Organizer',
                      'description': descCtrl.text.trim().isNotEmpty ? descCtrl.text.trim() : 'No description.',
                      'slotsTotal':  int.tryParse(slotsCtrl.text) ?? 10,
                      'slotsFilled': 0,
                      'joinedUids':  [],
                      'date':        'Just now',
                      'iconCode':    Icons.star_border_outlined.codePoint,
                      'createdBy':   _auth.currentUser?.uid ?? '',
                      'createdAt':   FieldValue.serverTimestamp(),
                    });
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _joinEvent(String docId, int filled, int total) async {
    if (filled >= total) return;
    final myUid = _auth.currentUser?.uid;
    if (myUid == null) return;
    
    await _fs.collection('events').doc(docId).update({
      'slotsFilled': FieldValue.increment(1),
      'joinedUids': FieldValue.arrayUnion([myUid]),
    });
  }

  @override
  Widget build(BuildContext context) {
    final myUid = _auth.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateSheet,
        backgroundColor: AppColors.accent,
        elevation: 0,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Host Event',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ).animate().scale(duration: 400.ms, delay: 300.ms, curve: Curves.easeOutBack),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Discover', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.5)),
                        SizedBox(height: 2),
                        Text('Find events near you', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20),
                  ),
                ],
              ),
            ).animate().fade(duration: 400.ms).slideY(begin: -0.15, end: 0),

            const SizedBox(height: 20),

            // Events stream from Firestore
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _fs.collection('events').orderBy('createdAt', descending: true).snapshots(),
                builder: (ctx, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.accent, strokeWidth: 2));
                  }
                  if (snap.hasError) {
                    return const Center(child: Text('Error loading events', style: TextStyle(color: AppColors.textSecondary)));
                  }
                  final docs = snap.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.event_outlined, size: 48, color: AppColors.textMuted),
                          const SizedBox(height: 16),
                          const Text('No events yet', style: TextStyle(color: AppColors.textSecondary, fontSize: 16, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 8),
                          const Text('Be the first to host one!', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                        ],
                      ).animate().fade(duration: 500.ms),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                    itemCount: docs.length,
                    itemBuilder: (ctx, i) {
                      final doc  = docs[i];
                      final data = doc.data() as Map<String, dynamic>;
                      final total  = (data['slotsTotal']  as num?)?.toInt() ?? 10;
                      final filled = (data['slotsFilled'] as num?)?.toInt() ?? 0;
                      final joined = (data['joinedUids'] as List<dynamic>?)?.contains(myUid) ?? false;
                      final full   = filled >= total;
                      final pct    = total > 0 ? (filled / total).clamp(0.0, 1.0) : 0.0;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: joined ? AppColors.success.withOpacity(0.15) : AppColors.accentDim,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      IconData(data['iconCode'] ?? Icons.event.codePoint, fontFamily: 'MaterialIcons'),
                                      color: joined ? AppColors.success : AppColors.accent, size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(data['title'] ?? 'Event',
                                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.textPrimary)),
                                        const SizedBox(height: 3),
                                        Text('${data['org'] ?? ''} · ${data['date'] ?? ''}',
                                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  if (joined)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.success.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text('Registered', style: TextStyle(color: AppColors.success, fontSize: 11, fontWeight: FontWeight.w600)),
                                    )
                                  else if (full)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.danger.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text('Full', style: TextStyle(color: AppColors.danger, fontSize: 11, fontWeight: FontWeight.w600)),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(data['description'] ?? '',
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.55)),
                              const SizedBox(height: 18),
                              // Slot progress
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('$filled / $total volunteers',
                                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
                                  Text('${(pct * 100).toInt()}%',
                                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: pct,
                                  backgroundColor: AppColors.surfaceAlt,
                                  color: joined ? AppColors.success : (full ? AppColors.danger : AppColors.accent),
                                  minHeight: 4,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                height: 40,
                                child: ElevatedButton(
                                  onPressed: (full || joined) ? null : () => _joinEvent(doc.id, filled, total),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.accent,
                                    disabledBackgroundColor: joined ? AppColors.success.withOpacity(0.2) : AppColors.surfaceAlt,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: Text(
                                    joined ? 'Registered' : (full ? 'Event Full' : 'Join Event'),
                                    style: TextStyle(
                                      color: joined ? AppColors.success : (full ? AppColors.textMuted : Colors.white),
                                      fontWeight: FontWeight.w600, fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fade(duration: 350.ms, delay: (60 * i).ms).slideY(begin: 0.08, end: 0);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
