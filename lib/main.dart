import 'package:flutter/material.dart';
import 'dart:ui';

// Core Firebase Backend Package Imports
import 'package:firebase_core/firebase_core.dart';

// Auto-generated configuration passport from your FlutterFire CLI setup
import 'firebase_options.dart'; 

void main() async {
  // 1. Force mobile/web native platform channels to finish waking up
  WidgetsFlutterBinding.ensureInitialized(); 
  
  // 2. Initialize live cloud backend handshake (REMOVED 'const' HERE)
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const VolunteerHubApp());
}
// ==========================================
// ZERO-ISSUE COLOR PALETTE (Hex Alpha)
// ==========================================
class AppColors {
  static const Color bg = Color(0xFF0B0F19);
  static const Color surface = Color(0xFF161D2F);
  static const Color surface80 = Color(0xCC161D2F); 
  
  static const Color primary = Color(0xFF9D4EDD);
  static const Color primary10 = Color(0x1A9D4EDD);
  static const Color primary15 = Color(0x269D4EDD);
  static const Color primary20 = Color(0x339D4EDD);
  static const Color primary30 = Color(0x4D9D4EDD);
  static const Color primary50 = Color(0x809D4EDD);
  
  static const Color secondary = Color(0xFF00F5D4);
  static const Color secondary10 = Color(0x1A00F5D4);
  static const Color secondary15 = Color(0x2600F5D4);
  static const Color secondary20 = Color(0x3300F5D4);
  static const Color secondary30 = Color(0x4D00F5D4);
  static const Color secondary50 = Color(0x8000F5D4);
}

// ==========================================
// DATA STRUCTURE FOR FIREBASE LINKING
// ==========================================
class AppData {
  static List<Map<String, dynamic>> events = [
    {
      'title': 'Tech for Good Hackathon',
      'org': 'Innovate Youth',
      'date': 'Oct 24 • Virtual',
      'description': 'Join 500+ developers to build open-source tools for local non-profits. Mentorship provided!',
      'tags': ['Coding', 'Design'],
      'icon': Icons.code,
      'slotsTotal': 50,
      'slotsFilled': 42,
    },
    {
      'title': 'Urban Farm Setup',
      'org': 'Eco Collective',
      'date': 'Oct 28 • Brooklyn, NY',
      'description': 'Help us build raised garden beds and plant winter crops for the community food bank.',
      'tags': ['Sustainability', 'Hands-on'],
      'icon': Icons.eco_outlined,
      'slotsTotal': 20,
      'slotsFilled': 20,
    },
  ];

  static List<Map<String, dynamic>> leaderboard = [
    {'name': 'Alex Rivera', 'hours': 340}, 
    {'name': 'Wagisha (You)', 'hours': 285}, 
    {'name': 'Sam Chen', 'hours': 210}, 
    {'name': 'Jordan Lee', 'hours': 150},
    {'name': 'Casey Smith', 'hours': 95},
  ];
}

class VolunteerHubApp extends StatelessWidget {
  const VolunteerHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Volunteer Squad App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary, 
          secondary: AppColors.secondary, 
          surface: AppColors.surface, 
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

// ==========================================
// RESPONSIVENESS WRAPPER
// ==========================================
class WebResponsiveContainer extends StatelessWidget {
  final Widget child;
  const WebResponsiveContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black, 
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480), 
          decoration: const BoxDecoration(
            color: AppColors.bg,
            boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 40, spreadRadius: 5)],
          ),
          child: child,
        ),
      ),
    );
  }
}

// ==========================================
// 0. LOGIN SCREEN
// ==========================================
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return WebResponsiveContainer(
      child: ModernBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary20,
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: const Icon(Icons.volunteer_activism, size: 64, color: AppColors.primary),
                    ),
                    const SizedBox(height: 32),
                    const Text('Volunteer Squad', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 8),
                    Text('Sign in to continue your journey', style: TextStyle(color: Colors.grey.shade400, fontSize: 16)),
                    const SizedBox(height: 48),
                    TextField(
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Email Address',
                        prefixIcon: Icon(Icons.email_outlined, color: Colors.grey.shade500),
                        filled: true,
                        fillColor: Colors.white10,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Password',
                        prefixIcon: Icon(Icons.lock_outline, color: Colors.grey.shade500),
                        filled: true,
                        fillColor: Colors.white10,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainNavigator()));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('Sign In', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 1. MAIN NAVIGATOR
// ==========================================
class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});
  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeFeedScreen(),
    LeaderboardScreen(),
    ImpactDashboardScreen(),
    SquadsScreen(), // Real-time secure split chat room interface
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return WebResponsiveContainer(
      child: Scaffold(
        body: _screens[_currentIndex],
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colors.white10, width: 1))),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppColors.bg,
            selectedItemColor: AppColors.secondary,
            unselectedItemColor: Colors.grey.shade600,
            showUnselectedLabels: false,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), activeIcon: Icon(Icons.explore), label: 'Events'),
              BottomNavigationBarItem(icon: Icon(Icons.emoji_events_outlined), activeIcon: Icon(Icons.emoji_events), label: 'Ranks'),
              BottomNavigationBarItem(icon: Icon(Icons.auto_graph_outlined), activeIcon: Icon(Icons.auto_graph), label: 'Impact'),
              BottomNavigationBarItem(icon: Icon(Icons.diversity_3_outlined), activeIcon: Icon(Icons.diversity_3), label: 'Squads'),
              BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
            ],
          ),
        ),
      ),
    );
  }
}

class ModernBackground extends StatelessWidget {
  final Widget child;
  const ModernBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(top: -50, right: -50, child: Container(width: 200, height: 200, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.primary15))),
        Positioned(bottom: -100, left: -50, child: Container(width: 250, height: 250, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.secondary10))),
        BackdropFilter(filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50), child: Container(color: Colors.transparent)),
        SafeArea(child: child),
      ],
    );
  }
}

// ==========================================
// 2. HOME FEED SCREEN WITH SLOTS & HOSTING
// ==========================================
class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({super.key});
  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  
  void _showCreateEventSheet() {
    final titleCtrl = TextEditingController();
    final orgCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final slotsCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 24, right: 24, top: 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Post New Event', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 24),
              _buildTextField(titleCtrl, 'Event Title', Icons.title),
              const SizedBox(height: 16),
              _buildTextField(orgCtrl, 'Organization Name', Icons.business),
              const SizedBox(height: 16),
              _buildTextField(descCtrl, 'Description & Details', Icons.description, maxLines: 3),
              const SizedBox(height: 16),
              _buildTextField(slotsCtrl, 'Total Volunteers Needed', Icons.group, isNumber: true),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    int parsedSlots = int.tryParse(slotsCtrl.text) ?? 10;
                    setState(() {
                      AppData.events.insert(0, {
                        'title': titleCtrl.text.isNotEmpty ? titleCtrl.text : 'New Project',
                        'org': orgCtrl.text.isNotEmpty ? orgCtrl.text : 'Community Organizer',
                        'date': 'Just Now • Local',
                        'description': descCtrl.text.isNotEmpty ? descCtrl.text : 'No description provided.',
                        'tags': ['Community'],
                        'icon': Icons.star_border_outlined,
                        'slotsTotal': parsedSlots,
                        'slotsFilled': 0,
                      });
                    });
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Publish Event', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {bool isNumber = false, int maxLines = 1}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white30),
        prefixIcon: Icon(icon, color: Colors.grey.shade500),
        filled: true,
        fillColor: Colors.black26,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ModernBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showCreateEventSheet,
          backgroundColor: AppColors.primary,
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text('Host Event', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Text('Discover', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                itemCount: AppData.events.length,
                itemBuilder: (context, index) {
                  final event = AppData.events[index];
                  int total = event['slotsTotal'] ?? 10;
                  int filled = event['slotsFilled'] ?? 0;
                  double progress = total > 0 ? filled / total : 0;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(color: AppColors.surface80, borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white10)),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.primary20, borderRadius: BorderRadius.circular(16)), child: Icon(event['icon'], color: AppColors.primary)),
                            const SizedBox(width: 16),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(event['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)), Text('${event['org']} • ${event['date']}', style: TextStyle(color: Colors.grey.shade400, fontSize: 13))])),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(event['description'], style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.4)),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('$filled / $total Slots Taken', style: const TextStyle(color: AppColors.secondary, fontSize: 12, fontWeight: FontWeight.bold)),
                            Text('${(progress * 100).toInt()}% Full', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(value: progress, backgroundColor: Colors.white10, color: AppColors.secondary, minHeight: 6),
                        ),
                      ],
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 3. LEADERBOARD SCREEN
// ==========================================
class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ModernBackground(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(padding: EdgeInsets.all(24), child: Text('Global Ranks', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white))),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: AppData.leaderboard.length,
              itemBuilder: (context, index) {
                final user = AppData.leaderboard[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white10)),
                  child: Row(
                    children: [
                      Text('#${index + 1}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 16),
                      Text(user['name'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text('${user['hours']} hrs', style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}

// ==========================================
// 4. IMPACT DASHBOARD WITH MILESTONE BADGES
// ==========================================
class ImpactDashboardScreen extends StatelessWidget {
  const ImpactDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ModernBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your Impact', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white12)),
              child: const Column(
                children: [
                  Text('Total Impact Hours', style: TextStyle(color: Colors.white70, fontSize: 16)),
                  SizedBox(height: 8),
                  Text('285', style: TextStyle(fontSize: 56, fontWeight: FontWeight.bold, color: AppColors.secondary)),
                  SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                    child: LinearProgressIndicator(value: 0.85, backgroundColor: Colors.white10, color: AppColors.primary, minHeight: 10),
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Silver Tier (250h)', style: TextStyle(color: Colors.white38, fontSize: 12)),
                      Text('Gold Tier (300h)', style: TextStyle(color: Colors.white38, fontSize: 12)),
                    ],
                  )
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text('Milestone Badges', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 20),
            
            Wrap(
              spacing: 20,
              runSpacing: 20,
              children: [
                _buildBadgeCard('First Step', '1 Hour', Icons.pets, true),
                _buildBadgeCard('Committed', '50 Hours', Icons.timer, true),
                _buildBadgeCard('Leader', '100 Hours', Icons.star, true),
                _buildBadgeCard('Hero', '250 Hours', Icons.rocket_launch, true),
                _buildBadgeCard('Legend', '500 Hours', Icons.diamond, false),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildBadgeCard(String title, String hours, IconData icon, bool unlocked) {
    return SizedBox(
      width: 110,
      child: Column(
        children: [
          Container(
            height: 85,
            width: 85,
            decoration: BoxDecoration(
              color: unlocked ? AppColors.primary10 : Colors.black26,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: unlocked ? AppColors.primary50 : Colors.white10, width: unlocked ? 2 : 1),
            ),
            child: Icon(icon, color: unlocked ? AppColors.primary : Colors.white24, size: 36),
          ),
          const SizedBox(height: 8),
          Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: unlocked ? Colors.white : Colors.white24)),
          Text(hours, style: TextStyle(fontSize: 11, color: unlocked ? AppColors.secondary : Colors.white24)),
        ],
      ),
    );
  }
}
// ==========================================
// 5. LIVE SQUADS SCREEN (REAL-TIME CLOUD CHAT)
// ==========================================
class SquadsScreen extends StatefulWidget {
  const SquadsScreen({super.key});
  @override
  State<SquadsScreen> createState() => _SquadsScreenState();
}

class _SquadsScreenState extends State<SquadsScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Global channel list available to everyone in the backend
  final List<String> _channels = [
    'General Volunteers Lounge',
    'Tech for Good Hackathon',
    'Urban Farm Setup'
  ];

  late String _activeChannel;

  @override
  void initState() {
    super.initState();
    _activeChannel = _channels.first; // Default to the General Lounge on startup
  }

  void _sendMessage() async {
    if (_msgController.text.trim().isEmpty) return;

    final messageText = _msgController.text.trim();
    _msgController.clear();

    // Get current logged-in user profile attributes
    final currentUser = _auth.currentUser;
    String senderName = 'Anonymous Squad';
    
    if (currentUser != null) {
      // Pull user profile name from our custom users collection sheet
      final userDoc = await _firestore.collection('users').doc(currentUser.uid).get();
      if (userDoc.exists && userDoc.data()?['name'] != null) {
        senderName = userDoc.data()?['name'];
      } else {
        senderName = currentUser.email ?? 'Volunteer';
      }
    }

    // BACKEND WRITE: Write directly into a sub-collection dedicated to this specific channel room
    await _firestore.collection('chats').doc(_activeChannel).collection('messages').add({
      'sender': senderName,
      'senderUid': currentUser?.uid ?? 'anon',
      'text': messageText,
      'timestamp': FieldValue.serverTimestamp(), // Crucial for sorting messages chronologically
    });

    // Auto scroll down to view new inputs
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = _auth.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 24, 24, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Live Squads', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                SizedBox(height: 4),
                Text('Chat real-time with worldwide volunteers', style: TextStyle(color: Colors.white38, fontSize: 13)),
              ],
            ),
          ),

          // CHANNEL NAVIGATION CHIPS
          Container(
            height: 50,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _channels.length, 
              itemBuilder: (context, index) {
                String channelName = _channels[index];
                bool isSelected = channelName == _activeChannel;

                return GestureDetector(
                  onTap: () => setState(() => _activeChannel = channelName),
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.secondary : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isSelected ? Colors.transparent : Colors.white10),
                    ),
                    child: Text(
                      '# $channelName',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: isSelected ? Colors.black : Colors.white70),
                    ),
                  ),
                );
              },
            ),
          ),

          // LIVE REAL-TIME CHAT BACKEND RECEPTACLE STREAM
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('chats')
                  .doc(_activeChannel)
                  .collection('messages')
                  .orderBy('timestamp', descending: false) // Oldest at top, newest at bottom
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Error loading conversations.', style: TextStyle(color: Colors.redAccent)));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.secondary));
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.chat_bubble_outline, size: 48, color: Colors.white24),
                        const SizedBox(height: 12),
                        Text('Welcome to #$_activeChannel!\nType a message to kick off the project.', 
                          textAlign: TextAlign.center, style: const TextStyle(color: Colors.white24, fontSize: 14)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    bool isMe = data['senderUid'] == currentUid;
                    String senderName = data['sender'] ?? 'User';
                    String messageText = data['text'] ?? '';

                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        constraints: const BoxConstraints(maxWidth: 320),
                        decoration: BoxDecoration(
                          color: isMe ? AppColors.primary20 : AppColors.surface,
                          borderRadius: BorderRadius.circular(20).copyWith(
                            topRight: isMe ? Radius.zero : const Radius.circular(20),
                            topLeft: isMe ? const Radius.circular(20) : Radius.zero,
                          ),
                          border: Border.all(color: isMe ? AppColors.primary50 : Colors.white10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(isMe ? '$senderName (You)' : senderName, 
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: isMe ? AppColors.secondary : AppColors.primary)),
                            const SizedBox(height: 6),
                            Text(messageText, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.4)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // TYPING HARDWARE BAR
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: Colors.white10))),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Message channel...',
                      hintStyle: const TextStyle(color: Colors.white30),
                      filled: true,
                      fillColor: Colors.black38,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.secondary,
                  child: IconButton(icon: const Icon(Icons.send, color: Colors.black), onPressed: _sendMessage),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
// ==========================================
// 6. PROFILE SCREEN
// ==========================================
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ModernBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text('User Profile', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 32),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.primary30, width: 1.5),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.secondary),
                    child: const CircleAvatar(radius: 50, backgroundColor: AppColors.bg, child: Icon(Icons.person, size: 55, color: AppColors.primary)),
                  ),
                  const SizedBox(height: 20),
                  const Text('Wagisha', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  const Text('Volunteer Extraordinaire', style: TextStyle(fontSize: 14, color: AppColors.secondary, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 24),
                  const Divider(color: Colors.white12),
                  const SizedBox(height: 16),
                  const _ProfileStatRow(icon: Icons.email_outlined, label: 'Email', value: 'wagisha@squad.com'),
                  const SizedBox(height: 14),
                  const _ProfileStatRow(icon: Icons.verified_user_outlined, label: 'Squad Rank', value: 'Elite Level 4'),
                  const SizedBox(height: 14),
                  const _ProfileStatRow(icon: Icons.calendar_today_outlined, label: 'Joined', value: 'May 2026'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen())),
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                label: const Text('Log Out Account', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.redAccent, width: 1))),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _ProfileStatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _ProfileStatRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white54, size: 20),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 14)),
        const Spacer(),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}