import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../routes/app_routes.dart';

// 🎨 THEME COLORS
const Color backgroundColor = Color.fromARGB(255, 247, 243, 233);
const Color primaryColor = Color.fromARGB(255, 56, 54, 173);
const Color cardColor = Colors.white;
const Color textSecondaryColor = Colors.grey;
const Color incompleteStepColor = Color(0xFFE0E0E0);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // 🔐 CHANGE PASSWORD
  Future<void> _changePassword(BuildContext context) async {
    final email = FirebaseAuth.instance.currentUser!.email;

    await FirebaseAuth.instance.sendPasswordResetEmail(email: email!);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Password reset email sent")),
    );
  }

  // 👤 EDIT PROFILE
  void _editProfile(BuildContext context) {
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Profile"),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            hintText: "Enter new full name",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
            ),
            onPressed: () async {
              final uid = FirebaseAuth.instance.currentUser!.uid;

              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .update({
                'fullName': nameController.text.trim(),
              });

              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Profile updated")),
              );
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _openNotifications(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Notifications opened")),
    );
  }

  void _helpSupport(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const AlertDialog(
        title: Text("Help & Support"),
        content: Text("Contact support at support@gov-service.so"),
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: primaryColor,
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),

      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get(),
        builder: (context, userSnapshot) {
          if (!userSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!userSnapshot.data!.exists) {
            return const Center(child: Text("User data not found"));
          }

          final data =
              userSnapshot.data!.data() as Map<String, dynamic>;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [

              // 👤 USER CARD
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: incompleteStepColor),
                ),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 40,
                      child: Icon(Icons.person, size: 40),
                    ),
                    const SizedBox(height: 12),

                    Text(
                      data['fullName'] ?? '',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      data['email'] ?? '',
                      style: const TextStyle(color: textSecondaryColor),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "Account Settings",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              _menuItem(Icons.person, "Edit Profile",
                  () => _editProfile(context)),

              _menuItem(Icons.lock, "Change Password",
                  () => _changePassword(context)),

              _menuItem(Icons.notifications, "Notifications",
                  () => _openNotifications(context)),

              _menuItem(Icons.help, "Help & Support",
                  () => _helpSupport(context)),

              _menuItem(Icons.logout, "Sign Out",
                  () => _signOut(context)),
            ],
          );
        },
      ),
    );
  }

  Widget _menuItem(
      IconData icon, String title, VoidCallback onTap) {
    return Card(
      color: cardColor,
      child: ListTile(
        leading: Icon(icon, color: primaryColor),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        onTap: onTap,
      ),
    );
  }
}