class ComplaintModel {
  final String id;
  final String message;
  final String status;

  ComplaintModel({
    required this.id,
    required this.message,
    required this.status,
  });

  Map<String, dynamic> toMap() => {
        "message": message,
        "status": status,
      };
}