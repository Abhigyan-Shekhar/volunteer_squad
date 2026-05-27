import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/app_colors.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  static const List<Map<String, dynamic>> _medals = [
    {'icon': Icons.emoji_events, 'color': Color(0xFFFFD700)},  // Gold
    {'icon': Icons.emoji_events, 'color': Color(0xFFC0C0C0)},  // Silver
    {'icon': Icons.emoji_events, 'color': Color(0xFFCD7F32)},  // Bronze
  ];

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Leaderboard', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.5)),
                  const SizedBox(height: 2),
                  const Text('Top volunteers this month', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                ],
              ),
            ).animate().fade(duration: 400.ms).slideY(begin: -0.15, end: 0),

            const SizedBox(height: 20),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('leaderboard')
                    .orderBy('hours', descending: true)
                    .snapshots(),
                builder: (ctx, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2));
                  }
                  final docs = snap.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Center(child: Text('No rankings yet.', style: TextStyle(color: AppColors.textSecondary)));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                    itemCount: docs.length,
                    itemBuilder: (ctx, i) {
                      final data = docs[i].data() as Map<String, dynamic>;
                      final isMe = docs[i].id == currentUid;
                      final hours = (data['hours'] as num?)?.toInt() ?? 0;
                      final name  = data['name'] as String? ?? 'Volunteer';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          decoration: BoxDecoration(
                            color: isMe ? AppColors.primary.withOpacity(0.15) : AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: isMe ? AppColors.primary.withOpacity(0.4) : AppColors.border),
                          ),
                          child: Row(
                            children: [
                              // Rank badge or medal
                              SizedBox(
                                width: 36,
                                child: i < 3
                                    ? Icon(_medals[i]['icon'] as IconData,
                                        color: _medals[i]['color'] as Color, size: 22)
                                    : Text('${i + 1}',
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  isMe ? '$name (you)' : name,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: isMe ? AppColors.primary : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$hours hrs',
                                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fade(duration: 350.ms, delay: (60 * i).ms).slideX(begin: 0.08, end: 0);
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
