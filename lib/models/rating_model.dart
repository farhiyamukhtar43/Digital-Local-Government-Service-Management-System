class RatingModel {
  final String userId;
  final double rating;
  final String requestId;

  RatingModel({
    required this.userId,
    required this.rating,
    required this.requestId,
  });

  Map<String, dynamic> toMap() {
    return {
      "userId": userId,
      "rating": rating,
      "requestId": requestId,
    };
  }
}