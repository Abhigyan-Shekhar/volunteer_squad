import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/app_colors.dart';

class SquadsScreen extends StatefulWidget {
  const SquadsScreen({super.key});
  @override
  State<SquadsScreen> createState() => _SquadsScreenState();
}

class _SquadsScreenState extends State<SquadsScreen> {
  final _msgCtrl      = TextEditingController();
  final _scrollCtrl   = ScrollController();
  final _fs           = FirebaseFirestore.instance;
  final _auth         = FirebaseAuth.instance;

  String _active = 'General';
  bool _sending = false;

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() { _sending = true; });
    _msgCtrl.clear();

    final user = _auth.currentUser;
    String displayName = user?.displayName ?? user?.email?.split('@').first ?? 'Volunteer';

    if (user != null) {
      final doc = await _fs.collection('users').doc(user.uid).get();
      if (doc.exists) displayName = doc.data()?['name'] ?? displayName;
    }

    await _fs
        .collection('chats')
        .doc(_active)
        .collection('messages')
        .add({
      'text':      text,
      'sender':    displayName,
      'senderUid': user?.uid ?? 'anon',
      'timestamp': FieldValue.serverTimestamp(),
    });

    setState(() { _sending = false; });
    await Future.delayed(const Duration(milliseconds: 100));
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final myUid = _auth.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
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
                        Text('Squads', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.5)),
                        SizedBox(height: 2),
                        Text('Chat with your event squads', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.circle, color: AppColors.success, size: 10),
                  ),
                ],
              ),
            ).animate().fade(duration: 400.ms).slideY(begin: -0.15, end: 0),

            const SizedBox(height: 14),

            // Dynamic Channel Tabs
            SizedBox(
              height: 36,
              child: StreamBuilder<QuerySnapshot>(
                stream: _fs.collection('events')
                    .where('joinedUids', arrayContains: myUid)
                    .snapshots(),
                builder: (context, snapshot) {
                  List<String> channels = ['General'];
                  if (snapshot.hasData) {
                    for (var doc in snapshot.data!.docs) {
                      final data = doc.data() as Map<String, dynamic>;
                      if (data['title'] != null) {
                        channels.add(data['title']);
                      }
                    }
                  }
                  
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: channels.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final ch       = channels[i];
                      final selected = ch == _active;
                      return GestureDetector(
                        onTap: () => setState(() => _active = ch),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.primary : AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: selected ? Colors.transparent : AppColors.border),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '# $ch',
                            style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600,
                              color: selected ? Colors.white : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }
              ),
            ).animate().fade(duration: 400.ms, delay: 80.ms),

            // Divider
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.border),

            // Messages
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _fs
                    .collection('chats').doc(_active)
                    .collection('messages')
                    .orderBy('timestamp')
                    .snapshots(),
                builder: (ctx, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2));
                  }
                  final docs = snap.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.chat_bubble_outline_rounded, size: 40, color: AppColors.textMuted),
                          const SizedBox(height: 12),
                          Text('No messages in #$_active yet.', style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                          const SizedBox(height: 4),
                          const Text('Say hello to your squad!', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                        ],
                      ).animate().fade(duration: 400.ms),
                    );
                  }
                  return ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.all(20),
                    itemCount: docs.length,
                    itemBuilder: (_, i) {
                      final data  = docs[i].data() as Map<String, dynamic>;
                      final isMe  = data['senderUid'] == myUid;
                      final name  = data['sender'] as String? ?? 'Volunteer';
                      final text  = data['text'] as String? ?? '';

                      return Align(
                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                          child: Column(
                            crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                            children: [
                              if (!isMe) Padding(
                                padding: const EdgeInsets.only(left: 4, bottom: 4),
                                child: Text(name, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isMe ? AppColors.primary : AppColors.surface,
                                  borderRadius: BorderRadius.circular(16).copyWith(
                                    bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(16),
                                    bottomLeft:  isMe ? const Radius.circular(16) : const Radius.circular(4),
                                  ),
                                  border: isMe ? null : Border.all(color: AppColors.border),
                                ),
                                child: Text(text,
                                  style: TextStyle(
                                    color: isMe ? Colors.white : AppColors.textPrimary,
                                    fontSize: 14, height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fade(duration: 250.ms).slideY(begin: 0.06, end: 0);
                    },
                  );
                },
              ),
            ),

            // Input bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Message #$_active...',
                        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                        filled: true,
                        fillColor: AppColors.bg,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _send,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: _sending
                          ? const Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)))
                          : const Icon(Icons.send_rounded, color: Colors.white, size: 19),
                    ),
                  ),
                ],
              ),
            ).animate().fade(duration: 400.ms).slideY(begin: 0.15, end: 0),
          ],
        ),
      ),
    );
  }
}
