import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddSymptomForm extends StatefulWidget {
  const AddSymptomForm({super.key});

  @override
  State<AddSymptomForm> createState() => _AddSymptomFormState();
}

class _AddSymptomFormState extends State<AddSymptomForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  Future<void> _saveSymptom() async {
    if (_titleController.text.trim().isEmpty ||
        _noteController.text.trim().isEmpty) {
      return; // don’t save if empty
    }

    final now = DateTime.now();
    final formattedTime =
        "${now.hour % 12 == 0 ? 12 : now.hour % 12}:${now.minute.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}";

    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("symptoms")
          .add({
        "title": _titleController.text.trim(),
        "note": _noteController.text.trim(),
        "time": formattedTime,
        "createdAt": now,
      });
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: SingleChildScrollView(
        child: buildForm(),
      ),
    );
  }

  Widget buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Add Symptom Note",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 20),


          _buildField("Symptom Title", _titleController),
          const SizedBox(height: 15),
          _buildField("Details / Notes", _noteController),

          const SizedBox(height: 25),
          Center(
            child: ElevatedButton(
              onPressed: _saveSymptom,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF53161D),
              ),
              child: const Text(
                "Save",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.black)),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          style: const TextStyle(color: Colors.black),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[200],
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}
