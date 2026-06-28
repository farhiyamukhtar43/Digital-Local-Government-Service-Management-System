import 'package:flutter/material.dart';
import '../../widgets/bottom_navbar.dart';
import '../request/new_request_screen.dart';
import '../request/request_tracking_screen.dart';
import '../profile/profile_screen.dart';
import '../notification/notification_screen.dart';
import '../complaint/complaint_screen.dart';
import '../chat/chat_screen.dart';
import '../upload/upload_screen.dart';
import '../rating/rating_screen.dart';
import '../../core/constants/colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text(
          "🏛️ Government Dashboard",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),

      body: const HomePage(),

      bottomNavigationBar: BottomNavbar(
        currentIndex: index,
        onTap: (value) {
          setState(() => index = value);
        },
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: GridView.count(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.85,
        children: [

          
          // 🧩 MENU
          _menuCard(
            icon: Icons.assignment,
            title: "Requests",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NewRequestScreen(),
                ),
              );
            },
          ),

          
          _menuCard(
  icon: Icons.chat,
  title: "ChatScreen",
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
       builder: (_) => ChatScreen(adminId: "ADMIN_UID_HERE"),
      ),
    );
  },
),

          
_menuCard(
  icon: Icons.star,
  title: "Rate Service",
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RatingScreen(),
      ),
    );
  },
),
_menuCard(
  icon: Icons.upload_file,
  title: "Upload Docs",
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const UploadScreen(),
      ),
    );
  },
),
          
          _menuCard(
            icon: Icons.report_problem,
            title: "Complaints",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ComplaintScreen(),
                ),
              );
            },
          ),

          _menuCard(
            icon: Icons.track_changes,
            title: "Tracking",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RequestTrackingScreen(),
                ),
              );
            },
          ),

          _menuCard(
            icon: Icons.person,
            title: "Profile",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              );
            },
          ),

          _menuCard(
            icon: Icons.notifications,
            title: "Notification",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

 
  // 🧩 MENU CARD (SMALL)
  Widget _menuCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Card(
        elevation: 1.5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.background),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: AppColors.primary,
              ),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// ================= REQUESTS =================
Widget _requestsTab() {
  return StreamBuilder<QuerySnapshot>(
    stream: FirebaseFirestore.instance
        .collection('requests')
        .orderBy('createdAt', descending: true)
        .snapshots(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }

      final docs = snapshot.data!.docs;

      return ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: docs.length,
        itemBuilder: (context, index) {
          final doc = docs[index];
          final d = doc.data() as Map<String, dynamic>;

          final status = d['status'] ?? 'Pending';

          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),

              // 📌 TITLE
              title: Text(
                d['category'] ?? '',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              // 📄 DESCRIPTION
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 5),
                  Text(d['description'] ?? ''),

                  const SizedBox(height: 8),

                  // 📊 STATUS
                  Text(
                    "Status: $status",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: status == "Approved"
                          ? Colors.green
                          : status == "Rejected"
                              ? Colors.red
                              : status == "Completed"
                                  ? Colors.blue
                                  : Colors.orange,
                    ),
                  ),
                ],
              ),

              // ⚙️ ACTION BUTTONS
              trailing: status == "Pending"
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        // ✅ APPROVE
                        IconButton(
                          icon: const Icon(
                            Icons.check,
                            color: Colors.green,
                          ),
                          onPressed: () {
                            FirebaseFirestore.instance
                                .collection('requests')
                                .doc(doc.id)
                                .update({
                              'status': 'Approved',
                            });
                          },
                        ),

                        // ❌ REJECT
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            FirebaseFirestore.instance
                                .collection('requests')
                                .doc(doc.id)
                                .update({
                              'status': 'Rejected',
                            });
                          },
                        ),
                      ],
                    )
                  : status == "Approved"
                      ? IconButton(
                          icon: const Icon(
                            Icons.task_alt,
                            color: Colors.blue,
                          ),
                          tooltip: "Mark as Completed",
                          onPressed: () {
                            FirebaseFirestore.instance
                                .collection('requests')
                                .doc(doc.id)
                                .update({
                              'status': 'Completed',
                            });
                          },
                        )
                      : const Icon(
                          Icons.check_circle,
                          color: Colors.grey,
                        ),
            ),
          );
        },
      );
    },
  );
}