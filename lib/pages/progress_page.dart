import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'bottom_navigation.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;


  Stream<Set<DateTime>> getTakenDates() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("medications_taken")
        .snapshots()
        .map((snapshot) {
      final takenDates = <DateTime>{};

      for (var doc in snapshot.docs) {
        final ts = doc.data()["takenAt"] as Timestamp?;
        if (ts != null) {
          final date = ts.toDate();
          takenDates.add(DateTime(date.year, date.month, date.day));
        }
      }

      return takenDates;
    });
  }


  Stream<List<Map<String, dynamic>>> getMedicationsForDay(DateTime selectedDay) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Stream.empty();

    final startOfDay = DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("medications_taken")
        .where("takenAt", isGreaterThanOrEqualTo: startOfDay)
        .where("takenAt", isLessThan: endOfDay)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return doc.data() as Map<String, dynamic>;
      }).toList();
    });
  }


  void _showMedicationsDialog(DateTime selectedDate) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: getMedicationsForDay(selectedDate),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final medications = snapshot.data ?? [];
                if (medications.isEmpty) {
                  return const Center(
                    child: Text(
                      "No medications taken on this day",
                      style: TextStyle(color: Colors.black),
                    ),
                  );
                }

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Medications Taken",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListView.builder(
                      shrinkWrap: true,
                      itemCount: medications.length,
                      itemBuilder: (context, index) {
                        final data = medications[index];
                        final name = data["name"] ?? "Unknown";
                        final time = data["takenAt"]?.toDate().toString() ?? "Unknown time";

                        return ListTile(
                          title: Text(
                            name,
                            style: const TextStyle(color: Colors.black),
                          ),
                          subtitle: Text(
                            "Taken at: $time",
                            style: const TextStyle(color: Colors.black),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text(
                        "Close",
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF53161D),
        title: const Text("Progress"),
        centerTitle: true,
      ),
      body: Column(
        children: [

          StreamBuilder<Set<DateTime>>(
            stream: getTakenDates(),
            builder: (context, snapshot) {
              final takenDates = snapshot.data ?? {};

              return TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });


                  if (takenDates.contains(DateTime(selectedDay.year, selectedDay.month, selectedDay.day))) {
                    _showMedicationsDialog(selectedDay);
                  }
                },
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: TextStyle(color: Colors.black),
                ),
                calendarStyle: const CalendarStyle(
                  defaultTextStyle: TextStyle(color: Colors.black),
                  weekendTextStyle: TextStyle(color: Colors.black),
                  todayTextStyle: TextStyle(color: Colors.white),
                  todayDecoration: BoxDecoration(
                    color: Color(0xFF53161D),
                    shape: BoxShape.circle,
                  ),
                  selectedTextStyle: TextStyle(color: Colors.white),
                  selectedDecoration: BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                  ),
                ),
                calendarBuilders: CalendarBuilders(
                  markerBuilder: (context, date, events) {
                    final isTaken = takenDates.contains(
                      DateTime(date.year, date.month, date.day),
                    );
                    if (isTaken) {
                      return Positioned(
                        bottom: 4,
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                      );
                    }
                    return null;
                  },
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // ✅ Progress bars for each medication
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("users")
                  .doc(user?.uid)
                  .collection("medications")
                  .orderBy("createdAt", descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final meds = snapshot.data!.docs;

                if (meds.isEmpty) {
                  return const Center(
                    child: Text("No medications added"),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: meds.length,
                  itemBuilder: (context, index) {
                    final data = meds[index].data() as Map<String, dynamic>;
                    final name = data["name"] ?? "Unknown";
                    final duration = (data["duration"] ?? 0).toDouble();
                    final originalDuration =
                    (data["originalDuration"] ?? 1).toDouble();
                    final progress =
                    ((originalDuration - duration) / originalDuration)
                        .clamp(0.0, 1.0);

                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      color: Colors.white,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        title: Text(
                          name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${(progress * 100).toStringAsFixed(0)}%",
                              style: const TextStyle(color: Colors.black),
                            ),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: progress,
                              backgroundColor: Colors.grey[300],
                              color: const Color(0xFF53161D),
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 1),
    );
  }
}
