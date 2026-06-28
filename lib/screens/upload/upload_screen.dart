import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/storage_service.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen>
    with SingleTickerProviderStateMixin {
  File? file;
  final StorageService storage = StorageService();

  bool isUploading = false;

  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      lowerBound: 0.95,
      upperBound: 1.0,
    );

    _scaleAnimation = _controller.drive(
      Tween(begin: 0.95, end: 1.0),
    );
  }

  Future pickFile() async {
    final picked =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() => file = File(picked.path));
    }
  }

  Future upload() async {
    if (file == null) return;

    setState(() => isUploading = true);

    try {
      final url = await storage.uploadFile(
        file!,
        "documents/file_${DateTime.now().millisecondsSinceEpoch}.jpg",
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Uploaded Successfully ✔")),
      );

      print("Uploaded: $url");
   } catch (e) {
  print("UPLOAD ERROR: $e");

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text("Upload Failed: $e"),
    ),
  );
}

    setState(() => isUploading = false);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        title: const Text("Upload Document"),
        backgroundColor: const Color(0xFF1E3A8A),
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // 📁 ICON CARD
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                    )
                  ],
                ),
                child: const Icon(
                  Icons.cloud_upload,
                  size: 70,
                  color: Color(0xFF1E3A8A),
                ),
              ),

              const SizedBox(height: 20),

              // 📄 FILE STATUS
              Text(
                file == null
                    ? "No file selected"
                    : "File selected ✔",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 25),

              // 🎯 PICK BUTTON (animated feel)
              GestureDetector(
                onTap: pickFile,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A8A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    "Pick File",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // 🚀 UPLOAD BUTTON
              GestureDetector(
                onTap: isUploading ? null : upload,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: isUploading
                        ? Colors.grey
                        : Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: isUploading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "Upload File",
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
      ),
    );
  }
}