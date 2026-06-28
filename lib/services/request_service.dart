import 'package:cloud_firestore/cloud_firestore.dart';

class RequestService {

  final FirebaseFirestore _db =
      FirebaseFirestore.instance;

  Future<void> addRequest(
    Map<String, dynamic> data,
  ) async {
    await _db
        .collection("requests")
        .add(data);
  }

  Stream<QuerySnapshot> getRequests() {
    return _db
        .collection("requests")
        .snapshots();
  }

  Future<void> updateStatus(
    String id,
    String status,
  ) async {
    await _db
        .collection("requests")
        .doc(id)
        .update({
      "status": status,
    });
  }
}