import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// 🎨 YOUR DESIGN COLORS
const Color backgroundColor = Color.fromARGB(255, 255, 253, 250);
const Color primaryColor = Color.fromARGB(255, 20, 83, 155);
const Color cardColor = Colors.white;
const Color textSecondaryColor = Colors.grey;
const Color progressTextColor = Colors.brown;
const Color badgeBackgroundColor = Color(0xFFFFE0B2);
const Color badgeTextColor = Colors.orange;
const Color incompleteStepColor = Color(0xFFE0E0E0);

class ComplaintScreen extends StatefulWidget {
  const ComplaintScreen({super.key});

  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  final requestIdController = TextEditingController();
  final descController = TextEditingController();

  String? selectedType;
  bool isLoading = false;

  final List<String> complaintTypes = [
    "Service Delay",
    "Bad Service",
    "No Response",
    "System Issue",
    "Other",
  ];

  Future<void> submitComplaint() async {
    if (selectedType == null || descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select type and description"),
        ),
      );
      return;
    }

    try {
      setState(() => isLoading = true);

      await FirebaseFirestore.instance.collection('complaints').add({
        'userId': FirebaseAuth.instance.currentUser?.uid,
        'requestId': requestIdController.text.trim(),
        'type': selectedType,
        'description': descController.text.trim(),
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      requestIdController.clear();
      descController.clear();

      setState(() => selectedType = null);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complaint submitted successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: primaryColor,
        title: const Text(
          "File Complaint",
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            _label("Request ID (optional)"),
            const SizedBox(height: 8),

            _card(
              child: TextField(
                controller: requestIdController,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "REQ-1024",
                ),
              ),
            ),

            const SizedBox(height: 20),

            _label("Complaint Type"),
            const SizedBox(height: 8),

            _card(
              child: DropdownButtonFormField<String>(
                value: selectedType,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "Select type...",
                ),
                items: complaintTypes
                    .map((e) => DropdownMenuItem(
                          value: e,
                          child: Text(e),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() => selectedType = value);
                },
              ),
            ),

            const SizedBox(height: 20),

            _label("Description"),
            const SizedBox(height: 8),

            _card(
              child: TextField(
                controller: descController,
                maxLines: 5,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "Describe your complaint...",
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                ),
                onPressed: isLoading ? null : submitComplaint,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Submit Complaint"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: incompleteStepColor),
      ),
      child: child,
    );
  }
}