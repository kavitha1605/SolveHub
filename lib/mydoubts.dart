import 'package:flutter/material.dart';

class MyDoubtsPageMock extends StatelessWidget {
  const MyDoubtsPageMock({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy data for doubts
    final List<Map<String, String>> doubts = [
      {
        'title': 'How to implement merge sort?',
        'description': 'I need help understanding merge sort algorithm step by step.',
        'timestamp': '08 Oct 2025, 09:45 AM'
      },
      {
        'title': 'Flutter StreamBuilder example',
        'description': 'How to use StreamBuilder to fetch Firestore data in real-time?',
        'timestamp': '07 Oct 2025, 03:20 PM'
      },
      {
        'title': 'Difference between List and Set in Dart',
        'description': 'I want to know when to use List and when to use Set.',
        'timestamp': '06 Oct 2025, 06:10 PM'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Doubts'),
        backgroundColor: const Color(0xFF2196F3),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(8),
        child: ListView.builder(
          itemCount: doubts.length,
          itemBuilder: (context, index) {
            var doubt = doubts[index];
            return Card(
              color: Colors.white10,
              margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                title: Text(
                  doubt['title']!,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      doubt['description']!,
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      doubt['timestamp']!,
                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
