import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/app_colors.dart';
import '../widgets/app_widgets.dart';

class EventDetailsScreen extends StatefulWidget {
  final String eventId;
  final Map<String, dynamic> eventData;
  final String imageUrl;

  const EventDetailsScreen({
    super.key,
    required this.eventId,
    required this.eventData,
    required this.imageUrl,
  });

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  final _fs = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  bool _loadingJoin = false;

  Future<void> _joinEvent() async {
    final myUid = _auth.currentUser?.uid;
    if (myUid == null) return;
    setState(() => _loadingJoin = true);
    
    await _fs.collection('events').doc(widget.eventId).update({
      'slotsFilled': FieldValue.increment(1),
      'joinedUids': FieldValue.arrayUnion([myUid]),
    });
    
    setState(() => _loadingJoin = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: StreamBuilder<DocumentSnapshot>(
        stream: _fs.collection('events').doc(widget.eventId).snapshots(),
        builder: (context, snapshot) {
          final data = (snapshot.data?.data() as Map<String, dynamic>?) ?? widget.eventData;
          final total  = (data['slotsTotal']  as num?)?.toInt() ?? 10;
          final filled = (data['slotsFilled'] as num?)?.toInt() ?? 0;
          final myUid  = _auth.currentUser?.uid ?? '';
          final joined = (data['joinedUids'] as List<dynamic>?)?.contains(myUid) ?? false;
          final full   = filled >= total;
          final pct    = total > 0 ? (filled / total).clamp(0.0, 1.0) : 0.0;
          
          return CustomScrollView(
            slivers: [
              // Hero App Bar
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: AppColors.bg,
                elevation: 0,
                iconTheme: const IconThemeData(color: Colors.white),
                actions: [
                  IconButton(icon: const Icon(Icons.search_rounded), onPressed: () {}),
                  IconButton(icon: const Icon(Icons.more_vert_rounded), onPressed: () {}),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        widget.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: AppColors.surfaceAlt,
                          child: const Icon(Icons.image_not_supported_rounded, color: AppColors.textMuted, size: 48),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.bg, AppColors.bg.withOpacity(0.2), Colors.transparent],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            stops: const [0.0, 0.4, 1.0],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 24, left: 24, right: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _Tag(label: 'URGENT', color: AppColors.primary),
                                const SizedBox(width: 8),
                                _Tag(label: 'COMMUNITY', color: AppColors.secondary),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              data['title'] ?? 'Event Title',
                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white, height: 1.1, letterSpacing: -0.5),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              data['description'] ?? 'Join the squad to revitalize the neighborhood.',
                              style: const TextStyle(fontSize: 13, color: Colors.white70, height: 1.5),
                              maxLines: 2, overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ).animate().fade(duration: 400.ms, delay: 200.ms).slideY(begin: 0.1, end: 0),
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Grid Info
                      Row(
                        children: [
                          Expanded(child: _InfoCard(icon: Icons.calendar_month_outlined, label: 'DATE', value: data['date'] ?? 'Oct 24')),
                          const SizedBox(width: 12),
                          const Expanded(child: _InfoCard(icon: Icons.access_time_rounded, label: 'TIME', value: '09:00 AM')),
                        ],
                      ).animate().fade(duration: 400.ms, delay: 100.ms).slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _InfoCard(icon: Icons.location_on_outlined, label: 'LOCATION', value: data['org'] ?? 'HQ')),
                          const SizedBox(width: 12),
                          Expanded(child: _InfoCard(icon: Icons.group_outlined, label: 'REMAINING', value: '${total - filled} Spots')),
                        ],
                      ).animate().fade(duration: 400.ms, delay: 150.ms).slideY(begin: 0.1, end: 0),

                      const SizedBox(height: 32),

                      // About
                      const Text('About the Mission', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      const SizedBox(height: 16),
                      Text(
                        data['description'] ?? 'Detailed description goes here.',
                        style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.6),
                      ).animate().fade(duration: 400.ms, delay: 200.ms),
                      
                      const SizedBox(height: 32),

                      // Requirements
                      const Text('Squad Requirements', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      const SizedBox(height: 16),
                      const _Requirement(icon: Icons.check_circle_outline, title: 'Age 16+', desc: 'Minors must be accompanied by a legal guardian.').animate().fade(duration: 400.ms, delay: 250.ms),
                      const SizedBox(height: 12),
                      const _Requirement(icon: Icons.directions_walk_rounded, title: 'Comfortable Shoes', desc: 'Expect to be on your feet for at least 4 hours.').animate().fade(duration: 400.ms, delay: 300.ms),
                      const SizedBox(height: 12),
                      const _Requirement(icon: Icons.security_rounded, title: 'Safety First', desc: 'Briefing starts exactly at 09:15 AM. Do not be late.').animate().fade(duration: 400.ms, delay: 350.ms),

                      const SizedBox(height: 32),

                      // Who's Joining & Register
                      AppCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Who\'s Joining', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                _Avatar(color: AppColors.primary),
                                _Avatar(color: AppColors.secondary, offset: -10),
                                _Avatar(color: AppColors.success, offset: -20),
                                Transform.translate(
                                  offset: const Offset(-30, 0),
                                  child: Container(
                                    width: 36, height: 36,
                                    decoration: BoxDecoration(color: AppColors.surfaceAlt, shape: BoxShape.circle, border: Border.all(color: AppColors.surface, width: 2)),
                                    alignment: Alignment.center,
                                    child: Text('+$filled', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text('$filled Volunteers registered. Join them to unlock the \'Eco-Warrior\' badge.', style: const TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.5)),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('SQUAD CAPACITY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.5)),
                                Text('${(pct * 100).toInt()}%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(value: pct, backgroundColor: AppColors.bg, color: AppColors.primary, minHeight: 6),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: (full || joined) ? null : _joinEvent,
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 0,
                                ),
                                child: Ink(
                                  decoration: BoxDecoration(
                                    gradient: (full || joined) ? null : const LinearGradient(colors: [AppColors.primary, AppColors.secondary]),
                                    color: (full || joined) ? AppColors.surfaceAlt : null,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Container(
                                    alignment: Alignment.center,
                                    child: _loadingJoin
                                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                        : Text(
                                            joined ? 'Registered' : (full ? 'Event Full' : 'Register Now'),
                                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: (full || joined) ? AppColors.textMuted : Colors.white),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: AppColors.border),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                child: const Text('Refer a Friend', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                              ),
                            ),
                          ],
                        ),
                      ).animate().fade(duration: 400.ms, delay: 400.ms).slideY(begin: 0.1, end: 0),
                      
                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color, letterSpacing: 0.5)),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(icon, color: AppColors.textMuted, size: 20),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.5)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}

class _Requirement extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  const _Requirement({required this.icon, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: AppColors.textSecondary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final Color color;
  final double offset;
  const _Avatar({required this.color, this.offset = 0});

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(offset, 0),
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.surface, width: 2),
        ),
        child: const Icon(Icons.person, color: Colors.white, size: 20),
      ),
    );
  }
}
