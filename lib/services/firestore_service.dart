import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addRequest(Map<String, dynamic> data) {
    return _db.collection("requests").add(data);
  }

  Stream<QuerySnapshot> getRequests() {
    return _db.collection("requests").orderBy("time", descending: true).snapshots();
  }

  Future<void> updateStatus(String id, String status) {
    return _db.collection("requests").doc(id).update({
      "status": status,
    });
  }

  Future<void> addComplaint(Map<String, dynamic> data) {
    return _db.collection("complaints").add(data);
  }
}
