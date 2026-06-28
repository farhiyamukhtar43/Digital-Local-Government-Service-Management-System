import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> sendMessage(ChatModel chat) async {
    await _firestore.collection("chats").add(chat.toMap());
  }

  Stream<QuerySnapshot> getMessages(String userId, String adminId) {
    return _firestore
        .collection("chats")
        .orderBy("timestamp", descending: true)
        .snapshots();
  }
}