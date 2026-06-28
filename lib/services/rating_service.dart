import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/rating_model.dart';

class RatingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addRating(RatingModel rating) async {
    await _firestore.collection("ratings").add(rating.toMap());
  }
}