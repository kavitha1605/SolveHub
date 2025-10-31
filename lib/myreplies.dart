import 'package:flutter/material.dart';

class MyRepliesPageMock extends StatelessWidget {
  const MyRepliesPageMock({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy replies data
    final List<Map<String, String>> replies = [
      {
        'reply': 'You can use recursion to solve this problem efficiently.',
        'doubt': 'How to implement merge sort in Dart?',
        'timestamp': '08 Oct 2025, 10:30 AM'
      },
      {
        'reply': 'Try using a for loop with i < n instead of i <= n.',
        'doubt': 'How to iterate over an array in Dart?',
        'timestamp': '07 Oct 2025, 02:15 PM'
      },
      {
        'reply': 'Firebase StreamBuilder is best for real-time updates.',
        'doubt': 'How to fetch Firestore data in real-time?',
        'timestamp': '06 Oct 2025, 05:00 PM'
      },
      {
        'reply': 'You can chain multiple if-else conditions here.',
        'doubt': 'How to write conditional statements in Flutter?',
        'timestamp': '05 Oct 2025, 11:45 AM'
      },
      {
        'reply': 'Remember to dispose controllers to prevent memory leaks.',
        'doubt': 'Best practices for TextEditingController?',
        'timestamp': '04 Oct 2025, 04:20 PM'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Replies'),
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
          itemCount: replies.length,
          itemBuilder: (context, index) {
            final reply = replies[index];
            return Card(
              color: Colors.white10,
              margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                title: Text(
                  reply['reply']!,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'In Doubt: ${reply['doubt']}',
                        style: const TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        reply['timestamp']!,
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
