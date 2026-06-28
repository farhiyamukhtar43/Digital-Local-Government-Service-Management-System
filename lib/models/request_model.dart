class RequestModel {
  final String id;
  final String type;
  final String description;
  final String status;

  RequestModel({
    required this.id,
    required this.type,
    required this.description,
    required this.status,
  });

  Map<String, dynamic> toMap() => {
        "type": type,
        "description": description,
        "status": status,
      };
}