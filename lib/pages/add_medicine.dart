import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_service.dart';

class AddMedicineForm extends StatefulWidget {
  const AddMedicineForm({super.key});

  @override
  State<AddMedicineForm> createState() => _AddMedicineFormState();
}

class _AddMedicineFormState extends State<AddMedicineForm> {
  final nameController = TextEditingController();
  final quantityController = TextEditingController();
  final durationController = TextEditingController();
  TimeOfDay? selectedTime;

  final NotificationService _notificationService = NotificationService();


  void _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      setState(() {
        selectedTime = time;
      });
    }
  }


  Future<void> _submit() async {
    if (nameController.text.isEmpty ||
        quantityController.text.isEmpty ||
        durationController.text.isEmpty ||
        selectedTime == null) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final duration = int.tryParse(durationController.text) ?? 0;
    final quantity = int.tryParse(quantityController.text) ?? 1;


    final docRef = await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("medications")
        .add({
      "name": nameController.text.trim(),
      "quantity": quantity,
      "duration": duration,
      "originalDuration": duration,
      "time":
      "${selectedTime!.hour}:${selectedTime!.minute.toString().padLeft(2, '0')}",
      "taken": false,
      "createdAt": DateTime.now(),
    });


    await _notificationService.scheduleDailyNotification(
      id: docRef.id.hashCode,
      title: "Medicine Reminder",
      body: "Time to take your ${nameController.text.trim()}",
      time: selectedTime!,
    );

    Navigator.of(context, rootNavigator: true).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFF550014),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          _buildField("Medication Name", nameController),
          const SizedBox(height: 12),
          _buildField("Quantity", quantityController),
          const SizedBox(height: 12),
          _buildField("Duration (days)", durationController),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _pickTime,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              width: double.infinity,
              child: Text(
                selectedTime == null
                    ? "Pick Time"
                    : selectedTime!.format(context),
                style: const TextStyle(color: Colors.black87),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
            child: const Text("Add Medicine"),
          ),
        ],
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white)),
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
