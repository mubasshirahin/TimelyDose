import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'notification_service.dart';

class MedicineService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String uid = FirebaseAuth.instance.currentUser!.uid;
  final NotificationService _notificationService = NotificationService();

  // Mark a medicine as taken
  Future<void> markAsTaken({
    required String id,
    required int quantity,
    required int duration,
    required String name,
    required String time, // e.g., "08:00"
  }) async {
    final today = DateTime.now();
    final todayString = "${today.year}-${today.month}-${today.day}";


    await _firestore
        .collection("users")
        .doc(uid)
        .collection("medications")
        .doc(id)
        .update({"lastTakenDate": todayString});


    await _firestore
        .collection("users")
        .doc(uid)
        .collection("medications_taken")
        .add({"medicationId": id, "name": name, "takenAt": today});


    if (quantity > 0) {
      final newQuantity = quantity - 1;
      if (newQuantity == 0) {
        await _firestore
            .collection("users")
            .doc(uid)
            .collection("medications")
            .doc(id)
            .delete();
        await _notificationService.cancelMedicineNotification(id: id.hashCode);
      } else {
        await _firestore
            .collection("users")
            .doc(uid)
            .collection("medications")
            .doc(id)
            .update({"quantity": newQuantity});
      }
    }


    if (duration > 0) {
      final newDuration = duration - 1;
      if (newDuration == 0) {
        await _firestore
            .collection("users")
            .doc(uid)
            .collection("medications")
            .doc(id)
            .delete();
        await _notificationService.cancelMedicineNotification(id: id.hashCode);
      } else {
        await _firestore
            .collection("users")
            .doc(uid)
            .collection("medications")
            .doc(id)
            .update({"duration": newDuration});
      }
    }
  }


  Future<void> deleteMedication({
    required String id,
  }) async {
    await _firestore
        .collection("users")
        .doc(uid)
        .collection("medications")
        .doc(id)
        .delete();
    await _notificationService.cancelMedicineNotification(id: id.hashCode);
  }


  Stream<QuerySnapshot> getMedications() {
    return _firestore
        .collection("users")
        .doc(uid)
        .collection("medications")
        .orderBy("createdAt", descending: true)
        .snapshots();
  }


  bool isTakenToday(Map<String, dynamic> data) {
    final lastTakenDate = data["lastTakenDate"] ?? "";
    final today = DateTime.now();
    final todayString = "${today.year}-${today.month}-${today.day}";
    return lastTakenDate == todayString;
  }


  Future<void> scheduleMedicineNotification({
    required String id,
    required String name,
    required TimeOfDay time,
  }) async {
    await _notificationService.scheduleDailyNotification(
      id: id.hashCode,
      title: "Time to take your medicine",
      body: "$name needs to be taken now.",
      time: time,
    );
  }
}
