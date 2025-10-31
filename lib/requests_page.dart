import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RequestsPage extends StatelessWidget {
  const RequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("Follow Requests")),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUserId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const CircularProgressIndicator();

          var data = snapshot.data!.data() as Map<String, dynamic>;
          var requests = List<String>.from(data['followRequestsReceived'] ?? []);

          if (requests.isEmpty) return const Center(child: Text("No requests"));

          return ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              String requesterId = requests[index];

              return StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(requesterId)
                    .snapshots(),
                builder: (context, reqSnap) {
                  if (!reqSnap.hasData) return const ListTile(title: Text("Loading..."));

                  var requesterData = reqSnap.data!.data() as Map<String, dynamic>;

                  return ListTile(
                    leading: CircleAvatar(child: Text(requesterData['username'][0])),
                    title: Text(requesterData['username']),
                    subtitle: Text(requesterData['email'] ?? ''),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElevatedButton(
                          onPressed: () async {
                            final currentUserRef = FirebaseFirestore.instance.collection('users').doc(currentUserId);
                            final requesterRef = FirebaseFirestore.instance.collection('users').doc(requesterId);

                            // Accept request
                            await currentUserRef.update({
                              'followers': FieldValue.arrayUnion([requesterId]),
                              'followRequestsReceived': FieldValue.arrayRemove([requesterId])
                            });

                            await requesterRef.update({
                              'following': FieldValue.arrayUnion([currentUserId]),
                              'followRequestsSent': FieldValue.arrayRemove([currentUserId])
                            });
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          child: const Text("Accept"),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () async {
                            final currentUserRef = FirebaseFirestore.instance.collection('users').doc(currentUserId);
                            final requesterRef = FirebaseFirestore.instance.collection('users').doc(requesterId);

                            // Reject request
                            await currentUserRef.update({
                              'followRequestsReceived': FieldValue.arrayRemove([requesterId])
                            });

                            await requesterRef.update({
                              'followRequestsSent': FieldValue.arrayRemove([currentUserId])
                            });
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          child: const Text("Reject"),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
