import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/app_colors.dart';

class ImpactDashboardScreen extends StatelessWidget {
  const ImpactDashboardScreen({super.key});

  static const _badges = [
    {'title': 'First Step',  'hours': 1,   'icon': Icons.pets_outlined,          'req': 1},
    {'title': 'Committed',   'hours': 50,  'icon': Icons.timer_outlined,          'req': 50},
    {'title': 'Leader',      'hours': 100, 'icon': Icons.star_outline_rounded,    'req': 100},
    {'title': 'Hero',        'hours': 250, 'icon': Icons.rocket_launch_outlined,  'req': 250},
    {'title': 'Legend',      'hours': 500, 'icon': Icons.diamond_outlined,        'req': 500},
  ];

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('leaderboard').doc(uid).snapshots(),
          builder: (ctx, snap) {
            final data  = snap.data?.data() as Map<String, dynamic>?;
            final hours = (data?['hours'] as num?)?.toInt() ?? 0;

            // Next tier calculation
            final tiers  = [1, 50, 100, 250, 500];
            final labels = ['First Step', 'Committed', 'Leader', 'Hero', 'Legend'];
            int nextTierTarget = 500;
            String nextTierLabel = 'Legend (500h)';
            String currentTierLabel = 'Beginner';
            for (int i = 0; i < tiers.length; i++) {
              if (hours < tiers[i]) {
                nextTierTarget = tiers[i];
                nextTierLabel = '${labels[i]} (${tiers[i]}h)';
                if (i > 0) currentTierLabel = labels[i - 1];
                break;
              }
              if (i == tiers.length - 1) {
                currentTierLabel = labels[i];
                nextTierLabel = 'Max Tier Reached';
              }
            }
            final tierProgress = nextTierTarget > 0
                ? (hours / nextTierTarget).clamp(0.0, 1.0)
                : 1.0;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  const Text('Your Impact', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.5))
                      .animate().fade(duration: 400.ms).slideY(begin: -0.15, end: 0),
                  const SizedBox(height: 2),
                  const Text('Track your volunteer journey', style: TextStyle(fontSize: 13, color: AppColors.textSecondary))
                      .animate().fade(duration: 400.ms, delay: 60.ms),

                  const SizedBox(height: 24),

                  // Hours card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '$hours',
                              style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -2),
                            ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
                            const SizedBox(width: 8),
                            const Padding(
                              padding: EdgeInsets.only(bottom: 10),
                              child: Text('hours', style: TextStyle(fontSize: 18, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('Current tier: $currentTierLabel',
                            style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 20),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: tierProgress,
                            backgroundColor: AppColors.surfaceAlt,
                            color: AppColors.primary,
                            minHeight: 6,
                          ),
                        ).animate().fade(duration: 500.ms, delay: 200.ms),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(currentTierLabel, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                            Text(nextTierLabel, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fade(duration: 400.ms, delay: 120.ms).slideY(begin: 0.08, end: 0),

                  const SizedBox(height: 32),

                  // Badges
                  const Text('Milestones', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary))
                      .animate().fade(duration: 400.ms, delay: 200.ms),
                  const SizedBox(height: 16),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: _badges.length,
                    itemBuilder: (ctx, i) {
                      final badge   = _badges[i];
                      final req     = badge['req'] as int;
                      final unlocked = hours >= req;
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: unlocked ? AppColors.primary.withOpacity(0.15) : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: unlocked ? AppColors.primary.withOpacity(0.35) : AppColors.border,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(badge['icon'] as IconData,
                              size: 30,
                              color: unlocked ? AppColors.primary : AppColors.textMuted,
                            ),
                            const SizedBox(height: 10),
                            Text(badge['title'] as String,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600,
                                color: unlocked ? AppColors.textPrimary : AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('${badge['hours']}h',
                              style: TextStyle(fontSize: 11, color: unlocked ? AppColors.primary : AppColors.textMuted),
                            ),
                          ],
                        ),
                      ).animate().scale(duration: 350.ms, delay: (80 * i).ms, curve: Curves.easeOutBack);
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
