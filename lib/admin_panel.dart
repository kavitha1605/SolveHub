import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  int selectedIndex = 0; // 0 = Users, 1 = Doubts

  // Logout function
  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF3FF),
      appBar: AppBar(
        title: const Text(
          'SolveHub Admin Panel',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: const Color(0xFF1565C0),
        centerTitle: true,
        elevation: 4,
      ),

      drawer: Drawer(
        backgroundColor: const Color(0xFF1565C0),
        child: Column(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF1565C0)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.admin_panel_settings,
                      color: Colors.white, size: 70),
                  SizedBox(height: 10),
                  Text(
                    'Admin Dashboard',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            _drawerItem(
              icon: Icons.people,
              label: 'User Management',
              index: 0,
            ),
            _drawerItem(
              icon: Icons.forum,
              label: 'Doubts Management',
              index: 1,
            ),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.white),
              title: const Text(
                'Logout',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
              onTap: () => _logout(context),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),

      body: selectedIndex == 0 ? _buildUserList() : _buildDoubtsList(),
    );
  }

  Widget _drawerItem({required IconData icon, required String label, required int index}) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(label, style: const TextStyle(color: Colors.white)),
      selected: selectedIndex == index,
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
        Navigator.pop(context); // close drawer
      },
    );
  }

  // ------------------ USER MANAGEMENT ------------------
  Widget _buildUserList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
              child: CircularProgressIndicator(color: Color(0xFF1565C0)));
        }

        var users = snapshot.data!.docs;

        if (users.isEmpty) {
          return const Center(
            child: Text(
              'No users found',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(10),
          child: ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              var user = users[index];
              String username = user['username'];
              String email = user['email'];
              String role =
              user.data().toString().contains('role') ? user['role'] : 'student';

              return Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
                child: ListTile(
                  leading: CircleAvatar(
                    radius: 25,
                    backgroundColor: const Color(0xFF1565C0),
                    child: Text(
                      username.isNotEmpty ? username[0].toUpperCase() : '?',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(
                    username,
                    style: const TextStyle(
                        color: Color(0xFF1565C0),
                        fontWeight: FontWeight.bold,
                        fontSize: 17),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(email),
                      const SizedBox(height: 2),
                      Text(
                        'Role: $role',
                        style: TextStyle(
                          color: role == 'admin'
                              ? Colors.redAccent
                              : Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'delete') {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(user.id)
                            .delete();
                      } else if (value == 'promote') {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(user.id)
                            .update({'role': 'admin'});
                      } else if (value == 'demote') {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(user.id)
                            .update({'role': 'student'});
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'promote',
                        child: Text('Promote to Admin'),
                      ),
                      const PopupMenuItem(
                        value: 'demote',
                        child: Text('Demote to Student'),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete User'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ------------------ DOUBTS MANAGEMENT ------------------
  Widget _buildDoubtsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collectionGroup('doubts').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
              child: CircularProgressIndicator(color: Color(0xFF1565C0)));
        }

        var doubts = snapshot.data!.docs;

        if (doubts.isEmpty) {
          return const Center(
            child: Text(
              'No doubts found',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          itemCount: doubts.length,
          itemBuilder: (context, index) {
            var doubt = doubts[index];
            String title = doubt['title'];
            String postedBy = doubt['postedBy'];

            return Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              elevation: 4,
              margin: const EdgeInsets.all(10),
              child: ListTile(
                title: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1565C0),
                  ),
                ),
                subtitle: Text('Posted by: $postedBy'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () async {
                    await doubt.reference.delete();
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}
