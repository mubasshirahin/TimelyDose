import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'homepage.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  TextEditingController _usernameController = TextEditingController();
  bool _isEditing = false;


  Future<String> _getUsername() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return "User";

    try {
      final doc = await FirebaseFirestore.instance.collection("users").doc(uid).get();
      return doc.data()?['username'] ?? "User";
    } catch (e) {
      debugPrint("Error fetching username: $e");
      return "Error fetching username";
    }
  }


  Future<void> _updateUsername() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final newUsername = _usernameController.text;

    if (uid != null && newUsername.isNotEmpty) {
      try {
        await FirebaseFirestore.instance.collection("users").doc(uid).update({
          'username': newUsername,
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Username updated successfully!")),
        );
        setState(() {
          _isEditing = false;
        });
      } catch (e) {
        debugPrint("Error updating username: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to update username")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF53161D),
        title: const Text("Profile"),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const Homepage()),
            );
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ListView(
          children: [
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 60,
              backgroundColor: const Color(0xFF53161D),
              child: const Icon(
                Icons.person,
                size: 60,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 30),


            FutureBuilder<String>(
              future: _getUsername(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final username = snapshot.data ?? "User";
                return Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: const Icon(Icons.account_circle, color: Colors.black),
                    title: const Text("Username", style: TextStyle(color: Colors.black)),
                    subtitle: _isEditing
                        ? TextField(
                      controller: _usernameController..text = username,
                      decoration: const InputDecoration(hintText: "Enter new username"),
                      style: const TextStyle(color: Colors.black),
                    )
                        : Text(
                      username,
                      style: const TextStyle(color: Colors.black),
                    ),
                    trailing: _isEditing
                        ? IconButton(
                      icon: const Icon(Icons.check, color: Colors.green),
                      onPressed: _updateUsername,
                    )
                        : IconButton(
                      icon: const Icon(Icons.edit, color: Colors.black),
                      onPressed: () {
                        setState(() {
                          _isEditing = true; // Start editing
                        });
                      },
                    ),
                  ),
                );
              },
            ),

            // Email (from Firebase Auth)
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(Icons.email, color: Colors.black),
                title: const Text("Email", style: TextStyle(color: Colors.black)),
                subtitle: Text(
                  FirebaseAuth.instance.currentUser?.email ?? "No email",
                  style: const TextStyle(color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
