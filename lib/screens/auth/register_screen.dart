import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../widgets/custom_textfield.dart';
import '../../routes/app_routes.dart';

// 🎨 THEME COLORS
const Color backgroundColor = Color.fromARGB(255, 247, 243, 233);
const Color primaryColor = Color.fromARGB(255, 56, 54, 173);
const Color cardColor = Colors.white;
const Color incompleteStepColor = Color(0xFFE0E0E0);

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  bool isLoading = false;

  Future<void> register() async {
    try {
      setState(() => isLoading = true);

      final fullName = nameController.text.trim();
      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      if (fullName.isEmpty ||
          email.isEmpty ||
          password.isEmpty) {
        throw Exception("Please fill all fields");
      }

      // Firebase Auth Account
      UserCredential userCredential =
          await FirebaseAuth.instance
              .createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;

      if (user == null) {
        throw Exception("User creation failed");
      }

      final counterRef = FirebaseFirestore.instance
          .collection('system')
          .doc('counter');

      await FirebaseFirestore.instance.runTransaction(
        (transaction) async {
          final snapshot =
              await transaction.get(counterRef);

          int currentUserId = 1000;

          if (snapshot.exists) {
            currentUserId =
                snapshot.data()?['userCounter'] ?? 1000;
          }

          currentUserId++;

          transaction.set(
            counterRef,
            {
              'userCounter': currentUserId,
            },
            SetOptions(merge: true),
          );

          transaction.set(
            FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid),
            {
              'userId': currentUserId,
              'uid': user.uid,
              'fullName': fullName,
              'email': email,
              'role': 'user',
              'createdAt':
                  FieldValue.serverTimestamp(),
            },
          );
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Account created successfully",
          ),
        ),
      );

      Navigator.pushReplacementNamed(
        context,
        AppRoutes.login,
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message ?? "Registration failed",
          ),
        ),
      );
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        centerTitle: true,
        title: const Text(
          "Register",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: incompleteStepColor,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.all(
                      Radius.circular(12),
                    ),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.person_add,
                        size: 40,
                        color: Colors.white,
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Create Account",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                CustomTextField(
                  hint: "Full Name",
                  controller: nameController,
                ),

                const SizedBox(height: 15),

                CustomTextField(
                  hint: "Email",
                  controller: emailController,
                ),

                const SizedBox(height: 15),

                CustomTextField(
                  hint: "Password",
                  controller: passwordController,
                  obscure: true,
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        isLoading ? null : register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          primaryColor,
                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                      ),
                    ),
                    child: Text(
                      isLoading
                          ? "Creating..."
                          : "Register",
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Already have an account? ",
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator
                            .pushReplacementNamed(
                          context,
                          AppRoutes.login,
                        );
                      },
                      child: const Text(
                        "Login here",
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}