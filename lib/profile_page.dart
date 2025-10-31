import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String username = '';
  String email = '';
  int totalDoubts = 0;
  int totalReplies = 0;
  int currentStreak = 0;
  bool isLoading = true;
  // Hardcoded for UI matching since the original code didn't load this data
  final List<String> favoriteRooms = ['CYBER', 'ENGINEERING', 'MATH'];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    // Use a try-catch to handle potential errors in fetching data
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (!mounted) return;

      setState(() {
        // The screenshot shows "Kavitha Kannan" which suggests the 'username' field
        // in Firestore might store the full name, matching the display.
        username = doc.data()?['username'] ?? 'Unknown User';
        // The screenshot shows 'kavithal6@gmail.com'
        email = doc.data()?['email'] ?? 'Unknown Email';
        currentStreak = doc.data()?['currentStreak'] ?? 0;
        isLoading = false; // stop loading after fetching user data
      });

      // calculate stats asynchronously
      _calculateStats();
    } catch (e) {
      print("Error loading user data: $e");
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _calculateStats() async {
    try {
      // Use the fetched email for the query, as in the original logic
      final doubtsSnapshot = await FirebaseFirestore.instance
          .collectionGroup('doubts')
          .where('postedBy', isEqualTo: email)
          .get();

      int tempReplies = 0;
      // Note: This collection group query and subsequent reply counting can be expensive.
      // A more performant approach would be to store totalDoubts and totalReplies
      // as fields in the 'users' document and update them using Firestore Transactions/Cloud Functions.
      for (var doubt in doubtsSnapshot.docs) {
        final repliesSnapshot = await doubt.reference.collection('replies').get();
        tempReplies += repliesSnapshot.docs.length;
      }

      if (!mounted) return;

      setState(() {
        totalDoubts = doubtsSnapshot.docs.length;
        totalReplies = tempReplies;
      });
    } catch (e) {
      print("Error calculating stats: $e");
    }
  }

  // New _buildStatCard to match the screenshot's aesthetic
  Widget _buildStatCard(String title, int count, {bool isStreak = false}) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          // Darker background matching the screenshot's card color
          color: const Color(0xFF1E2A3A),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.white70, // Changed color to match screenshot
                    fontSize: 14,
                  ),
                ),
                if (isStreak) // Add star icon for the streak card
                  const Padding(
                    padding: EdgeInsets.only(left: 4.0),
                    child: Icon(Icons.star, color: Colors.yellow, size: 16),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Logout function
  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    // Navigate to the login screen or home screen after logout.
    // NOTE: For a real app, you'd push a new route here.
    // For this example, we'll just print a message.
    print('User logged out');
    // Example navigation placeholder:
    // Navigator.of(context).pushReplacement(
    //   MaterialPageRoute(builder: (context) => const LoginPage()),
    // );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    // The main background color from the screenshot
    const Color primaryBackgroundColor = Color(0xFF0F1527);

    if (currentUser == null) {
      return const Scaffold(
          body: Center(child: Text("No user logged in")));
    }

    if (isLoading) {
      return const Scaffold(
        backgroundColor: primaryBackgroundColor,
        body: Center(child: CircularProgressIndicator(color: Color(0xFF4A89F3))),
      );
    }

    // Using StreamBuilder to keep real-time updates for user data (username, email, streak)
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            backgroundColor: primaryBackgroundColor,
            body: Center(child: CircularProgressIndicator(color: Color(0xFF4A89F3))),
          );
        }

        var userData = snapshot.data!.data() as Map<String, dynamic>? ?? {};

        // Update local state variables from the stream for display
        username = userData['username'] ?? username;
        email = userData['email'] ?? email;
        currentStreak = userData['currentStreak'] ?? currentStreak;

        return Scaffold(
          backgroundColor: primaryBackgroundColor, // Apply dark background
          body: Stack( // Use Stack to position the logout button at the bottom
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(16, 60, 16, 120), // Top padding for status bar, bottom padding for logout button
                children: [
                  // 1. Avatar
                  Center(
                    child: CircleAvatar(
                      radius: 50,
                      // The screenshot uses a solid blue for the circle's background
                      backgroundColor: const Color(0xFF4A89F3),
                      child: Text(
                        username.isNotEmpty ? username[0].toUpperCase() : "U",
                        style: GoogleFonts.poppins(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 2. Username and Email
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text('Username: $username',
                          style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                      const SizedBox(height: 4),
                      Text('Email: $email',
                          style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: Colors.white70)),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // 3. My Favorite Rooms Title
                  Text('My Favorite Rooms:',
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF4A89F3))), // Bright blue/cyan
                  const SizedBox(height: 12),

                  // 4. Favorite Rooms Buttons
                  Wrap(
                    spacing: 10.0,
                    runSpacing: 10.0,
                    children: favoriteRooms.map((room) {
                      return Chip(
                        label: Text(room, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold)),
                        backgroundColor: const Color(0xFF1F2C6A), // Dark teal/blue background
                        labelStyle: GoogleFonts.poppins(color: Colors.white),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide.none,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 40),

                  // 5. Stats Cards
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatCard("Doubts Posted", totalDoubts),
                      _buildStatCard("Replies Posted", totalReplies),
                      _buildStatCard("Current Streak", currentStreak, isStreak: true),
                    ],
                  ),
                  // Add extra space if needed for more content above the logout button area
                ],
              ),

              // 6. Logout Button at the Bottom
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(bottom: 30, left: 16, right: 16),
                  child: ElevatedButton(
                    onPressed: _logout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE53935), // Bright red
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.logout, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(
                          'Logout',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}