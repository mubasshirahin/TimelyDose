import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medical_app/models/medication.dart';

void main() {
  group('Medication.fromDoc', () {
    test('reads every field from a Firestore map', () {
      final created = DateTime(2025, 9, 22, 8, 30);
      final med = Medication.fromDoc('abc123', {
        'name': 'Paracetamol',
        'quantity': '2',
        'duration': 5,
        'originalDuration': 7,
        'time': '8:00',
        'taken': true,
        'createdAt': Timestamp.fromDate(created),
      });

      expect(med.id, 'abc123');
      expect(med.name, 'Paracetamol');
      expect(med.quantity, '2');
      expect(med.duration, 5);
      expect(med.originalDuration, 7);
      expect(med.time, '8:00');
      expect(med.taken, isTrue);
      expect(med.createdAt, created);
    });

    test('falls back to duration when originalDuration is missing', () {
      final med = Medication.fromDoc('id', {
        'name': 'Vitamin D',
        'duration': 10,
        'createdAt': Timestamp.now(),
      });

      expect(med.originalDuration, 10);
    });

    test('uses safe defaults for an empty document', () {
      final med = Medication.fromDoc('id', <String, dynamic>{});

      expect(med.name, isEmpty);
      expect(med.quantity, isEmpty);
      expect(med.duration, 0);
      expect(med.originalDuration, 0);
      expect(med.time, isEmpty);
      expect(med.taken, isFalse);
    });
  });

  test('toMap round-trips through fromDoc', () {
    final original = Medication(
      id: 'x',
      name: 'Metformin',
      quantity: '1',
      duration: 30,
      originalDuration: 30,
      time: '21:15',
      createdAt: DateTime(2025, 9, 22),
    );

    final map = original.toMap();
    map['createdAt'] = Timestamp.fromDate(map['createdAt'] as DateTime);
    final copy = Medication.fromDoc('x', map);

    expect(copy.name, original.name);
    expect(copy.quantity, original.quantity);
    expect(copy.duration, original.duration);
    expect(copy.originalDuration, original.originalDuration);
    expect(copy.time, original.time);
    expect(copy.taken, isFalse);
    expect(copy.createdAt, original.createdAt);
  });
}
