import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'register_page.dart';
import 'doubts.dart';
import 'profile_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Set<String> favRooms = {};
  String searchQuery = "";
  bool showFavoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser.uid)
        .get();

    List<dynamic> favorites = snapshot.data()?['favRooms'] ?? [];
    setState(() {
      favRooms = favorites.map((e) => e.toString()).toSet();
    });
  }

  void _onProfileIconTap(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfilePage()),
    );
  }

  void _toggleFavorite(String roomId) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final userDoc =
    FirebaseFirestore.instance.collection('users').doc(currentUser.uid);

    List<String> updatedFavRooms = favRooms.toList();

    if (updatedFavRooms.contains(roomId)) {
      updatedFavRooms.remove(roomId);
    } else {
      updatedFavRooms.add(roomId);
    }

    await userDoc.update({'favRooms': updatedFavRooms});

    setState(() {
      favRooms = updatedFavRooms.toSet();
    });
  }

  final Map<String, String> roomMapping = const {
    'Mathematics': 'math',
    'Programming': 'programming',
    'Cybersecurity': 'cyber',
    'Science': 'science',
    'Engineering': 'engineering',
    'Aptitude': 'aptitude',
    'Projects': 'projects',
    'AI & ML': 'ai_ml',
  };

  @override
  Widget build(BuildContext context) {
    final displayNames = roomMapping.keys.toList();

    // Filter logic
    final filteredRooms = displayNames.where((name) {
      final matchesSearch =
      name.toLowerCase().contains(searchQuery.toLowerCase());
      final firestoreDocId = roomMapping[name]!;
      final matchesFavorites =
          !showFavoritesOnly || favRooms.contains(firestoreDocId);
      return matchesSearch && matchesFavorites;
    }).toList();

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: AppBar(
          elevation: 6,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F2027), Color(0xFF2C5364)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
          ),
          centerTitle: true,
          title: Text(
            'SolveHub',
            style: GoogleFonts.orbitron(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: const [
                Shadow(
                  color: Colors.black38,
                  blurRadius: 4,
                  offset: Offset(2, 2),
                )
              ],
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.star, color: Colors.amber),
              tooltip: "Show Favorites",
              onPressed: () {
                setState(() {
                  showFavoritesOnly = !showFavoritesOnly;
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.person, color: Colors.white),
              onPressed: () => _onProfileIconTap(context),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1D2B64), Color(0xFF0F2027)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            // 🔍 Search Bar
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Search rooms...",
                  hintStyle: const TextStyle(color: Colors.white70),
                  prefixIcon: const Icon(Icons.search, color: Colors.white),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
              ),
            ),

            // Grid of rooms
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: filteredRooms.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount:
                  MediaQuery.of(context).size.width > 600 ? 3 : 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemBuilder: (context, index) {
                  final displayName = filteredRooms[index];
                  final firestoreDocId = roomMapping[displayName]!;
                  final isFavorite = favRooms.contains(firestoreDocId);

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DoubtsPage(roomName: firestoreDocId),
                        ),
                      );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blueAccent.shade700, Colors.indigo],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black38,
                            blurRadius: 6,
                            offset: Offset(2, 2),
                          )
                        ],
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Text(
                              displayName,
                              style: GoogleFonts.orbitron(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: IconButton(
                              icon: Icon(
                                isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: Colors.redAccent,
                              ),
                              onPressed: () => _toggleFavorite(firestoreDocId),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // 🆕 FAB for adding rooms (future use)

    );
  }
}
