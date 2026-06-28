class ComplaintModel {
  final String id;
  final String complaint;
  final String status;

  ComplaintModel({
    required this.id,
    required this.complaint,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      "complaint": complaint,
      "status": status,
    };
  }
}