import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/app_colors.dart';
import '../widgets/app_widgets.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _fs   = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  bool _loggingOut = false;

  Future<void> _logout() async {
    setState(() => _loggingOut = true);
    await _auth.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _logHours(int current) async {
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Log Volunteer Hours', style: TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
        content: AppTextField(controller: ctrl, hint: 'Hours to add', icon: Icons.timer_outlined, keyboardType: TextInputType.number),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              final h = int.tryParse(ctrl.text.trim()) ?? 0;
              if (h > 0) {
                final uid = _auth.currentUser?.uid ?? '';
                final user = _auth.currentUser;
                final displayName = user?.displayName ?? user?.email?.split('@').first ?? 'Volunteer';
                await _fs.collection('leaderboard').doc(uid).set({
                  'name':  displayName,
                  'hours': FieldValue.increment(h),
                  'uid':   uid,
                }, SetOptions(merge: true));
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Add', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    final uid  = user?.uid ?? '';
    final email = user?.email ?? 'volunteer@squad.com';
    final displayName = user?.displayName ?? email.split('@').first;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: _fs.collection('leaderboard').doc(uid).snapshots(),
          builder: (ctx, snap) {
            final data  = snap.data?.data() as Map<String, dynamic>?;
            final hours = (data?['hours'] as num?)?.toInt() ?? 0;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  const Text('Profile', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.5))
                      .animate().fade(duration: 400.ms).slideY(begin: -0.15, end: 0),
                  const SizedBox(height: 2),
                  const Text('Your account & stats', style: TextStyle(fontSize: 13, color: AppColors.textSecondary))
                      .animate().fade(duration: 400.ms, delay: 60.ms),

                  const SizedBox(height: 28),

                  // Avatar + name card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.15),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 2),
                          ),
                          child: Center(
                            child: Text(
                              displayName.substring(0, 1).toUpperCase(),
                              style: const TextStyle(color: AppColors.primary, fontSize: 28, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
                        const SizedBox(height: 16),
                        Text(displayName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary))
                            .animate().fade(duration: 400.ms, delay: 120.ms),
                        const SizedBox(height: 4),
                        Text(email, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary))
                            .animate().fade(duration: 400.ms, delay: 160.ms),
                        const SizedBox(height: 24),
                        const Divider(color: AppColors.border),
                        const SizedBox(height: 20),
                        _StatRow(label: 'Volunteer Hours', value: '$hours hrs', icon: Icons.timer_outlined),
                        const SizedBox(height: 14),
                        _StatRow(label: 'Email', value: email, icon: Icons.mail_outline_rounded),
                        const SizedBox(height: 14),
                        _StatRow(label: 'Member Since', value: _joinDate(user?.metadata.creationTime), icon: Icons.calendar_today_outlined),
                      ],
                    ),
                  ).animate().fade(duration: 400.ms, delay: 120.ms).slideY(begin: 0.08, end: 0),

                  const SizedBox(height: 16),

                  // Log hours button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () => _logHours(hours),
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      label: const Text('Log Volunteer Hours', style: TextStyle(fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ).animate().fade(duration: 400.ms, delay: 200.ms),

                  const SizedBox(height: 12),

                  // Log out
                  AppButton(
                    label: 'Sign Out',
                    loading: _loggingOut,
                    color: AppColors.danger,
                    onPressed: _logout,
                  ).animate().fade(duration: 400.ms, delay: 260.ms),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _joinDate(DateTime? dt) {
    if (dt == null) return 'Unknown';
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${months[dt.month - 1]} ${dt.year}';
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatRow({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        const Spacer(),
        Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
