import 'package:cloud_firestore/cloud_firestore.dart';

class Medication {
  final String id;
  final String name;
  final String quantity;
  final int duration;
  final int originalDuration;
  final String time;
  final bool taken;
  final DateTime createdAt;

  Medication({
    required this.id,
    required this.name,
    required this.quantity,
    required this.duration,
    required this.originalDuration,
    required this.time,
    this.taken = false,
    required this.createdAt,
  });


  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'duration': duration,
      'originalDuration': originalDuration,
      'time': time,
      'taken': taken,
      'createdAt': createdAt,
    };
  }


  factory Medication.fromDoc(String id, Map<String, dynamic> map) {
    return Medication(
      id: id,
      name: map['name'] ?? '',
      quantity: map['quantity'] ?? '',
      duration: (map['duration'] ?? 0) as int,
      originalDuration: (map['originalDuration'] ?? map['duration'] ?? 0) as int,
      time: map['time'] ?? '',
      taken: map['taken'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
