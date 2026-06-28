import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:govern/screens/auth/login_screen.dart';

const Color backgroundColor = Color(0xFFF5F7FB);
const Color primaryColor = Color(0xFF1E3A8A);
Future<Map<String, dynamic>> getUserData(String uid) async {
  final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
  return doc.data()!;
}
class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Not logged in")),
      );
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data!.data() as Map<String, dynamic>?;

        if (data == null || data['role'] != 'admin') {
          return const Scaffold(
            body: Center(child: Text("❌ Admin Only")),
          );
        }

        return const _AdminDashboard();
      },
    );
  }
}

class _AdminDashboard extends StatelessWidget {
  const _AdminDashboard();

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget userInfo(Map<String, dynamic> d) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Full Name: ${d['fullName'] ?? 'Unknown'}"),
        Text("Email: ${d['email'] ?? 'No Email'}"),
        Text("User ID: ${d['userId']?.toString() ?? 'N/A'}"),
        Text("Role: ${d['role'] ?? 'user'}"),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 7,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: primaryColor,
          title: const Text("🏛️ Admin Dashboard"),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              onPressed: () => logout(context),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(icon: Icon(Icons.people), text: "Users"),
              Tab(icon: Icon(Icons.description), text: "Requests"),
              Tab(icon: Icon(Icons.warning), text: "Complaints"),
              Tab(icon: Icon(Icons.location_on), text: "Tracking"),
              Tab(icon: Icon(Icons.chat), text: "Chats"),
              Tab(icon: Icon(Icons.upload_file), text: "Files"),
              Tab(icon: Icon(Icons.star), text: "Ratings"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _usersTab(),
            _requestsTab(),
            _complaintsTab(),
            _trackingTab(),
            _chatTab(),
            _filesTab(),
            _ratingsTab(),
          ],
        ),
      ),
    );
  }

  // USERS
  Widget _usersTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'user')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        return ListView(
          children: snapshot.data!.docs.map((doc) {
            final d = doc.data() as Map<String, dynamic>;
            return Card(child: ListTile(
              title: Text(d['fullName'] ?? ''),
              subtitle: Text("${d['email']}\nID: ${d['userId']}"),
            ));
          }).toList(),
        );
      },
    );
  }

 Widget _requestsTab() {
  return StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance
        .collection('requests')
        .orderBy('createdAt', descending: true)
        .snapshots(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      final docs = snapshot.data!.docs;

      return ListView.builder(
        itemCount: docs.length,
        itemBuilder: (context, index) {
          final doc = docs[index];
          final d = doc.data() as Map<String, dynamic>;

          final status = d['status'] ?? 'Pending';
          final userId = d['userId'] ?? '';

          return FutureBuilder<Map<String, dynamic>>(
            future: getUser(userId),
            builder: (context, userSnap) {
              final user = userSnap.data ?? {};

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(
                    d["category"] ?? "",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d["description"] ?? ""),
                      const SizedBox(height: 5),
                      Text("Full Name: ${user["fullName"] ?? "Unknown"}"),
                      Text("Email: ${user["email"] ?? "No Email"}"),
                      Text("User ID: ${user["userId"] ?? userId}"),
                      const SizedBox(height: 5),
                      Text(
                        "Status: $status",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  trailing: status == "Pending"
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            /// APPROVE
                            IconButton(
                              icon: const Icon(
                                Icons.check,
                                color: Colors.green,
                              ),
                              onPressed: () async {
  final admin = FirebaseAuth.instance.currentUser!;

  final adminDoc = await FirebaseFirestore.instance
      .collection("users")
      .doc(admin.uid)
      .get();

  final adminData = adminDoc.data() ?? {};

  final String adminName =
      adminData["fullName"] ?? "Admin";

  final String adminEmail =
      adminData["email"] ?? admin.email!;

  await doc.reference.update({
    "status": "Approved",
    "approvedBy": admin.uid,
    "approvedByName": adminName,
    "approvedAt": FieldValue.serverTimestamp(),
  });

  await FirebaseFirestore.instance
      .collection("notifications")
      .add({
    "userId": userId,
    "title": "Request Approved",
    "subtitle":
        "Your request has been approved successfully.",
    "icon": "check",
    "status": "Approved",
    "adminId": admin.uid,
    "adminName": adminName,
    "adminEmail": adminEmail,
    "action": "Approved Request",
    "time": FieldValue.serverTimestamp(),
  });

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Request Approved")),
  );
},
                            ),

                            /// REJECT
                            IconButton(
                              icon: const Icon(
                                Icons.close,
                                color: Colors.red,
                              ),
                             onPressed: () async {
  final admin = FirebaseAuth.instance.currentUser!;

  // ✅ Get admin data from users collection (FAST + CLEAN)
  final adminDoc = await FirebaseFirestore.instance
      .collection("users")
      .doc(admin.uid)
      .get();

  final adminData = adminDoc.data() ?? {};

  final String adminName =
      adminData["fullName"] ?? "Admin";

  final String adminEmail =
      adminData["email"] ?? admin.email ?? "";

  // ❌ Update request
  await doc.reference.update({
    "status": "Rejected",
    "rejectedBy": admin.uid,
    "rejectedByName": adminName,
    "rejectedAt": FieldValue.serverTimestamp(),
  });

  // 🔔 Create notification
  await FirebaseFirestore.instance
      .collection("notifications")
      .add({
    "userId": userId,
    "title": "Request Rejected",
    "subtitle": "Unfortunately your request has been rejected.",
    "icon": "cancel",
    "status": "Rejected",

    "adminId": admin.uid,
    "adminName": adminName,
    "adminEmail": adminEmail,

    "action": "Rejected Request",
    "time": FieldValue.serverTimestamp(),
  });

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("Request Rejected"),
    ),
  );
},
                            ),
                          ],
                        )
                      : null,
                ),
              );
            },
          );
        },
      );
    },
  );
}

 Widget _complaintsTab() {
  return StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance.collection('complaints').snapshots(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }

      final docs = snapshot.data!.docs;

      return ListView.builder(
        itemCount: docs.length,
        itemBuilder: (context, index) {
          final doc = docs[index];
          final d = doc.data() as Map<String, dynamic>;

          final userId = d['userId']?.toString() ?? '';

          return FutureBuilder<Map<String, dynamic>>(
            future: getUser(userId),
            builder: (context, userSnap) {
              final user = userSnap.data ?? {};

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.warning, color: Colors.red),

                  title: Text(
                    d['subject'] ?? 'No Subject',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  subtitle: Text(
                    "Description: ${d['description'] ?? ''}\n"
                    "Full Name: ${user['fullName'] ?? 'Unknown'}\n"
                    "Email: ${user['email'] ?? 'No Email'}\n"
                    "User ID: ${user['userId'] ?? userId}",
                  ),
                ),
              );
            },
          );
        },
      );
    },
  );
}
Widget _trackingTab() {
  final uid = FirebaseAuth.instance.currentUser!.uid;

  return StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance
        .collection('requests')
        .where('userId', isEqualTo: uid)
        .snapshots(),

    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }

      if (snapshot.hasError) {
        return Center(child: Text("Error: ${snapshot.error}"));
      }

      final docs = snapshot.data?.docs ?? [];

      if (docs.isEmpty) {
        return const Center(
          child: Text("No tracking data found"),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: docs.length,
        itemBuilder: (context, index) {
          final d = docs[index].data() as Map<String, dynamic>;

          final status = d['status'] ?? 'Pending';

          Color statusColor;
          switch (status) {
            case "Approved":
              statusColor = Colors.green;
              break;
            case "Rejected":
              statusColor = Colors.red;
              break;
            default:
              statusColor = Colors.orange;
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // CATEGORY
                  Text(
                    d['category'] ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // DESCRIPTION
                  Text(
                    d['description'] ?? '',
                    style: const TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 10),

                  // LOCATION (optional)
                  if (d['location'] != null)
                    Text("📍 ${d['location']}"),

                  const SizedBox(height: 10),

                  // STATUS BADGE
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

  // CHATS (FIXED: FutureBuilder + user join)
Widget _chatTab() {
  return StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance
        .collection('chats')
        .orderBy('timestamp', descending: true)
        .snapshots(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }

      final docs = snapshot.data!.docs;

      return ListView.builder(
        itemCount: docs.length,
        itemBuilder: (context, index) {
          final doc = docs[index];
          final d = doc.data() as Map<String, dynamic>;

          final userId = d['senderId']?.toString() ?? '';

          return FutureBuilder<Map<String, dynamic>>(
            future: getUser(userId),
            builder: (context, userSnap) {
              final user = userSnap.data ?? {};

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.chat, color: Colors.blue),

                  title: Text(d['message'] ?? ''),

                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Full Name: ${user['fullName'] ?? 'Unknown'}"),
                      Text("Email: ${user['email'] ?? 'No Email'}"),
                      Text("User ID: ${user['userId'] ?? userId}"),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    },
  );
}

  // FILES (FIXED: FutureBuilder + user join)
Widget _filesTab() {
  return StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance.collection('uploads').snapshots(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }

      final docs = snapshot.data!.docs;

      return ListView.builder(
        itemCount: docs.length,
        itemBuilder: (context, index) {
          final doc = docs[index];
          final d = doc.data() as Map<String, dynamic>;

          final userId = d['userId']?.toString() ?? '';

          return FutureBuilder<Map<String, dynamic>>(
            future: getUser(userId),
            builder: (context, userSnap) {
              final user = userSnap.data ?? {};

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.insert_drive_file, color: Colors.blue),

                  title: Text(
                    d['fileName'] ?? 'No File Name',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("URL: ${d['url'] ?? 'No URL'}"),
                      const SizedBox(height: 6),
                      Text("Full Name: ${user['fullName'] ?? 'Unknown'}"),
                      Text("Email: ${user['email'] ?? 'No Email'}"),
                      Text("User ID: ${user['userId'] ?? userId}"),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    },
  );
}
  // RATINGS (FIXED: FutureBuilder + user join)
Widget _ratingsTab() {
  return StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance.collection('ratings').snapshots(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }

      final docs = snapshot.data!.docs;

      return ListView.builder(
        itemCount: docs.length,
        itemBuilder: (context, index) {
          final doc = docs[index];
          final d = doc.data() as Map<String, dynamic>;

          final userId = d['userId']?.toString() ?? '';

          return FutureBuilder<Map<String, dynamic>>(
            future: getUser(userId),
            builder: (context, userSnap) {
              final user = userSnap.data ?? {};

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.star, color: Colors.orange),

                  title: Text("⭐ ${d['rating'] ?? 0}"),

                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d['comment'] ?? ''),
                      const SizedBox(height: 6),
                      Text("Full Name: ${user['fullName'] ?? 'Unknown'}"),
                      Text("Email: ${user['email'] ?? 'No Email'}"),
                      Text("User ID: ${user['userId'] ?? userId}"),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    },
  );
}
}
Future<Map<String, dynamic>> getUser(String userId) async {
  try {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(userId.toString())
        .get();

    return doc.data() ?? {};
  } catch (e) {
    return {};
  }
}