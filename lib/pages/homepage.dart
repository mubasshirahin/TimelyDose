import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:medical_app/pages/custom_drawer.dart';
import 'package:medical_app/pages/add_medicine.dart';
import 'package:medical_app/pages/bottom_navigation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/medicine_service.dart';
import '../models/notification_service.dart'; // Awesome Notifications

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final MedicineService _medicineService = MedicineService();
  final NotificationService _notificationService = NotificationService();
  String userName = "User";

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final doc =
      await FirebaseFirestore.instance.collection("users").doc(uid).get();
      if (doc.exists) {
        setState(() {
          userName = doc.data()?['username'] ?? "User";
        });
      }
    } catch (e) {
      debugPrint("Error loading username: $e");
    }
  }

  String _getMonth(int month) {
    const months = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December"
    ];
    return months[month - 1];
  }

  void _showAddMedicineForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        expand: false,
        builder: (_, controller) => const AddMedicineForm(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentDate = DateTime.now();
    final formattedDate =
        "${currentDate.day} ${_getMonth(currentDate.month)}, ${currentDate.year}";

    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF0),
      drawer: CustomDrawer(userName: userName),
      appBar: AppBar(
        backgroundColor: const Color(0xFF53161D),
        title: const Text("Home"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Welcome, $userName!",
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const Text(
                            "Hope you are doing well today...",
                            style: TextStyle(fontSize: 16, color: Colors.black),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formattedDate,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ],
                ),
                const Divider(color: Colors.black),
                const SizedBox(height: 20),




                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: user == null
                        ? const Stream.empty()
                        : _medicineService.getMedications(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                            child: Text("Error loading medications"));
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final docs = snapshot.data!.docs;

                      if (docs.isEmpty) {
                        return Center(
                          child: Opacity(
                            opacity: 0.1,
                            child: SvgPicture.asset(
                              'assets/mainIconRed.svg',
                              width: 406,
                              height: 406,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final data = doc.data() as Map<String, dynamic>;

                          final medId = doc.id;
                          final name = data["name"] ?? "";
                          final quantity =
                              int.tryParse(data["quantity"].toString()) ?? 0;
                          final duration =
                              int.tryParse(data["duration"].toString()) ?? 0;
                          final time = data["time"] ?? "";

                          final takenToday = _medicineService.isTakenToday(data);

                          return Column(
                            children: [
                              ListTile(
                                leading: SvgPicture.asset(
                                  'assets/pill.svg',
                                  width: 24,
                                  colorFilter: const ColorFilter.mode(
                                    Color(0xFF53161D),
                                    BlendMode.srcIn,
                                  ),
                                ),
                                title: Text(
                                  name,
                                  style: TextStyle(
                                    color:
                                    takenToday ? Colors.grey : Colors.black,
                                    decoration: takenToday
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                subtitle: Text(
                                  "$quantity — $time — $duration days",
                                  style: TextStyle(
                                    color:
                                    takenToday ? Colors.grey : Colors.black,
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Checkbox(
                                      value: takenToday,
                                      activeColor: const Color(0xFF53161D),
                                      onChanged: (_) {
                                        if (!takenToday) {
                                          _medicineService.markAsTaken(
                                            id: medId,
                                            quantity: quantity,
                                            duration: duration,
                                            name: name,
                                            time: time,
                                          );
                                        }
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Color(0xFF53161D)),
                                      onPressed: () {
                                        _medicineService.deleteMedication(
                                          id: medId,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(color: Colors.black),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),

            // Floating add button
            Positioned(
              bottom: 20,
              right: 20,
              child: Material(
                color: Colors.transparent,
                elevation: 6,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _showAddMedicineForm,
                  child: Container(
                    height: 92,
                    width: 92,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFFFFBF0),
                    ),
                    child: SvgPicture.asset(
                      'assets/add.svg',
                      height: 64,
                      width: 64,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 0),
    );
  }
}
