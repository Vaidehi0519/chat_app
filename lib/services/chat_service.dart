import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatService {
  ChatService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Stream<QuerySnapshot<Map<String, dynamic>>> messagesStream() {
    return _firestore
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots();
  }

  Future<void> sendMessage(String text) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Not authenticated');
    }
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    await _firestore.collection('messages').add({
      'text': trimmed,
      'createdAt': FieldValue.serverTimestamp(),
      'uid': user.uid,
      'email': user.email ?? 'unknown',
    });
  }
}
