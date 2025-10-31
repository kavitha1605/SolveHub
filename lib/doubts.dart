import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:intl/intl.dart';

class DoubtsPage extends StatefulWidget {
  final String roomName;
  const DoubtsPage({super.key, required this.roomName});

  @override
  State<DoubtsPage> createState() => _DoubtsPageState();
}

class _DoubtsPageState extends State<DoubtsPage> {
  final TextEditingController doubtTitleController = TextEditingController();
  final Map<String, TextEditingController> _replyControllers = {};
  final Map<String, String?> _replyFileUrls = {};
  final Map<String, String?> _replyFileNames = {};

  String? selectedFileUrl;
  String? selectedFileName;

  @override
  void dispose() {
    doubtTitleController.dispose();
    _replyControllers.forEach((key, controller) => controller.dispose());
    super.dispose();
  }

  TextEditingController _getReplyController(String doubtId) {
    if (!_replyControllers.containsKey(doubtId)) {
      _replyControllers[doubtId] = TextEditingController();
    }
    return _replyControllers[doubtId]!;
  }

  Future<void> _pickAndUploadFile({String? doubtId}) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'png', 'pdf'],
    );
    if (result == null) return;

    final fileBytes = result.files.single.bytes;
    final fileName = result.files.single.name;
    if (fileBytes == null) return;

    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('uploads/${widget.roomName}/$fileName');
      await storageRef.putData(fileBytes);
      final downloadUrl = await storageRef.getDownloadURL();

      setState(() {
        if (doubtId == null) {
          selectedFileUrl = downloadUrl;
          selectedFileName = fileName;
        } else {
          _replyFileUrls[doubtId] = downloadUrl;
          _replyFileNames[doubtId] = fileName;
        }
      });
    } catch (e) {
      print("Upload failed: $e");
    }
  }

  Future<void> postDoubt() async {
    if (doubtTitleController.text.trim().isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('rooms')
        .doc(widget.roomName)
        .collection('doubts')
        .add({
      'title': doubtTitleController.text.trim(),
      'fileURL': selectedFileUrl,
      'fileName': selectedFileName,
      'postedBy': user.email,
      'timestamp': FieldValue.serverTimestamp(),
      'reactions': {},
    });

    doubtTitleController.clear();
    setState(() {
      selectedFileUrl = null;
      selectedFileName = null;
    });
  }

  Future<void> postReply(String doubtId) async {
    final controller = _getReplyController(doubtId);
    if (controller.text.trim().isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('rooms')
        .doc(widget.roomName)
        .collection('doubts')
        .doc(doubtId)
        .collection('replies')
        .add({
      'text': controller.text.trim(),
      'fileURL': _replyFileUrls[doubtId],
      'fileName': _replyFileNames[doubtId],
      'postedBy': user.email,
      'timestamp': FieldValue.serverTimestamp(),
      'reactions': {},
    });

    controller.clear();
    setState(() {
      _replyFileUrls[doubtId] = null;
      _replyFileNames[doubtId] = null;
    });
  }

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return 'Just now';
    return DateFormat('MMM d, hh:mm a').format(timestamp.toDate());
  }

  void _toggleReaction(
      String doubtId, String emoji, bool isReply, [String? replyId]) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ref = isReply
        ? FirebaseFirestore.instance
        .collection('rooms')
        .doc(widget.roomName)
        .collection('doubts')
        .doc(doubtId)
        .collection('replies')
        .doc(replyId)
        : FirebaseFirestore.instance
        .collection('rooms')
        .doc(widget.roomName)
        .collection('doubts')
        .doc(doubtId);

    final snapshot = await ref.get();
    final data = snapshot.data() as Map<String, dynamic>? ?? {};
    final reactions = Map<String, dynamic>.from(data['reactions'] ?? {});

    final userList = List<String>.from(reactions[emoji] ?? []);
    if (userList.contains(user.email)) {
      userList.remove(user.email);
    } else {
      userList.add(user.email!);
    }
    reactions[emoji] = userList;

    await ref.update({'reactions': reactions});
  }

  Widget _buildReactionRow(Map<String, dynamic>? reactions, String doubtId,
      {bool isReply = false, String? replyId}) {
    final emojis = ['👍', '❤️', '😂', '😮', '😢'];
    return Row(
      children: emojis.map((emoji) {
        final count =
        (reactions != null && reactions[emoji] != null) ? reactions[emoji].length : 0;
        return Padding(
          padding: const EdgeInsets.only(right: 6.0),
          child: TextButton(
            style: TextButton.styleFrom(
              backgroundColor: Colors.blueGrey.shade700,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            ),
            onPressed: () => _toggleReaction(doubtId, emoji, isReply, replyId),
            child: Text('$emoji $count', style: const TextStyle(color: Colors.white)),
          ),
        );
      }).toList(),
    );
  }

  void _openFile(String url) {
    // Implement url_launcher if needed
    print('Open file: $url');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey.shade900,
      appBar: AppBar(
        title: Text(
          'Doubts - ${widget.roomName}',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.blue.shade800,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('rooms')
                  .doc(widget.roomName)
                  .collection('doubts')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final doubts = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: doubts.length,
                  itemBuilder: (context, index) {
                    final doubt = doubts[index];
                    final doubtId = doubt.id;
                    final data = doubt.data() as Map<String, dynamic>;
                    final fileURL = data['fileURL'] as String?;
                    final fileName = data['fileName'] as String?;
                    final reactions = Map<String, dynamic>.from(data['reactions'] ?? {});

                    return Card(
                      color: Colors.blueGrey.shade700.withOpacity(0.4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ExpansionTile(
                        title: Text(
                          data['title'],
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Posted by: ${data['postedBy']}',
                                style: const TextStyle(color: Colors.white70, fontSize: 12)),
                            Text(_formatTimestamp(data['timestamp']),
                                style: const TextStyle(color: Colors.white54, fontSize: 11)),
                          ],
                        ),
                        children: [
                          if (fileURL != null)
                            Padding(
                              padding: const EdgeInsets.only(left: 16.0, bottom: 6),
                              child: TextButton(
                                onPressed: () => _openFile(fileURL),
                                child: Text('📎 $fileName',
                                    style: const TextStyle(
                                        color: Colors.lightBlueAccent,
                                        decoration: TextDecoration.underline)),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: _buildReactionRow(reactions, doubtId),
                          ),
                          StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('rooms')
                                .doc(widget.roomName)
                                .collection('doubts')
                                .doc(doubtId)
                                .collection('replies')
                                .orderBy('timestamp', descending: false)
                                .snapshots(),
                            builder: (context, replySnapshot) {
                              if (!replySnapshot.hasData) return const SizedBox.shrink();
                              final replies = replySnapshot.data!.docs;
                              return Column(
                                children: replies.map((reply) {
                                  final replyData = reply.data() as Map<String, dynamic>;
                                  final replyFileURL = replyData['fileURL'] as String?;
                                  final replyFileName = replyData['fileName'] as String?;
                                  final replyReactions =
                                  Map<String, dynamic>.from(replyData['reactions'] ?? {});
                                  return Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                        color: Colors.blueGrey.shade800,
                                        borderRadius: BorderRadius.circular(12)),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${replyData['text']} by ${replyData['postedBy']}',
                                            style: const TextStyle(color: Colors.white)),
                                        if (replyFileURL != null)
                                          TextButton(
                                              onPressed: () => _openFile(replyFileURL),
                                              child: Text('📎 $replyFileName',
                                                  style: const TextStyle(
                                                      color: Colors.lightBlueAccent))),
                                        _buildReactionRow(
                                            replyReactions, doubtId,
                                            isReply: true, replyId: reply.id),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _getReplyController(doubtId),
                                    style: const TextStyle(color: Colors.white),
                                    decoration: InputDecoration(
                                      hintText: 'Write a reply...',
                                      hintStyle: const TextStyle(color: Colors.white70),
                                      filled: true,
                                      fillColor: Colors.blueGrey.shade600,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(20),
                                        borderSide: BorderSide.none,
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 10),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.attach_file, color: Colors.white70),
                                  onPressed: () => _pickAndUploadFile(doubtId: doubtId),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.send, color: Colors.lightBlueAccent),
                                  onPressed: () => postReply(doubtId),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.blueGrey.shade800,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.attach_file, color: Colors.white70),
                  onPressed: () => _pickAndUploadFile(),
                ),
                Expanded(
                  child: TextField(
                    controller: doubtTitleController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Post a new doubt...',
                      hintStyle: const TextStyle(color: Colors.white70),
                      filled: true,
                      fillColor: Colors.blueGrey.shade700,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.lightBlueAccent),
                  onPressed: postDoubt,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
