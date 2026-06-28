import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {

  final FirebaseFirestore _db =
      FirebaseFirestore.instance;

  Future<void> addNotification(
    Map<String, dynamic> data,
  ) async {
    await _db
        .collection("notifications")
        .add(data);
  }

  Stream<QuerySnapshot> getNotifications() {
    return _db
        .collection("notifications")
        .snapshots();
  }
}