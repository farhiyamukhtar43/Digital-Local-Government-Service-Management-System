import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

const Color badgeBackgroundColor = Color(0xFFFFE0B2);
const Color backgroundColor = Color(0xFFF7F3E9);
const Color primaryColor = Color(0xFF3836AD);
const Color cardColor = Colors.white;
const Color textSecondaryColor = Colors.grey;
const Color incompleteStepColor = Color(0xFFE0E0E0);

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  IconData _getIcon(String? name) {
    switch (name) {
      case "check":
        return Icons.check_circle;

      case "cancel":
        return Icons.cancel;

      case "progress":
        return Icons.hourglass_top;

      case "completed":
        return Icons.task_alt;

      case "water":
        return Icons.water_drop;

      default:
        return Icons.notifications;
    }
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case "Approved":
        return Colors.green;

      case "Rejected":
        return Colors.red;

      case "In Progress":
        return Colors.orange;

      case "Completed":
        return Colors.blue;

      default:
        return Colors.grey;
    }
  }

  String _formatTime(Timestamp? timestamp) {
    if (timestamp == null) return "Now";

    final date = timestamp.toDate();

    return "${date.day}/${date.month}/${date.year}"
        "  ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text("User not logged in"),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Notifications",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("notifications")
            .where("userId", isEqualTo: user.uid)
            .orderBy("time", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
  debugPrint(snapshot.error.toString());

  return Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Text(snapshot.error.toString()),
    ),
  );
}
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    "No notifications yet",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              return Card(
  color: cardColor,
  elevation: 3,
  margin: const EdgeInsets.only(bottom: 14),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  child: ListTile(
    contentPadding: const EdgeInsets.all(14),

    leading: CircleAvatar(
      radius: 25,
      backgroundColor: badgeBackgroundColor,
      child: Icon(
        _getIcon(data["icon"]),
        color: primaryColor,
        size: 28,
      ),
    ),

    title: Text(
      data["title"] ?? "",
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 17,
        color: primaryColor,
      ),
    ),

    subtitle: Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            data["subtitle"] ?? "",
            style: const TextStyle(
              color: textSecondaryColor,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 10),

         if (data["adminName"] != null || data["fullName"] != null)
  Row(
    children: [
      const Icon(
        Icons.admin_panel_settings,
        size: 17,
        color: primaryColor,
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          "Admin: ${data["adminName"] ?? data["fullName"]}",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ],
  ),

          if (data["adminId"] != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                "Admin ID: ${data["adminId"]}",
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ),

          if (data["action"] != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.task_alt,
                    color: Colors.green,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      data["action"],
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          if (data["status"] != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor(data["status"])
                      .withOpacity(.15),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Text(
                  data["status"],
                  style: TextStyle(
                    color: _getStatusColor(data["status"]),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(
                Icons.access_time,
                size: 15,
                color: Colors.grey,
              ),
              const SizedBox(width: 5),
              Text(
                _formatTime(data["time"]),
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    ),

    trailing: PopupMenuButton<String>(
      onSelected: (value) async {
        if (value == "delete") {
          await doc.reference.delete();

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Notification deleted"),
              ),
            );
          }
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: "delete",
          child: Row(
            children: [
              Icon(Icons.delete, color: Colors.red),
              SizedBox(width: 8),
              Text("Delete"),
            ],
          ),
        ),
      ],
    ),
  ),
);
            },
          );
        },
      ),
    );
  }
}