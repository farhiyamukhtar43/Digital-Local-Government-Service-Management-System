import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


// 🎨 SHARED COLORS
const Color backgroundColor = Color.fromARGB(255, 247, 243, 233);
const Color primaryColor = Color.fromARGB(255, 56, 54, 173);
const Color cardColor = Colors.white;
const Color textSecondaryColor = Colors.grey;
const Color incompleteStepColor = Color(0xFFE0E0E0);
const Color progressTextColor = Colors.brown;
const Color badgeBackgroundColor = Color(0xFFFFE0B2);
const Color badgeTextColor = Colors.orange;


class NewRequestScreen extends StatefulWidget {
  const NewRequestScreen({super.key});

  @override
  State<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends State<NewRequestScreen> {
  final TextEditingController descController = TextEditingController();

  String? selectedCategory;
  String? selectedLocation;
  bool isLoading = false;

 final List<String> categories = [
  "Biyo-xireen",
  "Waddooyin",
  "Nalalka Waddooyinka",
  "Goobaha Nasashada",
  "Amniga",
  "Guryaha",
];

  final List<String> locations = [
    "Hodan, Mogadishu",
    "Waberi, Mogadishu",
    "Dharkenley, Mogadishu",
    "Huriwaa, Mogadishu",
    "Yaaqshiid, Mogadishu",
  ];

  Future<void> submitRequest() async {
    if (selectedCategory == null ||
        selectedLocation == null ||
        descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields"),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser!;

      // Save Request
      await FirebaseFirestore.instance.collection('requests').add({
        'userId': user.uid,
        'category': selectedCategory,
        'description': descController.text.trim(),
        'location': selectedLocation,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Save Notification
      await FirebaseFirestore.instance.collection('notifications').add({
        'userId': user.uid,
        'title': 'Request Submitted',
        'subtitle': 'Your request has been submitted successfully.',
        'icon': 'water',
        'time': FieldValue.serverTimestamp(),
      });

      descController.clear();

      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "New Request",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label("Select Category"),
            const SizedBox(height: 10),

            _card(
              child: DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                ),
                items: categories
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value;
                  });
                },
              ),
            ),

            const SizedBox(height: 20),

            _label("Select Location"),
            const SizedBox(height: 10),

            _card(
              child: DropdownButtonFormField<String>(
                value: selectedLocation,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                ),
                items: locations
                    .map(
                      (l) => DropdownMenuItem(
                        value: l,
                        child: Text(l),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedLocation = value;
                  });
                },
              ),
            ),

            const SizedBox(height: 20),

            _label("Description"),
            const SizedBox(height: 10),

            _card(
              child: TextField(
                controller: descController,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: "Describe your request...",
                  border: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading ? null : submitRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text(
                        "Submit Request",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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
        color: primaryColor,
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: incompleteStepColor,
        ),
      ),
      child: child,
    );
  }
}